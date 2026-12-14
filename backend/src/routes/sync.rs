use axum::{
    extract::{Query, State},
    Json,
};
use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use sqlx::{Connection, PgPool, Postgres, Row, Transaction};
use uuid::Uuid;

use crate::{auth::AuthUser, error::AppError, AppState};

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct FruitRecord {
    pub id: Uuid,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
    pub deleted_at: Option<DateTime<Utc>>,
    pub name: String,
    #[serde(rename = "type")]
    pub kind: Option<String>,
    pub flowering_from: Option<i32>,
    pub flowering_to: Option<i32>,
    pub harvest_from: Option<i32>,
    pub harvest_to: Option<i32>,
    pub description: Option<String>,
    pub illustration_image_id: Option<Uuid>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct OrchardRecord {
    pub id: Uuid,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
    pub deleted_at: Option<DateTime<Utc>>,
    pub name: String,
    pub place: String,
    pub description: Option<String>,
    pub illustration_image_id: Option<Uuid>,
    pub map_image_id: Option<Uuid>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LineRecord {
    pub id: Uuid,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
    pub deleted_at: Option<DateTime<Utc>>,
    pub orchard_id: Uuid,
    pub code: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct TreeRecord {
    pub id: Uuid,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
    pub deleted_at: Option<DateTime<Utc>>,
    pub line_id: Uuid,
    pub fruit_id: Option<Uuid>,
    pub name: String,
    pub description: Option<String>,
    pub planted_at: Option<DateTime<Utc>>,
    pub position: i32,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct CommentRecord {
    pub id: Uuid,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
    pub deleted_at: Option<DateTime<Utc>>,
    pub tree_id: Uuid,
    pub date: DateTime<Utc>,
    pub content: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct NoteRecord {
    pub id: Uuid,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
    pub deleted_at: Option<DateTime<Utc>>,
    pub date: DateTime<Utc>,
    pub title: String,
    pub content: String,
    pub body: Option<String>,
}

#[derive(Debug, Default, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct SyncPushRequest {
    #[serde(default)]
    pub fruits: Vec<FruitRecord>,
    #[serde(default)]
    pub orchards: Vec<OrchardRecord>,
    #[serde(default)]
    pub lines: Vec<LineRecord>,
    #[serde(default)]
    pub trees: Vec<TreeRecord>,
    #[serde(default)]
    pub comments: Vec<CommentRecord>,
    #[serde(default)]
    pub notes: Vec<NoteRecord>,
}

#[derive(Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct RejectedRecord {
    pub table: &'static str,
    pub id: Uuid,
    pub reason: &'static str,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub message: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub server_record: Option<serde_json::Value>,
}

#[derive(Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct SyncPushResponse {
    pub accepted: Vec<Uuid>,
    pub rejected: Vec<RejectedRecord>,
}

#[derive(Debug, Deserialize)]
pub struct SyncPullQuery {
    #[serde(default)]
    pub cursor: i64,
}

#[derive(Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct SyncChanges {
    pub fruits: Vec<FruitRecord>,
    pub orchards: Vec<OrchardRecord>,
    pub lines: Vec<LineRecord>,
    pub trees: Vec<TreeRecord>,
    pub comments: Vec<CommentRecord>,
    pub notes: Vec<NoteRecord>,
}

#[derive(Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct SyncPullResponse {
    pub cursor: i64,
    pub changes: SyncChanges,
}

enum PushOutcome {
    Accepted,
    Rejected(RejectedRecord),
}

