# everything-laravel-rust

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-lockup-dark.svg">
    <img src="assets/logo-lockup.svg" alt="everything" width="420">
  </picture>
</p>

A working starting point for building [Laravel for Rust](https://crates.io/crates/laravel-rust)
packages. It is also the development environment: a package crate, a test harness that runs on
SQLite and PostgreSQL, a playground application, Docker services, `just` recipes, and CI.

The sample feature is deliberately small: a greeting command, one migration, and two tests. Delete
it when you start your package.

## Naming

The three names have separate jobs:

| Identity | Name | Used for |
| --- | --- | --- |
| GitHub repository | `everything-laravel-rust` | clone URLs, repository metadata, checkout directory |
| Crate | `everything-laravel` | Cargo dependency, `cargo -p`, imports (`everything_laravel`) |
| Self-reference | `everything` | commands (`everything:greet`), environment variables (`EVERYTHING_*`), types (`EverythingServiceProvider`, `EverythingConfig`) |

## Layout

```text
.
├── Cargo.toml                  # the package crate, plus the playground workspace member
├── build.rs                    # rebuilds when migrations change
├── src/
│   ├── lib.rs
│   ├── config.rs               # example config section (EVERYTHING_GREETING)
│   ├── console.rs              # example discovered command (everything:greet)
│   └── provider.rs             # config, migrations, commands
├── database/migrations/        # the package's migrations
├── tests/
│   ├── common/mod.rs           # test application, SQLite/PostgreSQL switch
│   ├── database/migrations/    # host tables needed by tests (users)
│   └── template.rs
├── playground/                 # real Laravel application wired to the package
├── docs/
├── docker-compose.yml          # PostgreSQL 18 on :5433, Redis on :6380
└── justfile
```

## Requirements

- Rust 1.99 or newer (the crate's MSRV; CI tests it).
- Docker, only if you want the PostgreSQL playground or `just test-pg`.

## Quick start

```sh
# SQLite tests, no Docker required
cargo test -p everything-laravel

# Playground
just db-up
just setup          # creates playground/.env from .env.example and generates APP_KEY
just migrate
just serve
```

`just` is optional; the equivalent commands are in the `justfile`.

## Tests

Package tests never depend on a running database by default:

- Local: SQLite in memory, selected in `tests/common/mod.rs`.
- CI: the `postgres` job sets `TEST_DATABASE_URL` and runs with `--features postgres`.

```sh
just test           # SQLite
just test-pg        # PostgreSQL (starts Docker)
just lint           # fmt + clippy
```

`refresh_database` gives each test an isolated database copy. The PostgreSQL user therefore needs
permission to create databases; the Docker Compose user is a superuser.

## Playground

`playground/` is a minimal Laravel application that registers `EverythingServiceProvider`. Use it
to check migrations, routes, middleware, policies, and eventually Inertia pages in a real app.

```sh
just db-up
just setup
just migrate
just serve
```

The playground uses PostgreSQL on port `5433` and Redis on `6380` so it does not collide with a
local Laravel application using the default ports. Change `playground/.env` if your services live
elsewhere.

## Starting a new package

The repository is the template. Copy it, then rename the package:

```sh
cp -r everything-laravel-rust my-package-rust
cd my-package-rust
scripts/init-package.sh my-package
```

The script rewrites the crate name, library name, repository name, provider, config type, command
name, environment prefix, and every reference in the workspace and CI. It refuses to run on an
already initialized copy. The repository keeps the `-rust` suffix while the crate and its
self-references use the package name.

The self-reference defaults to the crate name with a trailing `-laravel` removed. Pass a second
argument to choose it explicitly:

```sh
scripts/init-package.sh acme-laravel acme
```

After that:

1. Review `Cargo.toml` (`description`, `repository`, `keywords`, `include`).
2. Replace the sample config, command, and migration with your package's.
3. Add host tables under `tests/database/migrations/`.
4. Register anything else the package needs in `src/provider.rs`.
5. Set `version`, `repository`, `description`, and `include` for the new package before publishing.
6. Run `just test`, `just test-pg`, and `just lint`.

## Publishing

```sh
just package        # cargo package --list
cargo publish -p everything-laravel --dry-run --features sqlite
cargo publish -p everything-laravel --features sqlite
```

The crate has no default database driver, so publish verification must enable one. Use
`--features sqlite` (or `postgres`/`mysql`) when running `cargo publish`; docs.rs enables `sqlite`
through the package metadata.

Keep `Cargo.lock` committed. When publishing, verify that migrations and documentation are in the
archive and that `target/`, `.env`, and `playground/` are not.

The dependency uses `laravel-rust = "0.1.5"` (a caret requirement), not `=0.1.5`, so applications
on later compatible `0.1.x` releases can install the package. Bump the floor deliberately after
testing against it.

## Design notes

- The package depends on `laravel-rust` with `default-features = false` so installing it never
  forces Inertia, MiniJinja, or a database driver on an application.
- The `sqlite`, `postgres`, and `mysql` features exist only so the crate can build on its own for
  `cargo publish` and docs.rs. Applications use their own driver feature. Publish verification
  therefore needs one of them enabled explicitly.
- Migrations are registered by the provider, and `build.rs` watches the migration directories so
  new files trigger a rebuild.
- Do not add a `rust-toolchain.toml` that pins an old toolchain unless you want every contributor
  to use it. `rust-version = "1.99"` plus the CI MSRV job is enough.
