# Usage

## Configuration

Configuration sections are registered by the provider and read from the environment:

```rust
#[derive(Clone, Debug, Section)]
pub struct EverythingConfig {
    #[env("EVERYTHING_GREETING", default = "Hello from everything")]
    pub greeting: String,
}
```

Applications can override individual fields in `src/app.rs`:

```rust
.with_config(|config, _| {
    config.section_mut::<EverythingConfig>().greeting = "Hello".into();
})
```

Prefer a package-specific environment prefix (`EVERYTHING_`, then your package's prefix) over
generic names such as `GREETING`.

## Commands

Commands declared with `#[command]` are registered by `app.discover(env!("CARGO_CRATE_NAME"))` in
the provider:

```rust
#[command("everything:greet")]
pub async fn greet(console: &mut Console, config: Section<EverythingConfig>) {
    console.line(config.greeting.as_str());
}
```

Test them through the application:

```rust
app.command("everything:greet")
    .await
    .assert_successful()
    .assert_output_contains("Hello");
```

## Migrations

Place migrations in `database/migrations/`. The provider registers the directory and `build.rs`
watches it, so adding a file triggers a rebuild.

Each migration is a function that receives the current transaction:

```rust
pub async fn migrate(tx: &mut AnyTransaction<'_>) -> laravel::Result<()> {
    tx.schema()
        .create("example_records", |table| {
            table.id();
            table.string("name");
            table.timestamps();
        })
        .await
}
```

Test-only host tables, such as `users`, live in `tests/database/migrations/` and are registered in
`tests/common/mod.rs`. They are not part of the published package.

## Testing

`tests/common/mod.rs` builds a fresh application per test and calls `refresh_database`. Local runs
use SQLite in memory; setting `TEST_DATABASE_URL` switches to another database for the same test
suite:

```sh
TEST_DATABASE_URL=postgres://postgres:password@127.0.0.1:5433/package_test \
    cargo test -p everything-laravel --all-targets --features postgres
```

The user must be allowed to create databases because each test borrows its own copy.