pub async fn push(
    AuthUser(user_id): AuthUser,
    State(state): State<AppState>,
    Json(req): Json<SyncPushRequest>,
) -> Result<Json<SyncPushResponse>, AppError> {
    let mut tx = state.db.begin().await?;
    let mut accepted = Vec::new();
    let mut rejected = Vec::new();

    for rec in req.fruits {
        match push_fruit(&mut tx, user_id, &rec).await? {
            PushOutcome::Accepted => accepted.push(rec.id),
            PushOutcome::Rejected(r) => rejected.push(r),
        }
    }
    for rec in req.orchards {
        match push_orchard(&mut tx, user_id, &rec).await? {
            PushOutcome::Accepted => accepted.push(rec.id),
            PushOutcome::Rejected(r) => rejected.push(r),
        }
    }
    for rec in req.lines {
        match push_line(&mut tx, user_id, &rec).await? {
            PushOutcome::Accepted => accepted.push(rec.id),
            PushOutcome::Rejected(r) => rejected.push(r),
        }
    }
    for rec in req.trees {
        match push_tree(&mut tx, user_id, &rec).await? {
            PushOutcome::Accepted => accepted.push(rec.id),
            PushOutcome::Rejected(r) => rejected.push(r),
        }
    }
    for rec in req.comments {
        match push_comment(&mut tx, user_id, &rec).await? {
            PushOutcome::Accepted => accepted.push(rec.id),
            PushOutcome::Rejected(r) => rejected.push(r),
        }
    }
    for rec in req.notes {
        match push_note(&mut tx, user_id, &rec).await? {
            PushOutcome::Accepted => accepted.push(rec.id),
            PushOutcome::Rejected(r) => rejected.push(r),
        }
    }

    tx.commit().await?;
    Ok(Json(SyncPushResponse { accepted, rejected }))
}

pub async fn pull(
    AuthUser(user_id): AuthUser,
    State(state): State<AppState>,
    Query(query): Query<SyncPullQuery>,
) -> Result<Json<SyncPullResponse>, AppError> {
    let cursor = query.cursor.max(0);
    let mut max_cursor = cursor;

    let (fruits, f_max) = fetch_fruits_since(&state.db, user_id, cursor).await?;
    let (orchards, o_max) = fetch_orchards_since(&state.db, user_id, cursor).await?;
    let (lines, l_max) = fetch_lines_since(&state.db, user_id, cursor).await?;
    let (trees, t_max) = fetch_trees_since(&state.db, user_id, cursor).await?;
    let (comments, c_max) = fetch_comments_since(&state.db, user_id, cursor).await?;
    let (notes, n_max) = fetch_notes_since(&state.db, user_id, cursor).await?;

    for m in [f_max, o_max, l_max, t_max, c_max, n_max] {
        if m > max_cursor {
            max_cursor = m;
        }
    }

    Ok(Json(SyncPullResponse {
        cursor: max_cursor,
        changes: SyncChanges {
            fruits,
            orchards,
            lines,
            trees,
            comments,
            notes,
        },
    }))
}

struct ExistingMeta {
    owner: Uuid,
    updated_at: DateTime<Utc>,
    deleted_at: Option<DateTime<Utc>>,
}

fn check_existing<T: Serialize>(
    table: &'static str,
    id: Uuid,
    meta: ExistingMeta,
    user_id: Uuid,
    incoming_updated_at: DateTime<Utc>,
    existing_record: T,
) -> Result<Option<RejectedRecord>, AppError> {
    if meta.owner != user_id {
        return Ok(Some(RejectedRecord {
            table,
            id,
            reason: "forbidden",
            message: Some("Record belongs to another user".to_string()),
            server_record: None,
        }));
    }
    if meta.deleted_at.is_some() || meta.updated_at > incoming_updated_at {
        let val = serde_json::to_value(existing_record)
            .map_err(|e| AppError::internal(format!("JSON serialization error: {e}")))?;
        return Ok(Some(RejectedRecord {
            table,
            id,
            reason: "stale",
            message: None,
            server_record: Some(val),
        }));
    }
    Ok(None)
}

async fn check_parent_owner(
    tx: &mut Transaction<'_, Postgres>,
    parent_table: &str,
    parent_id: Uuid,
    user_id: Uuid,
    child_table: &'static str,
    child_id: Uuid,
) -> Result<Option<RejectedRecord>, AppError> {
    let query = format!("SELECT user_id FROM {parent_table} WHERE id = $1");
    let owner: Option<Uuid> = sqlx::query_scalar(&query)
        .bind(parent_id)
        .fetch_optional(&mut **tx)
        .await?;

    match owner {
        None => Ok(Some(RejectedRecord {
            table: child_table,
            id: child_id,
            reason: "missing_parent",
            message: Some(format!("Referenced {parent_table} record {parent_id} not found")),
            server_record: None,
        })),
        Some(o) if o != user_id => Ok(Some(RejectedRecord {
            table: child_table,
            id: child_id,
            reason: "forbidden",
            message: Some(format!("Referenced {parent_table} record belongs to another user")),
            server_record: None,
        })),
        Some(_) => Ok(None),
    }
}

