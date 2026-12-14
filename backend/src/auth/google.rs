use std::time::{Duration, Instant};

use axum::http::StatusCode;
use jsonwebtoken::{
    decode, decode_header, jwk::JwkSet, Algorithm, DecodingKey, Validation,
};
use serde::Deserialize;
use tokio::sync::RwLock;

use crate::error::AppError;

const GOOGLE_CERTS_URL: &str = "https://www.googleapis.com/oauth2/v3/certs";
const GOOGLE_ISSUERS: &[&str] = &["accounts.google.com", "https://accounts.google.com"];
const JWKS_TTL: Duration = Duration::from_secs(3600);

#[derive(Debug, Clone)]
pub struct GoogleIdentity {
    pub sub: String,
    pub email: String,
    pub name: Option<String>,
}

#[derive(Debug, Deserialize)]
struct GoogleClaims {
    sub: String,
    email: String,
    #[serde(default)]
    email_verified: bool,
    #[serde(default)]
    name: Option<String>,
}

struct CachedJwks {
    jwks: JwkSet,
    fetched_at: Instant,
}

pub struct GoogleVerifier {
    client_ids: Vec<String>,
    http: reqwest::Client,
    cache: RwLock<Option<CachedJwks>>,
}

impl GoogleVerifier {
    pub fn new(client_ids: Vec<String>) -> Self {
        let http = reqwest::Client::builder()
            .timeout(Duration::from_secs(10))
            .build()
            .unwrap_or_else(|_| reqwest::Client::new());
        Self {
            client_ids,
            http,
            cache: RwLock::new(None),
        }
    }

    pub fn is_enabled(&self) -> bool {
        !self.client_ids.is_empty()
    }

    pub async fn verify_id_token(&self, id_token: &str) -> Result<GoogleIdentity, AppError> {
        if !self.is_enabled() {
            return Err(AppError::new(
                StatusCode::SERVICE_UNAVAILABLE,
                "google_auth_disabled",
                "Google authentication is not configured on this server",
            ));
        }

        let header = decode_header(id_token).map_err(|_| {
            AppError::unauthorized("invalid_google_token", "Invalid Google ID token")
        })?;
        let kid = header.kid.ok_or_else(|| {
            AppError::unauthorized("invalid_google_token", "Missing key id in Google token")
        })?;

        let jwk = self.find_jwk(&kid).await?;
        let decoding_key = DecodingKey::from_jwk(&jwk).map_err(|_| {
            AppError::unauthorized("invalid_google_token", "Unsupported Google signing key")
        })?;

        let mut validation = Validation::new(Algorithm::RS256);
        validation.set_audience(&self.client_ids);
        validation.set_issuer(GOOGLE_ISSUERS);
        validation.validate_exp = true;

        let token_data = decode::<GoogleClaims>(id_token, &decoding_key, &validation).map_err(
            |_| AppError::unauthorized("invalid_google_token", "Invalid or expired Google token"),
        )?;

        if !token_data.claims.email_verified {
            return Err(AppError::new(
                StatusCode::FORBIDDEN,
                "google_email_not_verified",
                "Google account email is not verified",
            ));
        }

        Ok(GoogleIdentity {
            sub: token_data.claims.sub,
            email: token_data.claims.email.trim().to_lowercase(),
            name: token_data.claims.name,
        })
    }

    async fn find_jwk(&self, kid: &str) -> Result<jsonwebtoken::jwk::Jwk, AppError> {
        {
            let guard = self.cache.read().await;
            if let Some(cached) = guard.as_ref() {
                if cached.fetched_at.elapsed() < JWKS_TTL {
                    if let Some(jwk) = cached.jwks.find(kid) {
                        return Ok(jwk.clone());
                    }
                }
            }
        }

        // Cache miss, expired, or key rotated: refresh from Google.
        let resp = self.http.get(GOOGLE_CERTS_URL).send().await.map_err(|e| {
            tracing::warn!(error = %e, "failed to fetch Google JWKS");
            AppError::new(
                StatusCode::BAD_GATEWAY,
                "google_jwks_unavailable",
                "Unable to verify Google token at this time",
            )
        })?;

        if !resp.status().is_success() {
            return Err(AppError::new(
                StatusCode::BAD_GATEWAY,
                "google_jwks_unavailable",
                "Google JWKS endpoint returned an error",
            ));
        }

        let jwks: JwkSet = resp.json().await.map_err(|e| {
            tracing::warn!(error = %e, "invalid Google JWKS payload");
            AppError::new(
                StatusCode::BAD_GATEWAY,
                "google_jwks_unavailable",
                "Invalid Google JWKS payload",
            )
        })?;

        let found = jwks.find(kid).cloned();
        *self.cache.write().await = Some(CachedJwks {
            jwks,
            fetched_at: Instant::now(),
        });

        found.ok_or_else(|| {
            AppError::unauthorized("invalid_google_token", "Unknown Google signing key")
        })
    }
}
