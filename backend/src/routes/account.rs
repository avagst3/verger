use axum::{extract::State, http::StatusCode, Json};
use serde::Deserialize;
use sqlx::Row;
use uuid::Uuid;

use crate::{
    auth::{
        password::{hash_password, verify_password},
        validate_email, validate_password, validate_username, AuthUser,
    },
    error::AppError,
    routes::auth::{build_account, fetch_account, map_user_unique_violation, RemoteAccount},
    AppState,
};

#[derive(Debug, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct UpdateAccountRequest {
    pub username: Option<String>,
    pub email: Option<String>,
}

#[derive(Debug, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ChangePasswordRequest {
    pub current_password: Option<String>,
    pub new_password: String,
}

#[derive(Debug, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LinkGoogleRequest {
    pub id_token: String,
}

pub async fn get_account(
    AuthUser(user_id): AuthUser,
    State(state): State<AppState>,
) -> Result<Json<RemoteAccount>, AppError> {
    Ok(Json(fetch_account(&state.db, user_id).await?))
}

pub async fn update_account(
    AuthUser(user_id): AuthUser,
    State(state): State<AppState>,
    Json(req): Json<UpdateAccountRequest>,
) -> Result<Json<RemoteAccount>, AppError> {
    let username = match req.username {
        Some(u) => Some(validate_username(&u)?),
        None => None,
    };
    let email = match req.email {
        Some(e) => Some(validate_email(&e)?),
        None => None,
    };

    if username.is_none() && email.is_none() {
        return Ok(Json(fetch_account(&state.db, user_id).await?));
    }

    let mut tx = state.db.begin().await?;
    let current = sqlx::query(
        "SELECT id, email, username, password_hash, google_sub, created_at
         FROM users WHERE id = $1 FOR UPDATE",
    )
    .bind(user_id)
    .fetch_optional(&mut *tx)
    .await?
    .ok_or_else(|| AppError::not_found("Account not found"))?;

    let next_email = email.unwrap_or_else(|| current.get("email"));
    let next_username = username.unwrap_or_else(|| current.get("username"));

    let email_taken: bool = sqlx::query_scalar(
        "SELECT EXISTS(SELECT 1 FROM users WHERE LOWER(email) = LOWER($1) AND id <> $2)",
    )
    .bind(&next_email)
    .bind(user_id)
    .fetch_one(&mut *tx)
    .await?;
    if email_taken {
        return Err(AppError::conflict("email_taken", "Email is already in use"));
    }

    let username_taken: bool = sqlx::query_scalar(
        "SELECT EXISTS(SELECT 1 FROM users WHERE LOWER(username) = LOWER($1) AND id <> $2)",
    )
    .bind(&next_username)
    .bind(user_id)
    .fetch_one(&mut *tx)
    .await?;
    if username_taken {
        return Err(AppError::conflict(
            "username_taken",
            "Username is already in use",
        ));
    }

    let updated = sqlx::query(
        "UPDATE users
         SET email = $1, username = $2, updated_at = now()
         WHERE id = $3
         RETURNING id, email, username, password_hash, google_sub, created_at",
    )
    .bind(&next_email)
    .bind(&next_username)
    .bind(user_id)
    .fetch_one(&mut *tx)
    .await
    .map_err(map_user_unique_violation)?;

    tx.commit().await?;

    let password_hash: Option<String> = updated.get("password_hash");
    let google_sub: Option<String> = updated.get("google_sub");
    Ok(Json(build_account(
        updated.get("id"),
        updated.get("email"),
        updated.get("username"),
        password_hash.is_some(),
        google_sub.is_some(),
        updated.get("created_at"),
    )))
}

pub async fn change_password(
    AuthUser(user_id): AuthUser,
    State(state): State<AppState>,
    Json(req): Json<ChangePasswordRequest>,
) -> Result<StatusCode, AppError> {
    validate_password(&req.new_password)?;

    let existing_hash: Option<String> =
        sqlx::query_scalar("SELECT password_hash FROM users WHERE id = $1")
            .bind(user_id)
            .fetch_optional(&state.db)
            .await?
            .ok_or_else(|| AppError::not_found("Account not found"))?;

    if let Some(hash) = existing_hash {
        let current = req.current_password.ok_or_else(|| {
            AppError::validation("Current password is required")
        })?;
        let ok = tokio::task::spawn_blocking(move || verify_password(&current, &hash))
            .await
            .map_err(|e| AppError::internal(format!("Task join error: {e}")))??;
        if !ok {
            return Err(AppError::unauthorized(
                "invalid_credentials",
                "Current password is incorrect",
            ));
        }
    }

    let next = req.new_password;
    let new_hash = tokio::task::spawn_blocking(move || hash_password(&next))
        .await
        .map_err(|e| AppError::internal(format!("Task join error: {e}")))??;

    sqlx::query("UPDATE users SET password_hash = $1, updated_at = now() WHERE id = $2")
        .bind(new_hash)
        .bind(user_id)
        .execute(&state.db)
        .await?;

    Ok(StatusCode::NO_CONTENT)
}

pub async fn link_google(
    AuthUser(user_id): AuthUser,
    State(state): State<AppState>,
    Json(req): Json<LinkGoogleRequest>,
) -> Result<Json<RemoteAccount>, AppError> {
    let identity = state.google.verify_id_token(&req.id_token).await?;

    let mut tx = state.db.begin().await?;
    let current = sqlx::query(
        "SELECT id, email, username, password_hash, google_sub, created_at
         FROM users WHERE id = $1 FOR UPDATE",
    )
    .bind(user_id)
    .fetch_optional(&mut *tx)
    .await?
    .ok_or_else(|| AppError::not_found("Account not found"))?;

    let owner: Option<Uuid> =
        sqlx::query_scalar("SELECT id FROM users WHERE google_sub = $1")
            .bind(&identity.sub)
            .fetch_optional(&mut *tx)
            .await?;

    if let Some(owner_id) = owner {
        if owner_id != user_id {
            return Err(AppError::conflict(
                "google_already_linked",
                "This Google account is already linked to another account",
            ));
        }
    }

    let existing_sub: Option<String> = current.get("google_sub");
    if let Some(sub) = existing_sub {
        if sub != identity.sub {
            return Err(AppError::conflict(
                "already_exists",
                "Another Google account is already linked to this account",
            ));
        }
    } else {
        sqlx::query("UPDATE users SET google_sub = $1, updated_at = now() WHERE id = $2")
            .bind(&identity.sub)
            .bind(user_id)
            .execute(&mut *tx)
            .await
            .map_err(map_user_unique_violation)?;
    }

    tx.commit().await?;

    let password_hash: Option<String> = current.get("password_hash");
    Ok(Json(build_account(
        current.get("id"),
        current.get("email"),
        current.get("username"),
        password_hash.is_some(),
        true,
        current.get("created_at"),
    )))
}

pub async fn delete_account(
    AuthUser(user_id): AuthUser,
    State(state): State<AppState>,
) -> Result<StatusCode, AppError> {
    let result = sqlx::query("DELETE FROM users WHERE id = $1")
        .bind(user_id)
        .execute(&state.db)
        .await?;
    if result.rows_affected() == 0 {
        return Err(AppError::not_found("Account not found"));
    }

    let user_dir = state.config.images_dir.join(user_id.to_string());
    match tokio::fs::remove_dir_all(&user_dir).await {
        Ok(()) => {}
        Err(e) if e.kind() == std::io::ErrorKind::NotFound => {}
        Err(e) => tracing::warn!(error = %e, path = %user_dir.display(), "failed to remove user images dir"),
    }

    Ok(StatusCode::NO_CONTENT)
}
