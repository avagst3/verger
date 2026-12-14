use std::io::{Cursor, Read, Write};

use axum::{
    body::Bytes,
    extract::State,
    http::{
        header::{CONTENT_DISPOSITION, CONTENT_TYPE},
        HeaderValue, StatusCode,
    },
    response::IntoResponse,
    Json,
};
use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use sqlx::Row;
use uuid::Uuid;
use zip::{write::SimpleFileOptions, CompressionMethod, ZipArchive, ZipWriter};

use crate::{
    auth::AuthUser,
    error::AppError,
    routes::{
        auth::{fetch_account, RemoteAccount},
        images::{detect_image_type, extension_for_mime, user_image_path, write_image_atomic},
        sync::{
            fetch_comments_since, fetch_fruits_since, fetch_lines_since, fetch_notes_since,
            fetch_orchards_since, fetch_trees_since, CommentRecord, FruitRecord, LineRecord,
            NoteRecord, OrchardRecord, TreeRecord,
        },
    },
    AppState,
};

const BACKUP_FORMAT_VERSION: u32 = 1;

#[derive(Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
struct BackupManifest {
    version: u32,
    exported_at: DateTime<Utc>,
    user_id: Uuid,
    username: String,
    email: String,
    counts: BackupCounts,
}

#[derive(Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
struct BackupCounts {
    fruits: usize,
    orchards: usize,
    lines: usize,
    trees: usize,
    comments: usize,
    notes: usize,
    images: usize,
}

#[derive(Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
struct BackupImageEntry {
    id: Uuid,
    content_type: String,
    size_bytes: i64,
    filename: String,
}

#[derive(Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
struct BackupData {
    fruits: Vec<FruitRecord>,
    orchards: Vec<OrchardRecord>,
    lines: Vec<LineRecord>,
    trees: Vec<TreeRecord>,
    comments: Vec<CommentRecord>,
    notes: Vec<NoteRecord>,
    #[serde(default)]
    images: Vec<BackupImageEntry>,
}

#[derive(Debug, Serialize)]
#[serde(rename_all = "camelCase")]
struct BackupPayload {
    account: RemoteAccount,
    #[serde(flatten)]
    data: BackupData,
}

#[derive(Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct RestoreResponse {
    pub restored_rows: usize,
    pub restored_images: usize,
}

