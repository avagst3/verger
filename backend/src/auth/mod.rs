pub mod google;
pub mod jwt;
pub mod password;

use axum::{
    extract::FromRequestParts,
    http::{header::AUTHORIZATION, request::Parts},
};
use uuid::Uuid;

use crate::{error::AppError, AppState};

/// Authenticated user extracted from `Authorization: Bearer <accessToken>`.
#[derive(Debug, Clone, Copy)]
pub struct AuthUser(pub Uuid);

impl FromRequestParts<AppState> for AuthUser {
    type Rejection = AppError;

    async fn from_request_parts(
        parts: &mut Parts,
        state: &AppState,
    ) -> Result<Self, Self::Rejection> {
        let header = parts
            .headers
            .get(AUTHORIZATION)
            .and_then(|v| v.to_str().ok())
            .ok_or_else(|| {
                AppError::unauthorized("invalid_token", "Missing Authorization header")
            })?;

        let token = header
            .strip_prefix("Bearer ")
            .or_else(|| header.strip_prefix("bearer "))
            .map(str::trim)
            .filter(|t| !t.is_empty())
            .ok_or_else(|| {
                AppError::unauthorized("invalid_token", "Invalid Authorization header")
            })?;

        let user_id = jwt::decode_access_token(token, &state.config.jwt_secret)?;
        Ok(AuthUser(user_id))
    }
}

pub fn validate_email(raw: &str) -> Result<String, AppError> {
    let email = raw.trim().to_lowercase();
    let Some((local, domain)) = email.split_once('@') else {
        return Err(AppError::validation("Invalid email address"));
    };
    if local.is_empty()
        || local.contains(char::is_whitespace)
        || domain.is_empty()
        || domain.contains(char::is_whitespace)
        || domain.contains('@')
        || !domain.contains('.')
        || domain.starts_with('.')
        || domain.ends_with('.')
    {
        return Err(AppError::validation("Invalid email address"));
    }
    Ok(email)
}

pub fn validate_username(raw: &str) -> Result<String, AppError> {
    let username = raw.trim();
    if username.len() < 3 || username.len() > 32 {
        return Err(AppError::validation(
            "Username must be between 3 and 32 characters",
        ));
    }
    if !username
        .chars()
        .all(|c| c.is_ascii_alphanumeric() || c == '_' || c == '.' || c == '-')
    {
        return Err(AppError::validation(
            "Username may only contain letters, digits, '.', '_' and '-'",
        ));
    }
    Ok(username.to_string())
}

pub fn validate_password(password: &str) -> Result<(), AppError> {
    if password.len() < 8 {
        return Err(AppError::validation(
            "Password must be at least 8 characters long",
        ));
    }
    Ok(())
}

/// Builds a valid 3..=32 char username candidate from Google display name or email.
pub fn derive_username_base(name: Option<&str>, email: &str) -> String {
    let source = name
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .unwrap_or_else(|| email.split('@').next().unwrap_or("verger"));

    let mut cleaned: String = source
        .chars()
        .map(|c| {
            if c.is_ascii_alphanumeric() || c == '_' || c == '.' || c == '-' {
                c
            } else if c.is_whitespace() {
                '.'
            } else {
                '_'
            }
        })
        .collect();

    cleaned = cleaned.trim_matches('.').to_string();
    if cleaned.len() > 26 {
        cleaned.truncate(26);
    }
    while cleaned.len() < 3 {
        cleaned.push('0');
    }
    cleaned
}