async fn push_fruit(
    tx: &mut Transaction<'_, Postgres>,
    user_id: Uuid,
    rec: &FruitRecord,
) -> Result<PushOutcome, AppError> {
    if let Some(row) = sqlx::query(
        "SELECT user_id, id, created_at, updated_at, deleted_at, name, type,
                flowering_from, flowering_to, harvest_from, harvest_to,
                description, illustration_image_id
         FROM fruits WHERE id = $1 FOR UPDATE",
    )
    .bind(rec.id)
    .fetch_optional(&mut **tx)
    .await?
    {
        let owner: Uuid = row.get("user_id");
        let existing = row_to_fruit(&row);
        if let Some(rej) = check_existing(
            "fruits",
            rec.id,
            ExistingMeta {
                owner,
                updated_at: existing.updated_at,
                deleted_at: existing.deleted_at,
            },
            user_id,
            rec.updated_at,
            existing,
        )? {
            return Ok(PushOutcome::Rejected(rej));
        }
    }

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
            seq = nextval('sync_seq')",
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
    .execute(&mut **tx)
    .await?;

    Ok(PushOutcome::Accepted)
}

async fn push_orchard(
    tx: &mut Transaction<'_, Postgres>,
    user_id: Uuid,
    rec: &OrchardRecord,
) -> Result<PushOutcome, AppError> {
    if let Some(row) = sqlx::query(
        "SELECT user_id, id, created_at, updated_at, deleted_at, name, place,
                description, illustration_image_id, map_image_id
         FROM orchards WHERE id = $1 FOR UPDATE",
    )
    .bind(rec.id)
    .fetch_optional(&mut **tx)
    .await?
    {
        let owner: Uuid = row.get("user_id");
        let existing = row_to_orchard(&row);
        if let Some(rej) = check_existing(
            "orchards",
            rec.id,
            ExistingMeta {
                owner,
                updated_at: existing.updated_at,
                deleted_at: existing.deleted_at,
            },
            user_id,
            rec.updated_at,
            existing,
        )? {
            return Ok(PushOutcome::Rejected(rej));
        }
    }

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
            seq = nextval('sync_seq')",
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
    .execute(&mut **tx)
    .await?;

    Ok(PushOutcome::Accepted)
}

async fn push_line(
    tx: &mut Transaction<'_, Postgres>,
    user_id: Uuid,
    rec: &LineRecord,
) -> Result<PushOutcome, AppError> {
    if let Some(rej) =
        check_parent_owner(tx, "orchards", rec.orchard_id, user_id, "lines", rec.id).await?
    {
        return Ok(PushOutcome::Rejected(rej));
    }

    if let Some(row) = sqlx::query(
        "SELECT user_id, id, created_at, updated_at, deleted_at, orchard_id, code
         FROM lines WHERE id = $1 FOR UPDATE",
    )
    .bind(rec.id)
    .fetch_optional(&mut **tx)
    .await?
    {
        let owner: Uuid = row.get("user_id");
        let existing = row_to_line(&row);
        if let Some(rej) = check_existing(
            "lines",
            rec.id,
            ExistingMeta {
                owner,
                updated_at: existing.updated_at,
                deleted_at: existing.deleted_at,
            },
            user_id,
            rec.updated_at,
            existing,
        )? {
            return Ok(PushOutcome::Rejected(rej));
        }
    }

    // Use a SAVEPOINT so a unique constraint conflict on (orchard_id, code)
    // rejects only this line without aborting the batch transaction.
    let mut sp = tx.begin().await?;
    let res = sqlx::query(
        "INSERT INTO lines (
            id, user_id, orchard_id, code, created_at, updated_at, deleted_at, seq
         ) VALUES ($1, $2, $3, $4, $5, $6, $7, nextval('sync_seq'))
         ON CONFLICT (id) DO UPDATE SET
            orchard_id = EXCLUDED.orchard_id,
            code = EXCLUDED.code,
            updated_at = EXCLUDED.updated_at,
            deleted_at = EXCLUDED.deleted_at,
            seq = nextval('sync_seq')",
    )
    .bind(rec.id)
    .bind(user_id)
    .bind(rec.orchard_id)
    .bind(&rec.code)
    .bind(rec.created_at)
    .bind(rec.updated_at)
    .bind(rec.deleted_at)
    .execute(&mut *sp)
    .await;

    match res {
        Ok(_) => {
            sp.commit().await?;
            Ok(PushOutcome::Accepted)
        }
        Err(sqlx::Error::Database(db_err)) if db_err.code().as_deref() == Some("23505") => {
            sp.rollback().await?;
            Ok(PushOutcome::Rejected(RejectedRecord {
                table: "lines",
                id: rec.id,
                reason: "conflict",
                message: Some("Value already used (lines_orchard_id_code_key)".to_string()),
                server_record: None,
            }))
        }
        Err(e) => Err(AppError::Db(e)),
    }
}

