use std::{collections::HashSet, path::PathBuf};

use axum::{
    body::Bytes,
    extract::{Path, State},
    http::{header::CONTENT_TYPE, HeaderValue, StatusCode},
    response::IntoResponse,
    Json,
};
use serde::{Deserialize, Serialize};
use uuid::Uuid;

use crate::{auth::AuthUser, error::AppError, AppState};

#[derive(Debug, Deserialize)]
pub struct MissingImagesRequest {
    pub ids: Vec<Uuid>,
}

#[derive(Debug, Serialize)]
pub struct MissingImagesResponse {
    pub missing: Vec<Uuid>,
}

#[derive(Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct ImageUploadedResponse {
    pub id: Uuid,
    pub content_type: &'static str,
    pub size_bytes: usize,
}

pub fn user_image_path(images_dir: &std::path::Path, user_id: Uuid, image_id: Uuid) -> PathBuf {
    images_dir.join(user_id.to_string()).join(image_id.to_string())
}

/// Sniffs supported image formats from file magic bytes (never trusts client Content-Type).
pub fn detect_image_type(bytes: &[u8]) -> Option<(&'static str, &'static str)> {
    if bytes.len() >= 8 && &bytes[0..8] == b"\x89PNG\r\n\x1a\n" {
        return Some(("image/png", "png"));
    }
    if bytes.len() >= 3 && bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF {
        return Some(("image/jpeg", "jpg"));
    }
    if bytes.len() >= 6 && (&bytes[0..6] == b"GIF87a" || &bytes[0..6] == b"GIF89a") {
        return Some(("image/gif", "gif"));
    }
    if bytes.len() >= 12 && &bytes[0..4] == b"RIFF" && &bytes[8..12] == b"WEBP" {
        return Some(("image/webp", "webp"));
    }
    if bytes.len() >= 2 && &bytes[0..2] == b"BM" {
        return Some(("image/bmp", "bmp"));
    }
    if bytes.len() >= 12 && &bytes[4..8] == b"ftyp" {
        let brand = &bytes[8..12];
        if matches!(
            brand,
            b"heic" | b"heix" | b"hevc" | b"hevx" | b"mif1" | b"msf1"
        ) {
            return Some(("image/heic", "heic"));
        }
        if matches!(brand, b"avif" | b"avis") {
            return Some(("image/avif", "avif"));
        }
    }
    None
}

pub fn extension_for_mime(content_type: &str) -> &'static str {
    match content_type {
        "image/png" => "png",
        "image/jpeg" => "jpg",
        "image/gif" => "gif",
        "image/webp" => "webp",
        "image/bmp" => "bmp",
        "image/heic" => "heic",
        "image/avif" => "avif",
        _ => "bin",
    }
}

pub async fn write_image_atomic(
    images_dir: &std::path::Path,
    user_id: Uuid,
    image_id: Uuid,
    bytes: &[u8],
) -> Result<(), AppError> {
    let dir = images_dir.join(user_id.to_string());
    tokio::fs::create_dir_all(&dir).await?;
    let target = dir.join(image_id.to_string());
    let tmp = dir.join(format!("{image_id}.tmp.{}", Uuid::new_v4()));
    tokio::fs::write(&tmp, bytes).await?;
    tokio::fs::rename(&tmp, &target).await?;
    Ok(())
}

pub async fn missing(
    AuthUser(user_id): AuthUser,
    State(state): State<AppState>,
    Json(req): Json<MissingImagesRequest>,
) -> Result<Json<MissingImagesResponse>, AppError> {
    if req.ids.len() > 2000 {
        return Err(AppError::validation("Too many image ids in one request (max 2000)"));
    }
    if req.ids.is_empty() {
        return Ok(Json(MissingImagesResponse { missing: vec![] }));
    }

    let present_ids: Vec<Uuid> = sqlx::query_scalar(
        "SELECT id FROM images WHERE user_id = $1 AND id = ANY($2)",
    )
    .bind(user_id)
    .bind(&req.ids)
    .fetch_all(&state.db)
    .await?;

    let mut present_on_disk = HashSet::with_capacity(present_ids.len());
    for id in present_ids {
        let path = user_image_path(&state.config.images_dir, user_id, id);
        if tokio::fs::try_exists(&path).await.unwrap_or(false) {
            present_on_disk.insert(id);
        }
    }

    let missing = req
        .ids
        .into_iter()
        .filter(|id| !present_on_disk.contains(id))
        .collect();

    Ok(Json(MissingImagesResponse { missing }))
}

