//! The static-only server for a wiki without its own API routes.
fn main() {
    wiki_serve::run(wiki_serve::site!(), wiki_serve::NoApi)
}