async fn push_tree(
    tx: &mut Transaction<'_, Postgres>,
    user_id: Uuid,
    rec: &TreeRecord,
) -> Result<PushOutcome, AppError> {
    if let Some(rej) =
        check_parent_owner(tx, "lines", rec.line_id, user_id, "trees", rec.id).await?
    {
        return Ok(PushOutcome::Rejected(rej));
    }
    if let Some(fruit_id) = rec.fruit_id {
        if let Some(rej) =
            check_parent_owner(tx, "fruits", fruit_id, user_id, "trees", rec.id).await?
        {
            return Ok(PushOutcome::Rejected(rej));
        }
    }

    if let Some(row) = sqlx::query(
        "SELECT user_id, id, created_at, updated_at, deleted_at, line_id, fruit_id,
                name, description, planted_at, position
         FROM trees WHERE id = $1 FOR UPDATE",
    )
    .bind(rec.id)
    .fetch_optional(&mut **tx)
    .await?
    {
        let owner: Uuid = row.get("user_id");
        let existing = row_to_tree(&row);
        if let Some(rej) = check_existing(
            "trees",
            rec.id,
            ExistingMeta {
                owner,
                updated_at: existing.updated_at,
                deleted_at: existing.deleted_at,
            },
            user_id,
            rec.updated_at,
            existing,
        )? {
            return Ok(PushOutcome::Rejected(rej));
        }
    }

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
            seq = nextval('sync_seq')",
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
    .execute(&mut **tx)
    .await?;

    Ok(PushOutcome::Accepted)
}

async fn push_comment(
    tx: &mut Transaction<'_, Postgres>,
    user_id: Uuid,
    rec: &CommentRecord,
) -> Result<PushOutcome, AppError> {
    if let Some(rej) =
        check_parent_owner(tx, "trees", rec.tree_id, user_id, "comments", rec.id).await?
    {
        return Ok(PushOutcome::Rejected(rej));
    }

    if let Some(row) = sqlx::query(
        "SELECT user_id, id, created_at, updated_at, deleted_at, tree_id, date, content
         FROM comments WHERE id = $1 FOR UPDATE",
    )
    .bind(rec.id)
    .fetch_optional(&mut **tx)
    .await?
    {
        let owner: Uuid = row.get("user_id");
        let existing = row_to_comment(&row);
        if let Some(rej) = check_existing(
            "comments",
            rec.id,
            ExistingMeta {
                owner,
                updated_at: existing.updated_at,
                deleted_at: existing.deleted_at,
            },
            user_id,
            rec.updated_at,
            existing,
        )? {
            return Ok(PushOutcome::Rejected(rej));
        }
    }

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
            seq = nextval('sync_seq')",
    )
    .bind(rec.id)
    .bind(user_id)
    .bind(rec.tree_id)
    .bind(rec.date)
    .bind(&rec.content)
    .bind(rec.created_at)
    .bind(rec.updated_at)
    .bind(rec.deleted_at)
    .execute(&mut **tx)
    .await?;

    Ok(PushOutcome::Accepted)
}