pub async fn upload(
    AuthUser(user_id): AuthUser,
    State(state): State<AppState>,
    Path(image_id): Path<Uuid>,
    body: Bytes,
) -> Result<(StatusCode, Json<ImageUploadedResponse>), AppError> {
    if body.is_empty() {
        return Err(AppError::validation("Image body is empty"));
    }
    if body.len() > state.config.max_image_bytes {
        return Err(AppError::new(
            StatusCode::PAYLOAD_TOO_LARGE,
            "payload_too_large",
            format!(
                "Image exceeds maximum size of {} bytes",
                state.config.max_image_bytes
            ),
        ));
    }

    let (content_type, _ext) = detect_image_type(&body).ok_or_else(|| {
        AppError::new(
            StatusCode::UNSUPPORTED_MEDIA_TYPE,
            "unsupported_media_type",
            "Unsupported or invalid image format",
        )
    })?;

    let existing_owner: Option<Uuid> =
        sqlx::query_scalar("SELECT user_id FROM images WHERE id = $1")
            .bind(image_id)
            .fetch_optional(&state.db)
            .await?;

    if let Some(owner) = existing_owner {
        if owner != user_id {
            return Err(AppError::forbidden("Image id belongs to another user"));
        }
    }

    write_image_atomic(&state.config.images_dir, user_id, image_id, &body).await?;

    let size_bytes = body.len() as i64;
    sqlx::query(
        "INSERT INTO images (id, user_id, content_type, size_bytes)
         VALUES ($1, $2, $3, $4)
         ON CONFLICT (id) DO UPDATE SET
            content_type = EXCLUDED.content_type,
            size_bytes = EXCLUDED.size_bytes",
    )
    .bind(image_id)
    .bind(user_id)
    .bind(content_type)
    .bind(size_bytes)
    .execute(&state.db)
    .await?;

    Ok((
        StatusCode::CREATED,
        Json(ImageUploadedResponse {
            id: image_id,
            content_type,
            size_bytes: body.len(),
        }),
    ))
}

pub async fn download(
    AuthUser(user_id): AuthUser,
    State(state): State<AppState>,
    Path(image_id): Path<Uuid>,
) -> Result<impl IntoResponse, AppError> {
    let content_type: Option<String> =
        sqlx::query_scalar("SELECT content_type FROM images WHERE id = $1 AND user_id = $2")
            .bind(image_id)
            .bind(user_id)
            .fetch_optional(&state.db)
            .await?;

    let Some(content_type) = content_type else {
        return Err(AppError::not_found("Image not found"));
    };

    let path = user_image_path(&state.config.images_dir, user_id, image_id);
    let bytes = match tokio::fs::read(&path).await {
        Ok(b) => b,
        Err(e) if e.kind() == std::io::ErrorKind::NotFound => {
            return Err(AppError::not_found("Image file not found"));
        }
        Err(e) => return Err(AppError::Io(e)),
    };

    let header_value = HeaderValue::from_str(&content_type)
        .unwrap_or_else(|_| HeaderValue::from_static("application/octet-stream"));

    Ok((StatusCode::OK, [(CONTENT_TYPE, header_value)], bytes))
}

pub async fn delete(
    AuthUser(user_id): AuthUser,
    State(state): State<AppState>,
    Path(image_id): Path<Uuid>,
) -> Result<StatusCode, AppError> {
    let existing_owner: Option<Uuid> =
        sqlx::query_scalar("SELECT user_id FROM images WHERE id = $1")
            .bind(image_id)
            .fetch_optional(&state.db)
            .await?;

    if let Some(owner) = existing_owner {
        if owner != user_id {
            return Err(AppError::forbidden("Image belongs to another user"));
        }
        sqlx::query("DELETE FROM images WHERE id = $1 AND user_id = $2")
            .bind(image_id)
            .bind(user_id)
            .execute(&state.db)
            .await?;
    }

    let path = user_image_path(&state.config.images_dir, user_id, image_id);
    match tokio::fs::remove_file(&path).await {
        Ok(()) => {}
        Err(e) if e.kind() == std::io::ErrorKind::NotFound => {}
        Err(e) => return Err(AppError::Io(e)),
    }

    Ok(StatusCode::NO_CONTENT)
}