pub async fn export_backup(
    AuthUser(user_id): AuthUser,
    State(state): State<AppState>,
) -> Result<impl IntoResponse, AppError> {
    let account = fetch_account(&state.db, user_id).await?;
    let (fruits, _) = fetch_fruits_since(&state.db, user_id, -1).await?;
    let (orchards, _) = fetch_orchards_since(&state.db, user_id, -1).await?;
    let (lines, _) = fetch_lines_since(&state.db, user_id, -1).await?;
    let (trees, _) = fetch_trees_since(&state.db, user_id, -1).await?;
    let (comments, _) = fetch_comments_since(&state.db, user_id, -1).await?;
    let (notes, _) = fetch_notes_since(&state.db, user_id, -1).await?;

    let image_rows = sqlx::query(
        "SELECT id, content_type, size_bytes FROM images WHERE user_id = $1 ORDER BY created_at ASC",
    )
    .bind(user_id)
    .fetch_all(&state.db)
    .await?;

    let mut image_entries = Vec::new();
    let mut image_blobs = Vec::new();
    for row in image_rows {
        let id: Uuid = row.get("id");
        let content_type: String = row.get("content_type");
        let size_bytes: i64 = row.get("size_bytes");
        let path = user_image_path(&state.config.images_dir, user_id, id);
        match tokio::fs::read(&path).await {
            Ok(bytes) => {
                let ext = extension_for_mime(&content_type);
                let filename = format!("images/{id}.{ext}");
                image_entries.push(BackupImageEntry {
                    id,
                    content_type,
                    size_bytes,
                    filename: filename.clone(),
                });
                image_blobs.push((filename, bytes));
            }
            Err(e) if e.kind() == std::io::ErrorKind::NotFound => {
                tracing::warn!(image_id = %id, "image metadata present but file missing during backup");
            }
            Err(e) => return Err(AppError::Io(e)),
        }
    }

    let now = Utc::now();
    let manifest = BackupManifest {
        version: BACKUP_FORMAT_VERSION,
        exported_at: now,
        user_id: account.id,
        username: account.username.clone(),
        email: account.email.clone(),
        counts: BackupCounts {
            fruits: fruits.len(),
            orchards: orchards.len(),
            lines: lines.len(),
            trees: trees.len(),
            comments: comments.len(),
            notes: notes.len(),
            images: image_entries.len(),
        },
    };

    let payload = BackupPayload {
        account,
        data: BackupData {
            fruits,
            orchards,
            lines,
            trees,
            comments,
            notes,
            images: image_entries,
        },
    };

    let manifest_json = serde_json::to_vec_pretty(&manifest)
        .map_err(|e| AppError::internal(format!("Failed to serialize manifest: {e}")))?;
    let data_json = serde_json::to_vec_pretty(&payload)
        .map_err(|e| AppError::internal(format!("Failed to serialize backup data: {e}")))?;

    let zip_bytes = tokio::task::spawn_blocking(move || -> Result<Vec<u8>, AppError> {
        let cursor = Cursor::new(Vec::new());
        let mut zip = ZipWriter::new(cursor);
        let opts = SimpleFileOptions::default().compression_method(CompressionMethod::Deflated);
        let stored_opts = SimpleFileOptions::default().compression_method(CompressionMethod::Stored);

        zip.start_file("manifest.json", opts)
            .map_err(|e| AppError::internal(format!("ZIP error: {e}")))?;
        zip.write_all(&manifest_json)?;

        zip.start_file("data.json", opts)
            .map_err(|e| AppError::internal(format!("ZIP error: {e}")))?;
        zip.write_all(&data_json)?;

        for (filename, bytes) in image_blobs {
            zip.start_file(filename, stored_opts)
                .map_err(|e| AppError::internal(format!("ZIP error: {e}")))?;
            zip.write_all(&bytes)?;
        }

        let inner = zip
            .finish()
            .map_err(|e| AppError::internal(format!("ZIP finish error: {e}")))?;
        Ok(inner.into_inner())
    })
    .await
    .map_err(|e| AppError::internal(format!("Task join error: {e}")))??;

    let stamp = now.format("%Y%m%dT%H%M%SZ");
    let disp = HeaderValue::from_str(&format!(
        "attachment; filename=\"verger-backup-{stamp}.zip\""
    ))
    .unwrap_or_else(|_| HeaderValue::from_static("attachment; filename=\"verger-backup.zip\""));

    Ok((
        StatusCode::OK,
        [
            (CONTENT_TYPE, HeaderValue::from_static("application/zip")),
            (CONTENT_DISPOSITION, disp),
        ],
        zip_bytes,
    ))
}

struct ParsedBackup {
    data: BackupData,
    images: Vec<(Uuid, &'static str, Vec<u8>)>,
}

pub async fn restore_backup(
    AuthUser(user_id): AuthUser,
    State(state): State<AppState>,
    body: Bytes,
) -> Result<Json<RestoreResponse>, AppError> {
    if body.is_empty() {
        return Err(AppError::validation("Backup archive is empty"));
    }

    let max_image_bytes = state.config.max_image_bytes;
    let parsed = tokio::task::spawn_blocking(move || parse_backup_zip(&body, max_image_bytes))
        .await
        .map_err(|e| AppError::internal(format!("Task join error: {e}")))??;

    // Write image files first before committing metadata in DB.
    for (img_id, _mime, bytes) in &parsed.images {
        write_image_atomic(&state.config.images_dir, user_id, *img_id, bytes).await?;
    }

    let mut tx = state.db.begin().await?;
    let mut restored_rows = 0usize;

    for rec in &parsed.data.fruits {
        sqlx::query(
            "INSERT INTO fruits (
                id, user_id, name, type, flowering_from, flowering_to,
                harvest_from, harvest_to, description, illustration_image_id,
                created_at, updated_at, deleted_at, seq
             ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, nextval('sync_seq'))
             ON CONFLICT (id) DO UPDATE SET
                name = EXCLUDED.name,
                type = EXCLUDED.type,
                flowering_from = EXCLUDED.flowering_from,
                flowering_to = EXCLUDED.flowering_to,
                harvest_from = EXCLUDED.harvest_from,
                harvest_to = EXCLUDED.harvest_to,
                description = EXCLUDED.description,
                illustration_image_id = EXCLUDED.illustration_image_id,
                updated_at = EXCLUDED.updated_at,
                deleted_at = EXCLUDED.deleted_at,
                seq = nextval('sync_seq')
             WHERE fruits.user_id = $2",
        )
        .bind(rec.id)
        .bind(user_id)
        .bind(&rec.name)
        .bind(&rec.kind)
        .bind(rec.flowering_from)
        .bind(rec.flowering_to)
        .bind(rec.harvest_from)
        .bind(rec.harvest_to)
        .bind(&rec.description)
        .bind(rec.illustration_image_id)
        .bind(rec.created_at)
        .bind(rec.updated_at)
        .bind(rec.deleted_at)
        .execute(&mut *tx)
        .await?;
        restored_rows += 1;
    }

