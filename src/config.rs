use laravel::config::Section;

/// Configuration for the package, read from `EVERYTHING_*` environment variables.
#[derive(Clone, Debug, Section)]
pub struct EverythingConfig {
    #[env("EVERYTHING_GREETING", default = "Hello from everything")]
    pub greeting: String,
}
