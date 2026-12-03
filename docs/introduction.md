# Introduction

This repository is a working Laravel for Rust package and the environment used to develop it.

The project uses three names: the GitHub repository is `everything-laravel-rust`, the crate is
`everything-laravel`, and the package refers to itself as `everything` in commands, environment
variables, and type names.

A package is a library crate that depends on `laravel-rust` and integrates through a service
provider. The provider can register configuration, services, routes, middleware, views, assets,
migrations, commands, scheduled tasks, and error handling. Applications install the crate and add
the provider in `src/app.rs`.

The template keeps the database-backed pieces that almost every package needs:

- a provider that registers migrations and discovers commands;
- a typed configuration section read from environment variables;
- a test application with an isolated database per test;
- a playground application for real HTTP and browser checks;
- CI that runs the same tests on SQLite and PostgreSQL.

The sample `example_records` table and `everything:greet` command exist only to prove that the
environment works end to end. Replace them with your package's domain.