    for rec in &parsed.data.orchards {
        sqlx::query(
            "INSERT INTO orchards (
                id, user_id, name, place, description, illustration_image_id, map_image_id,
                created_at, updated_at, deleted_at, seq
             ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, nextval('sync_seq'))
             ON CONFLICT (id) DO UPDATE SET
                name = EXCLUDED.name,
                place = EXCLUDED.place,
                description = EXCLUDED.description,
                illustration_image_id = EXCLUDED.illustration_image_id,
                map_image_id = EXCLUDED.map_image_id,
                updated_at = EXCLUDED.updated_at,
                deleted_at = EXCLUDED.deleted_at,
                seq = nextval('sync_seq')
             WHERE orchards.user_id = $2",
        )
        .bind(rec.id)
        .bind(user_id)
        .bind(&rec.name)
        .bind(&rec.place)
        .bind(&rec.description)
        .bind(rec.illustration_image_id)
        .bind(rec.map_image_id)
        .bind(rec.created_at)
        .bind(rec.updated_at)
        .bind(rec.deleted_at)
        .execute(&mut *tx)
        .await?;
        restored_rows += 1;
    }

    // Park line codes that are part of the restore so shifted codes never collide mid-loop.
    if !parsed.data.lines.is_empty() {
        let line_ids: Vec<Uuid> = parsed.data.lines.iter().map(|l| l.id).collect();
        sqlx::query(
            "UPDATE lines SET code = '~' || id::text WHERE user_id = $1 AND id = ANY($2)",
        )
        .bind(user_id)
        .bind(&line_ids)
        .execute(&mut *tx)
        .await?;
    }

    for rec in &parsed.data.lines {
        sqlx::query(
            "INSERT INTO lines (
                id, user_id, orchard_id, code, created_at, updated_at, deleted_at, seq
             ) VALUES ($1, $2, $3, $4, $5, $6, $7, nextval('sync_seq'))
             ON CONFLICT (id) DO UPDATE SET
                orchard_id = EXCLUDED.orchard_id,
                code = EXCLUDED.code,
                updated_at = EXCLUDED.updated_at,
                deleted_at = EXCLUDED.deleted_at,
                seq = nextval('sync_seq')
             WHERE lines.user_id = $2",
        )
        .bind(rec.id)
        .bind(user_id)
        .bind(rec.orchard_id)
        .bind(&rec.code)
        .bind(rec.created_at)
        .bind(rec.updated_at)
        .bind(rec.deleted_at)
        .execute(&mut *tx)
        .await?;
        restored_rows += 1;
    }

    for rec in &parsed.data.trees {
        sqlx::query(
            "INSERT INTO trees (
                id, user_id, line_id, fruit_id, name, description, planted_at, position,
                created_at, updated_at, deleted_at, seq
             ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, nextval('sync_seq'))
             ON CONFLICT (id) DO UPDATE SET
                line_id = EXCLUDED.line_id,
                fruit_id = EXCLUDED.fruit_id,
                name = EXCLUDED.name,
                description = EXCLUDED.description,
                planted_at = EXCLUDED.planted_at,
                position = EXCLUDED.position,
                updated_at = EXCLUDED.updated_at,
                deleted_at = EXCLUDED.deleted_at,
                seq = nextval('sync_seq')
             WHERE trees.user_id = $2",
        )
        .bind(rec.id)
        .bind(user_id)
        .bind(rec.line_id)
        .bind(rec.fruit_id)
        .bind(&rec.name)
        .bind(&rec.description)
        .bind(rec.planted_at)
        .bind(rec.position)
        .bind(rec.created_at)
        .bind(rec.updated_at)
        .bind(rec.deleted_at)
        .execute(&mut *tx)
        .await?;
        restored_rows += 1;
    }

    for rec in &parsed.data.comments {
        sqlx::query(
            "INSERT INTO comments (
                id, user_id, tree_id, date, content, created_at, updated_at, deleted_at, seq
             ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, nextval('sync_seq'))
             ON CONFLICT (id) DO UPDATE SET
                tree_id = EXCLUDED.tree_id,
                date = EXCLUDED.date,
                content = EXCLUDED.content,
                updated_at = EXCLUDED.updated_at,
                deleted_at = EXCLUDED.deleted_at,
                seq = nextval('sync_seq')
             WHERE comments.user_id = $2",
        )
        .bind(rec.id)
        .bind(user_id)
        .bind(rec.tree_id)
        .bind(rec.date)
        .bind(&rec.content)
        .bind(rec.created_at)
        .bind(rec.updated_at)
        .bind(rec.deleted_at)
        .execute(&mut *tx)
        .await?;
        restored_rows += 1;
    }

    for rec in &parsed.data.notes {
        sqlx::query(
            "INSERT INTO notes (
                id, user_id, date, title, content, body, created_at, updated_at, deleted_at, seq
             ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, nextval('sync_seq'))
             ON CONFLICT (id) DO UPDATE SET
                date = EXCLUDED.date,
                title = EXCLUDED.title,
                content = EXCLUDED.content,
                body = EXCLUDED.body,
                updated_at = EXCLUDED.updated_at,
                deleted_at = EXCLUDED.deleted_at,
                seq = nextval('sync_seq')
             WHERE notes.user_id = $2",
        )
        .bind(rec.id)
        .bind(user_id)
        .bind(rec.date)
        .bind(&rec.title)
        .bind(&rec.content)
        .bind(&rec.body)
        .bind(rec.created_at)
        .bind(rec.updated_at)
        .bind(rec.deleted_at)
        .execute(&mut *tx)
        .await?;
        restored_rows += 1;
    }

    for (img_id, content_type, bytes) in &parsed.images {
        sqlx::query(
            "INSERT INTO images (id, user_id, content_type, size_bytes)
             VALUES ($1, $2, $3, $4)
             ON CONFLICT (id) DO UPDATE SET
                content_type = EXCLUDED.content_type,
                size_bytes = EXCLUDED.size_bytes
             WHERE images.user_id = $2",
        )
        .bind(img_id)
        .bind(user_id)
        .bind(*content_type)
        .bind(bytes.len() as i64)
        .execute(&mut *tx)
        .await?;
    }

    tx.commit().await?;

    Ok(Json(RestoreResponse {
        restored_rows,
        restored_images: parsed.images.len(),
    }))
}

