use laravel::Application;
use laravel::foundation::ApplicationBuilder;

use everything_laravel::EverythingServiceProvider;

pub fn configure() -> ApplicationBuilder {
    Application::configure()
        .with_providers(|providers| {
            providers.add(EverythingServiceProvider);
        })
        .with_routing(|routing, _| {
            routing.web(|route| {
                route.get("/", home);
            });
        })
}

async fn home() -> &'static str {
    "everything playground"
}
