mod common;

use laravel::db;
use laravel::testing::prelude::*;

#[laravel::test(app = common::create)]
async fn package_migrations_create_their_tables(_app: Application) -> laravel::Result<()> {
    let name = "first";

    db::query!("INSERT INTO example_records (name) VALUES ({name})")
        .insert()
        .await?;

    let count = db::query!("SELECT COUNT(*) FROM example_records")
        .scalar::<i64>()
        .await?
        .unwrap_or(0);

    assert_eq!(count, 1);

    Ok(())
}

#[laravel::test(app = common::create)]
async fn the_provider_registers_its_command(app: Application) {
    app.command("everything:greet")
        .await
        .assert_successful()
        .assert_output_contains("Hello from everything");
}