fn parse_backup_zip(bytes: &[u8], max_image_bytes: usize) -> Result<ParsedBackup, AppError> {
    let mut archive = ZipArchive::new(Cursor::new(bytes))
        .map_err(|e| AppError::validation(format!("Invalid ZIP archive: {e}")))?;

    {
        let mut manifest_file = archive
            .by_name("manifest.json")
            .map_err(|_| AppError::validation("Backup archive missing manifest.json"))?;
        let mut buf = Vec::new();
        manifest_file.read_to_end(&mut buf)?;
        let manifest: BackupManifest = serde_json::from_slice(&buf)
            .map_err(|e| AppError::validation(format!("Invalid manifest.json: {e}")))?;
        if manifest.version != BACKUP_FORMAT_VERSION {
            return Err(AppError::validation(format!(
                "Unsupported backup version: {}",
                manifest.version
            )));
        }
    }

    let data: BackupData = {
        let mut data_file = archive
            .by_name("data.json")
            .map_err(|_| AppError::validation("Backup archive missing data.json"))?;
        let mut buf = Vec::new();
        data_file.read_to_end(&mut buf)?;
        serde_json::from_slice(&buf)
            .map_err(|e| AppError::validation(format!("Invalid data.json: {e}")))?
    };

    let mut images = Vec::new();
    for idx in 0..archive.len() {
        let mut entry = archive
            .by_index(idx)
            .map_err(|e| AppError::validation(format!("Corrupt ZIP entry: {e}")))?;
        let name = entry.name().to_string();
        if entry.is_dir() || !name.starts_with("images/") {
            continue;
        }
        let stem = name
            .strip_prefix("images/")
            .and_then(|s| s.split('.').next())
            .unwrap_or("");
        let Ok(image_id) = Uuid::parse_str(stem) else {
            return Err(AppError::validation(format!(
                "Invalid image filename in backup: {name}"
            )));
        };
        if entry.size() as usize > max_image_bytes {
            return Err(AppError::validation(format!(
                "Backup image {name} exceeds maximum allowed size"
            )));
        }
        let mut buf = Vec::with_capacity(entry.size() as usize);
        entry.read_to_end(&mut buf)?;
        let (mime, _) = detect_image_type(&buf).ok_or_else(|| {
            AppError::validation(format!("Invalid image bytes for {name} in backup"))
        })?;
        images.push((image_id, mime, buf));
    }

    Ok(ParsedBackup { data, images })
}
