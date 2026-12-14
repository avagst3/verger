use std::path::PathBuf;

/// Runtime configuration loaded from environment variables.
#[derive(Debug, Clone)]
pub struct Config {
    pub bind_addr: String,
    pub database_url: String,
    pub jwt_secret: String,
    pub images_dir: PathBuf,
    pub access_token_ttl_secs: i64,
    pub refresh_token_ttl_days: i64,
    pub google_client_ids: Vec<String>,
    pub max_image_bytes: usize,
}

impl Config {
    pub fn from_env() -> Result<Self, String> {
        let database_url = std::env::var("DATABASE_URL")
            .map_err(|_| "DATABASE_URL must be set".to_string())?;
        let jwt_secret = std::env::var("JWT_SECRET")
            .map_err(|_| "JWT_SECRET must be set".to_string())?;
        if jwt_secret.len() < 16 {
            return Err("JWT_SECRET must be at least 16 characters long".to_string());
        }

        let bind_addr =
            std::env::var("BIND_ADDR").unwrap_or_else(|_| "0.0.0.0:8000".to_string());
        let images_dir = std::env::var("IMAGES_DIR")
            .map(PathBuf::from)
            .unwrap_or_else(|_| PathBuf::from("./data/images"));

        let access_token_ttl_secs = parse_env_i64("ACCESS_TOKEN_TTL_SECS", 3600)?;
        let refresh_token_ttl_days = parse_env_i64("REFRESH_TOKEN_TTL_DAYS", 30)?;
        let max_image_bytes = parse_env_usize("MAX_IMAGE_BYTES", 20 * 1024 * 1024)?;

        let google_client_ids = std::env::var("GOOGLE_CLIENT_IDS")
            .unwrap_or_default()
            .split(',')
            .map(str::trim)
            .filter(|s| !s.is_empty())
            .map(ToString::to_string)
            .collect();

        Ok(Self {
            bind_addr,
            database_url,
            jwt_secret,
            images_dir,
            access_token_ttl_secs,
            refresh_token_ttl_days,
            google_client_ids,
            max_image_bytes,
        })
    }
}

fn parse_env_i64(key: &str, default: i64) -> Result<i64, String> {
    match std::env::var(key) {
        Ok(v) if !v.trim().is_empty() => v
            .trim()
            .parse::<i64>()
            .map_err(|e| format!("Invalid {key}: {e}")),
        _ => Ok(default),
    }
}

fn parse_env_usize(key: &str, default: usize) -> Result<usize, String> {
    match std::env::var(key) {
        Ok(v) if !v.trim().is_empty() => v
            .trim()
            .parse::<usize>()
            .map_err(|e| format!("Invalid {key}: {e}")),
        _ => Ok(default),
    }
}
