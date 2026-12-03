//! A database-backed package template for Laravel for Rust.
//!
//! `EverythingServiceProvider` registers configuration, migrations, and the
//! commands discovered in this crate. Copy this package when starting a new
//! package, then replace the sample greeting and `example_records` table.
//!
//! See `docs/` and the repository README for the development environment.

mod config;
mod console;
mod provider;

pub use config::EverythingConfig;
pub use provider::EverythingServiceProvider;
