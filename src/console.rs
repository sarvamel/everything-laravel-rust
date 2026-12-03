use laravel::config::Section;
use laravel::console::{Console, command};

use crate::EverythingConfig;

/// Print the greeting configured through `EVERYTHING_GREETING`.
#[command("everything:greet")]
pub async fn greet(console: &mut Console, config: Section<EverythingConfig>) {
    console.line(config.greeting.as_str());
}