async fn push_note(
    tx: &mut Transaction<'_, Postgres>,
    user_id: Uuid,
    rec: &NoteRecord,
) -> Result<PushOutcome, AppError> {
    if let Some(row) = sqlx::query(
        "SELECT user_id, id, created_at, updated_at, deleted_at, date, title, content, body
         FROM notes WHERE id = $1 FOR UPDATE",
    )
    .bind(rec.id)
    .fetch_optional(&mut **tx)
    .await?
    {
        let owner: Uuid = row.get("user_id");
        let existing = row_to_note(&row);
        if let Some(rej) = check_existing(
            "notes",
            rec.id,
            ExistingMeta {
                owner,
                updated_at: existing.updated_at,
                deleted_at: existing.deleted_at,
            },
            user_id,
            rec.updated_at,
            existing,
        )? {
            return Ok(PushOutcome::Rejected(rej));
        }
    }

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
            seq = nextval('sync_seq')",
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
    .execute(&mut **tx)
    .await?;

    Ok(PushOutcome::Accepted)
}

pub async fn fetch_fruits_since(
    db: &PgPool,
    user_id: Uuid,
    cursor: i64,
) -> Result<(Vec<FruitRecord>, i64), AppError> {
    let rows = sqlx::query(
        "SELECT id, created_at, updated_at, deleted_at, name, type,
                flowering_from, flowering_to, harvest_from, harvest_to,
                description, illustration_image_id, seq
         FROM fruits WHERE user_id = $1 AND seq > $2 ORDER BY seq ASC",
    )
    .bind(user_id)
    .bind(cursor)
    .fetch_all(db)
    .await?;

    let mut max_seq = cursor;
    let items = rows
        .iter()
        .map(|r| {
            let seq: i64 = r.get("seq");
            if seq > max_seq {
                max_seq = seq;
            }
            row_to_fruit(r)
        })
        .collect();
    Ok((items, max_seq))
}

pub async fn fetch_orchards_since(
    db: &PgPool,
    user_id: Uuid,
    cursor: i64,
) -> Result<(Vec<OrchardRecord>, i64), AppError> {
    let rows = sqlx::query(
        "SELECT id, created_at, updated_at, deleted_at, name, place,
                description, illustration_image_id, map_image_id, seq
         FROM orchards WHERE user_id = $1 AND seq > $2 ORDER BY seq ASC",
    )
    .bind(user_id)
    .bind(cursor)
    .fetch_all(db)
    .await?;

    let mut max_seq = cursor;
    let items = rows
        .iter()
        .map(|r| {
            let seq: i64 = r.get("seq");
            if seq > max_seq {
                max_seq = seq;
            }
            row_to_orchard(r)
        })
        .collect();
    Ok((items, max_seq))
}

pub async fn fetch_lines_since(
    db: &PgPool,
    user_id: Uuid,
    cursor: i64,
) -> Result<(Vec<LineRecord>, i64), AppError> {
    let rows = sqlx::query(
        "SELECT id, created_at, updated_at, deleted_at, orchard_id, code, seq
         FROM lines WHERE user_id = $1 AND seq > $2 ORDER BY seq ASC",
    )
    .bind(user_id)
    .bind(cursor)
    .fetch_all(db)
    .await?;

    let mut max_seq = cursor;
    let items = rows
        .iter()
        .map(|r| {
            let seq: i64 = r.get("seq");
            if seq > max_seq {
                max_seq = seq;
            }
            row_to_line(r)
        })
        .collect();
    Ok((items, max_seq))
}

pub async fn fetch_trees_since(
    db: &PgPool,
    user_id: Uuid,
    cursor: i64,
) -> Result<(Vec<TreeRecord>, i64), AppError> {
    let rows = sqlx::query(
        "SELECT id, created_at, updated_at, deleted_at, line_id, fruit_id,
                name, description, planted_at, position, seq
         FROM trees WHERE user_id = $1 AND seq > $2 ORDER BY seq ASC",
    )
    .bind(user_id)
    .bind(cursor)
    .fetch_all(db)
    .await?;

    let mut max_seq = cursor;
    let items = rows
        .iter()
        .map(|r| {
            let seq: i64 = r.get("seq");
            if seq > max_seq {
                max_seq = seq;
            }
            row_to_tree(r)
        })
        .collect();
    Ok((items, max_seq))
}

