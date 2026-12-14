use axum::{extract::State, http::StatusCode, Json};
use chrono::{DateTime, Duration, Utc};
use serde::{Deserialize, Serialize};
use sqlx::Row;
use uuid::Uuid;

use crate::{
    auth::{
        derive_username_base,
        jwt::{encode_access_token, generate_refresh_token, hash_refresh_token},
        password::{hash_password, verify_password},
        validate_email, validate_password, validate_username,
    },
    error::AppError,
    AppState,
};

#[derive(Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct RemoteAccount {
    pub id: Uuid,
    pub email: String,
    pub username: String,
    pub providers: Vec<&'static str>,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct AuthResponse {
    pub user: RemoteAccount,
    pub access_token: String,
    pub refresh_token: String,
    pub expires_in: i64,
    pub is_new_user: bool,
}

#[derive(Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct TokenPairResponse {
    pub access_token: String,
    pub refresh_token: String,
    pub expires_in: i64,
}

#[derive(Debug, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct RegisterRequest {
    pub id: Option<Uuid>,
    pub username: String,
    pub email: String,
    pub password: String,
}

#[derive(Debug, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LoginRequest {
    pub identifier: String,
    pub password: String,
}

#[derive(Debug, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct RefreshRequest {
    pub refresh_token: String,
}

#[derive(Debug, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LogoutRequest {
    pub refresh_token: Option<String>,
}

#[derive(Debug, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct GoogleSignInRequest {
    pub id_token: String,
}

pub fn build_account(
    id: Uuid,
    email: String,
    username: String,
    has_password: bool,
    has_google: bool,
    created_at: DateTime<Utc>,
) -> RemoteAccount {
    let mut providers = Vec::with_capacity(2);
    if has_password {
        providers.push("password");
    }
    if has_google {
        providers.push("google");
    }
    RemoteAccount {
        id,
        email,
        username,
        providers,
        created_at,
    }
}

pub async fn fetch_account(db: &sqlx::PgPool, user_id: Uuid) -> Result<RemoteAccount, AppError> {
    let row = sqlx::query(
        "SELECT id, email, username, password_hash, google_sub, created_at
         FROM users WHERE id = $1",
    )
    .bind(user_id)
    .fetch_optional(db)
    .await?
    .ok_or_else(|| AppError::unauthorized("invalid_token", "Account not found"))?;

    let password_hash: Option<String> = row.get("password_hash");
    let google_sub: Option<String> = row.get("google_sub");
    Ok(build_account(
        row.get("id"),
        row.get("email"),
        row.get("username"),
        password_hash.is_some(),
        google_sub.is_some(),
        row.get("created_at"),
    ))
}

async fn issue_tokens<'e, E>(executor: E, state: &AppState, user_id: Uuid) -> Result<TokenPairResponse, AppError>
where
    E: sqlx::Executor<'e, Database = sqlx::Postgres>,
{
    let access_token = encode_access_token(
        user_id,
        &state.config.jwt_secret,
        state.config.access_token_ttl_secs,
    )?;
    let refresh_token = generate_refresh_token();
    let token_hash = hash_refresh_token(&refresh_token);
    let expires_at = Utc::now() + Duration::days(state.config.refresh_token_ttl_days.max(1));

    sqlx::query(
        "INSERT INTO refresh_tokens (id, user_id, token_hash, expires_at)
         VALUES ($1, $2, $3, $4)",
    )
    .bind(Uuid::new_v4())
    .bind(user_id)
    .bind(token_hash)
    .bind(expires_at)
    .execute(executor)
    .await?;

    Ok(TokenPairResponse {
        access_token,
        refresh_token,
        expires_in: state.config.access_token_ttl_secs,
    })
}

