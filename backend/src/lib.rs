pub mod auth;
pub mod config;
pub mod error;
pub mod routes;

use std::sync::Arc;

use axum::{
    extract::DefaultBodyLimit,
    routing::{delete, get, patch, post, put},
    Router,
};
use sqlx::PgPool;
use tower_http::{
    cors::{Any, CorsLayer},
    trace::TraceLayer,
};

use crate::{auth::google::GoogleVerifier, config::Config};

#[derive(Clone)]
pub struct AppState {
    pub db: PgPool,
    pub config: Arc<Config>,
    pub google: Arc<GoogleVerifier>,
}

impl AppState {
    pub fn new(db: PgPool, config: Config) -> Self {
        let google = Arc::new(GoogleVerifier::new(config.google_client_ids.clone()));
        Self {
            db,
            config: Arc::new(config),
            google,
        }
    }
}

pub fn app(state: AppState) -> Router {
    let max_image_bytes = state.config.max_image_bytes;
    let max_backup_bytes: usize = 100 * 1024 * 1024;

    let image_upload = Router::new()
        .route("/images/{id}", put(routes::images::upload))
        .layer(DefaultBodyLimit::max(max_image_bytes));

    let backup_restore = Router::new()
        .route("/account/backup/restore", post(routes::backup::restore_backup))
        .layer(DefaultBodyLimit::max(max_backup_bytes));

    let cors = CorsLayer::new()
        .allow_origin(Any)
        .allow_methods(Any)
        .allow_headers(Any);

    Router::new()
        .route("/health", get(routes::health::health))
        .route("/auth/register", post(routes::auth::register))
        .route("/auth/login", post(routes::auth::login))
        .route("/auth/refresh", post(routes::auth::refresh))
        .route("/auth/logout", post(routes::auth::logout))
        .route("/auth/google", post(routes::auth::google_sign_in))
        .route("/account", get(routes::account::get_account))
        .route("/account", patch(routes::account::update_account))
        .route("/account", delete(routes::account::delete_account))
        .route("/account/password", put(routes::account::change_password))
        .route("/account/google", post(routes::account::link_google))
        .route("/account/backup", get(routes::backup::export_backup))
        .route("/sync/push", post(routes::sync::push))
        .route("/sync/pull", get(routes::sync::pull))
        .route("/images/missing", post(routes::images::missing))
        .route("/images/{id}", get(routes::images::download))
        .route("/images/{id}", delete(routes::images::delete))
        .merge(image_upload)
        .merge(backup_restore)
        .layer(TraceLayer::new_for_http())
        .layer(cors)
        .with_state(state)
}