pub async fn fetch_comments_since(
    db: &PgPool,
    user_id: Uuid,
    cursor: i64,
) -> Result<(Vec<CommentRecord>, i64), AppError> {
    let rows = sqlx::query(
        "SELECT id, created_at, updated_at, deleted_at, tree_id, date, content, seq
         FROM comments WHERE user_id = $1 AND seq > $2 ORDER BY seq ASC",
    )
    .bind(user_id)
    .bind(cursor)
    .fetch_all(db)
    .await?;

    let mut max_seq = cursor;
    let items = rows
        .iter()
        .map(|r| {
            let seq: i64 = r.get("seq");
            if seq > max_seq {
                max_seq = seq;
            }
            row_to_comment(r)
        })
        .collect();
    Ok((items, max_seq))
}

pub async fn fetch_notes_since(
    db: &PgPool,
    user_id: Uuid,
    cursor: i64,
) -> Result<(Vec<NoteRecord>, i64), AppError> {
    let rows = sqlx::query(
        "SELECT id, created_at, updated_at, deleted_at, date, title, content, body, seq
         FROM notes WHERE user_id = $1 AND seq > $2 ORDER BY seq ASC",
    )
    .bind(user_id)
    .bind(cursor)
    .fetch_all(db)
    .await?;

    let mut max_seq = cursor;
    let items = rows
        .iter()
        .map(|r| {
            let seq: i64 = r.get("seq");
            if seq > max_seq {
                max_seq = seq;
            }
            row_to_note(r)
        })
        .collect();
    Ok((items, max_seq))
}

fn row_to_fruit(r: &sqlx::postgres::PgRow) -> FruitRecord {
    FruitRecord {
        id: r.get("id"),
        created_at: r.get("created_at"),
        updated_at: r.get("updated_at"),
        deleted_at: r.get("deleted_at"),
        name: r.get("name"),
        kind: r.get("type"),
        flowering_from: r.get("flowering_from"),
        flowering_to: r.get("flowering_to"),
        harvest_from: r.get("harvest_from"),
        harvest_to: r.get("harvest_to"),
        description: r.get("description"),
        illustration_image_id: r.get("illustration_image_id"),
    }
}

fn row_to_orchard(r: &sqlx::postgres::PgRow) -> OrchardRecord {
    OrchardRecord {
        id: r.get("id"),
        created_at: r.get("created_at"),
        updated_at: r.get("updated_at"),
        deleted_at: r.get("deleted_at"),
        name: r.get("name"),
        place: r.get("place"),
        description: r.get("description"),
        illustration_image_id: r.get("illustration_image_id"),
        map_image_id: r.get("map_image_id"),
    }
}

fn row_to_line(r: &sqlx::postgres::PgRow) -> LineRecord {
    LineRecord {
        id: r.get("id"),
        created_at: r.get("created_at"),
        updated_at: r.get("updated_at"),
        deleted_at: r.get("deleted_at"),
        orchard_id: r.get("orchard_id"),
        code: r.get("code"),
    }
}

fn row_to_tree(r: &sqlx::postgres::PgRow) -> TreeRecord {
    TreeRecord {
        id: r.get("id"),
        created_at: r.get("created_at"),
        updated_at: r.get("updated_at"),
        deleted_at: r.get("deleted_at"),
        line_id: r.get("line_id"),
        fruit_id: r.get("fruit_id"),
        name: r.get("name"),
        description: r.get("description"),
        planted_at: r.get("planted_at"),
        position: r.get("position"),
    }
}

fn row_to_comment(r: &sqlx::postgres::PgRow) -> CommentRecord {
    CommentRecord {
        id: r.get("id"),
        created_at: r.get("created_at"),
        updated_at: r.get("updated_at"),
        deleted_at: r.get("deleted_at"),
        tree_id: r.get("tree_id"),
        date: r.get("date"),
        content: r.get("content"),
    }
}

fn row_to_note(r: &sqlx::postgres::PgRow) -> NoteRecord {
    NoteRecord {
        id: r.get("id"),
        created_at: r.get("created_at"),
        updated_at: r.get("updated_at"),
        deleted_at: r.get("deleted_at"),
        date: r.get("date"),
        title: r.get("title"),
        content: r.get("content"),
        body: r.get("body"),
    }
}