pub async fn register(
    State(state): State<AppState>,
    Json(req): Json<RegisterRequest>,
) -> Result<(StatusCode, Json<AuthResponse>), AppError> {
    let username = validate_username(&req.username)?;
    let email = validate_email(&req.email)?;
    validate_password(&req.password)?;

    let password = req.password;
    let password_hash = tokio::task::spawn_blocking(move || hash_password(&password))
        .await
        .map_err(|e| AppError::internal(format!("Task join error: {e}")))??;

    let id = req.id.unwrap_or_else(Uuid::new_v4);
    let mut tx = state.db.begin().await?;

    let email_exists: bool =
        sqlx::query_scalar("SELECT EXISTS(SELECT 1 FROM users WHERE LOWER(email) = LOWER($1))")
            .bind(&email)
            .fetch_one(&mut *tx)
            .await?;
    if email_exists {
        return Err(AppError::conflict("email_taken", "Email is already in use"));
    }

    let username_exists: bool =
        sqlx::query_scalar("SELECT EXISTS(SELECT 1 FROM users WHERE LOWER(username) = LOWER($1))")
            .bind(&username)
            .fetch_one(&mut *tx)
            .await?;
    if username_exists {
        return Err(AppError::conflict(
            "username_taken",
            "Username is already in use",
        ));
    }

    let inserted = sqlx::query(
        "INSERT INTO users (id, username, email, password_hash)
         VALUES ($1, $2, $3, $4)
         RETURNING id, email, username, created_at",
    )
    .bind(id)
    .bind(&username)
    .bind(&email)
    .bind(&password_hash)
    .fetch_one(&mut *tx)
    .await
    .map_err(map_user_unique_violation)?;

    let user_id: Uuid = inserted.get("id");
    let tokens = issue_tokens(&mut *tx, &state, user_id).await?;
    tx.commit().await?;

    let account = build_account(
        user_id,
        inserted.get("email"),
        inserted.get("username"),
        true,
        false,
        inserted.get("created_at"),
    );

    Ok((
        StatusCode::CREATED,
        Json(AuthResponse {
            user: account,
            access_token: tokens.access_token,
            refresh_token: tokens.refresh_token,
            expires_in: tokens.expires_in,
            is_new_user: true,
        }),
    ))
}

pub async fn login(
    State(state): State<AppState>,
    Json(req): Json<LoginRequest>,
) -> Result<Json<AuthResponse>, AppError> {
    let identifier = req.identifier.trim();
    if identifier.is_empty() || req.password.is_empty() {
        return Err(AppError::unauthorized(
            "invalid_credentials",
            "Invalid email/username or password",
        ));
    }

    let row = sqlx::query(
        "SELECT id, email, username, password_hash, google_sub, created_at
         FROM users
         WHERE LOWER(email) = LOWER($1) OR LOWER(username) = LOWER($1)
         LIMIT 1",
    )
    .bind(identifier)
    .fetch_optional(&state.db)
    .await?;

    let Some(row) = row else {
        return Err(AppError::unauthorized(
            "invalid_credentials",
            "Invalid email/username or password",
        ));
    };

    let password_hash: Option<String> = row.get("password_hash");
    let Some(hash) = password_hash else {
        return Err(AppError::unauthorized(
            "invalid_credentials",
            "Invalid email/username or password",
        ));
    };

    let password = req.password;
    let valid = tokio::task::spawn_blocking(move || verify_password(&password, &hash))
        .await
        .map_err(|e| AppError::internal(format!("Task join error: {e}")))??;

    if !valid {
        return Err(AppError::unauthorized(
            "invalid_credentials",
            "Invalid email/username or password",
        ));
    }

    let user_id: Uuid = row.get("id");
    let google_sub: Option<String> = row.get("google_sub");
    let tokens = issue_tokens(&state.db, &state, user_id).await?;

    let account = build_account(
        user_id,
        row.get("email"),
        row.get("username"),
        true,
        google_sub.is_some(),
        row.get("created_at"),
    );

    Ok(Json(AuthResponse {
        user: account,
        access_token: tokens.access_token,
        refresh_token: tokens.refresh_token,
        expires_in: tokens.expires_in,
        is_new_user: false,
    }))
}

pub async fn refresh(
    State(state): State<AppState>,
    Json(req): Json<RefreshRequest>,
) -> Result<Json<TokenPairResponse>, AppError> {
    if req.refresh_token.trim().is_empty() {
        return Err(AppError::unauthorized(
            "invalid_refresh_token",
            "Invalid or expired refresh token",
        ));
    }
    let token_hash = hash_refresh_token(&req.refresh_token);

    let mut tx = state.db.begin().await?;
    let user_id: Option<Uuid> = sqlx::query_scalar(
        "DELETE FROM refresh_tokens
         WHERE token_hash = $1 AND expires_at > now()
         RETURNING user_id",
    )
    .bind(&token_hash)
    .fetch_optional(&mut *tx)
    .await?;

    let Some(user_id) = user_id else {
        return Err(AppError::unauthorized(
            "invalid_refresh_token",
            "Invalid or expired refresh token",
        ));
    };

    let tokens = issue_tokens(&mut *tx, &state, user_id).await?;
    tx.commit().await?;

    Ok(Json(tokens))
}

