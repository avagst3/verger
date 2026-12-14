# syntax=docker/dockerfile:1

FROM rust:1-bookworm AS builder
WORKDIR /app

# Cache dependency compilation separately from application source
COPY Cargo.toml Cargo.lock* ./
RUN mkdir -p src && \
    echo "pub fn _placeholder() {}" > src/lib.rs && \
    echo "fn main() {}" > src/main.rs && \
    cargo build --release && \
    rm -rf src

# Build the real binary
COPY migrations ./migrations
COPY src ./src
RUN find src -type f -exec touch {} + && cargo build --release

FROM debian:bookworm-slim AS runtime

RUN useradd --system --create-home --home-dir /home/verger --shell /usr/sbin/nologin verger && \
    mkdir -p /data/images /etc/ssl/certs && \
    chown -R verger:verger /data

COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=builder /app/target/release/verger_back /usr/local/bin/verger_back

USER verger
ENV BIND_ADDR=0.0.0.0:8000 \
    IMAGES_DIR=/data/images

EXPOSE 8000

HEALTHCHECK --interval=15s --timeout=5s --start-period=10s --retries=3 \
    CMD ["bash", "-c", "exec 3<>/dev/tcp/127.0.0.1/8000 && printf 'GET /health HTTP/1.0\\r\\nHost: localhost\\r\\n\\r\\n' >&3 && grep -q '\"ok\"' <&3"]

CMD ["verger_back"]
