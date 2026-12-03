# Installation

## In an application

Add the crate and register the provider:

```toml
[dependencies]
everything-laravel = "0.1"
```

```rust
use laravel::Application;

Application::configure()
    .with_providers(|providers| {
        providers.add(everything_laravel::EverythingServiceProvider);
    })
```

Then run the application's migrations:

```sh
laravel migrate
```

The package does not select a database driver. The application enables the driver it uses on its
own `laravel-rust` dependency, such as `database-postgres` or `database-sqlite`.

## While developing the package

Use a path dependency from the playground or another application:

```toml
[dependencies]
everything-laravel = { path = "../everything-laravel-rust" }
```

To test a local checkout against an existing application that already depends on the registry
version, use a temporary patch:

```toml
[patch.crates-io]
everything-laravel = { path = "../everything-laravel-rust" }
```

Do not commit the patch unless the application is intentionally tracking the local checkout.

## Requirements

- Rust 1.99 or newer.
- A database for the playground; the package tests default to SQLite in memory.