pub async fn logout(
    State(state): State<AppState>,
    Json(req): Json<LogoutRequest>,
) -> Result<StatusCode, AppError> {
    if let Some(token) = req.refresh_token.filter(|t| !t.trim().is_empty()) {
        let token_hash = hash_refresh_token(&token);
        sqlx::query("DELETE FROM refresh_tokens WHERE token_hash = $1")
            .bind(token_hash)
            .execute(&state.db)
            .await?;
    }
    Ok(StatusCode::NO_CONTENT)
}

pub async fn google_sign_in(
    State(state): State<AppState>,
    Json(req): Json<GoogleSignInRequest>,
) -> Result<Json<AuthResponse>, AppError> {
    let identity = state.google.verify_id_token(&req.id_token).await?;

    let mut tx = state.db.begin().await?;
    let existing = sqlx::query(
        "SELECT id, email, username, password_hash, google_sub, created_at
         FROM users WHERE google_sub = $1",
    )
    .bind(&identity.sub)
    .fetch_optional(&mut *tx)
    .await?;

    let (account, is_new_user) = if let Some(row) = existing {
        let password_hash: Option<String> = row.get("password_hash");
        (
            build_account(
                row.get("id"),
                row.get("email"),
                row.get("username"),
                password_hash.is_some(),
                true,
                row.get("created_at"),
            ),
            false,
        )
    } else {
        let email_in_use: bool =
            sqlx::query_scalar("SELECT EXISTS(SELECT 1 FROM users WHERE LOWER(email) = LOWER($1))")
                .bind(&identity.email)
                .fetch_one(&mut *tx)
                .await?;
        if email_in_use {
            return Err(AppError::conflict(
                "google_link_required",
                "An account with this email already exists; sign in with your password and link Google in Settings",
            ));
        }

        let username = pick_unique_username(
            &mut tx,
            &derive_username_base(identity.name.as_deref(), &identity.email),
        )
        .await?;

        let new_id = Uuid::new_v4();
        let inserted = sqlx::query(
            "INSERT INTO users (id, username, email, google_sub)
             VALUES ($1, $2, $3, $4)
             RETURNING id, email, username, created_at",
        )
        .bind(new_id)
        .bind(&username)
        .bind(&identity.email)
        .bind(&identity.sub)
        .fetch_one(&mut *tx)
        .await
        .map_err(map_user_unique_violation)?;

        (
            build_account(
                inserted.get("id"),
                inserted.get("email"),
                inserted.get("username"),
                false,
                true,
                inserted.get("created_at"),
            ),
            true,
        )
    };

    let tokens = issue_tokens(&mut *tx, &state, account.id).await?;
    tx.commit().await?;

    Ok(Json(AuthResponse {
        user: account,
        access_token: tokens.access_token,
        refresh_token: tokens.refresh_token,
        expires_in: tokens.expires_in,
        is_new_user,
    }))
}

async fn pick_unique_username(
    conn: &mut sqlx::PgConnection,
    base: &str,
) -> Result<String, AppError> {
    let taken: bool =
        sqlx::query_scalar("SELECT EXISTS(SELECT 1 FROM users WHERE LOWER(username) = LOWER($1))")
            .bind(base)
            .fetch_one(&mut *conn)
            .await?;
    if !taken {
        return Ok(base.to_string());
    }

    for suffix in 1..=100 {
        let candidate = format!("{base}.{suffix}");
        let exists: bool = sqlx::query_scalar(
            "SELECT EXISTS(SELECT 1 FROM users WHERE LOWER(username) = LOWER($1))",
        )
        .bind(&candidate)
        .fetch_one(&mut *conn)
        .await?;
        if !exists {
            return Ok(candidate);
        }
    }

    let rand_suffix = &Uuid::new_v4().simple().to_string()[..6];
    let prefix: String = base.chars().take(25).collect();
    Ok(format!("{prefix}.{rand_suffix}"))
}

pub fn map_user_unique_violation(err: sqlx::Error) -> AppError {
    if let sqlx::Error::Database(db_err) = &err {
        if db_err.code().as_deref() == Some("23505") {
            let constraint = db_err.constraint().unwrap_or("");
            if constraint.contains("email") {
                return AppError::conflict("email_taken", "Email is already in use");
            }
            if constraint.contains("username") {
                return AppError::conflict("username_taken", "Username is already in use");
            }
            if constraint.contains("google_sub") {
                return AppError::conflict(
                    "google_already_linked",
                    "Google account is already linked to another user",
                );
            }
            return AppError::conflict("already_exists", "Account already exists");
        }
    }
    AppError::Db(err)
}
