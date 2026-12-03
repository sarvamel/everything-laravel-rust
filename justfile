set shell := ["bash", "-cu"]

# Run the package test suite against SQLite in memory.
test:
    cargo test -p everything-laravel --all-targets
    cargo test -p everything-laravel --doc

# Run the same suite against PostgreSQL.
test-pg:
    docker compose up -d --wait postgres
    TEST_DATABASE_URL=postgres://postgres:password@127.0.0.1:5433/package_test cargo test -p everything-laravel --all-targets --features postgres

lint:
    cargo fmt --all -- --check
    cargo clippy --workspace --all-targets -- -D warnings

fmt:
    cargo fmt --all

docs:
    RUSTDOCFLAGS="-D warnings" cargo doc --no-deps -p everything-laravel --features sqlite

package:
    cargo package -p everything-laravel --list

# Verify the crate as crates.io builds it, without uploading.
publish-dry-run:
    cargo publish -p everything-laravel --dry-run --features sqlite

# Publish the crate to crates.io.
publish:
    cargo publish -p everything-laravel --features sqlite

# Create playground/.env and a fresh APP_KEY.
setup:
    cd playground && laravel key:generate

migrate:
    cargo run -p playground -- migrate

serve:
    cargo run -p playground

# Requires cargo-watch.
dev:
    cargo watch -w src -w playground/src -x 'run -p playground'

db-up:
    docker compose up -d --wait

db-down:
    docker compose down
