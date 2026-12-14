use std::time::Duration;

use sqlx::postgres::PgPoolOptions;
use tokio::net::TcpListener;
use tracing_subscriber::{layer::SubscriberExt, util::SubscriberInitExt, EnvFilter};
use verger_back::{app, config::Config, AppState};

#[tokio::main]
async fn main() {
    let _ = dotenvy::dotenv();

    tracing_subscriber::registry()
        .with(
            EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| EnvFilter::new("verger_back=info,tower_http=info")),
        )
        .with(tracing_subscriber::fmt::layer())
        .init();

    let config = Config::from_env().unwrap_or_else(|err| {
        tracing::error!("Configuration error: {err}");
        std::process::exit(1);
    });

    tokio::fs::create_dir_all(&config.images_dir)
        .await
        .unwrap_or_else(|err| {
            tracing::error!(
                path = %config.images_dir.display(),
                error = %err,
                "Failed to create IMAGES_DIR"
            );
            std::process::exit(1);
        });

    let pool = connect_with_retry(&config.database_url).await;

    sqlx::migrate!("./migrations")
        .run(&pool)
        .await
        .unwrap_or_else(|err| {
            tracing::error!(error = %err, "Failed to run database migrations");
            std::process::exit(1);
        });

    let bind_addr = config.bind_addr.clone();
    let state = AppState::new(pool, config);
    let router = app(state);

    let listener = TcpListener::bind(&bind_addr).await.unwrap_or_else(|err| {
        tracing::error!(addr = %bind_addr, error = %err, "Failed to bind TCP listener");
        std::process::exit(1);
    });

    tracing::info!(addr = %bind_addr, "verger_back listening");
    axum::serve(listener, router)
        .with_graceful_shutdown(shutdown_signal())
        .await
        .unwrap_or_else(|err| {
            tracing::error!(error = %err, "Server error");
            std::process::exit(1);
        });
}

async fn connect_with_retry(database_url: &str) -> sqlx::PgPool {
    let mut attempts = 0u32;
    loop {
        attempts += 1;
        match PgPoolOptions::new()
            .max_connections(16)
            .acquire_timeout(Duration::from_secs(5))
            .connect(database_url)
            .await
        {
            Ok(pool) => return pool,
            Err(err) if attempts < 15 => {
                tracing::warn!(
                    attempt = attempts,
                    error = %err,
                    "Waiting for PostgreSQL..."
                );
                tokio::time::sleep(Duration::from_secs(2)).await;
            }
            Err(err) => {
                tracing::error!(error = %err, "Could not connect to PostgreSQL");
                std::process::exit(1);
            }
        }
    }
}

async fn shutdown_signal() {
    let ctrl_c = async {
        let _ = tokio::signal::ctrl_c().await;
    };

    #[cfg(unix)]
    let terminate = async {
        if let Ok(mut sig) =
            tokio::signal::unix::signal(tokio::signal::unix::SignalKind::terminate())
        {
            sig.recv().await;
        }
    };

    #[cfg(not(unix))]
    let terminate = std::future::pending::<()>();

    tokio::select! {
        _ = ctrl_c => {}
        _ = terminate => {}
    }
    tracing::info!("Shutdown signal received, draining connections");
}
