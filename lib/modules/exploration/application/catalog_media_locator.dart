/// Resolves an already verified, content-addressed public object.
/// No remote fetch, no user input paths, no dependence on presentation widgets.
abstract interface class CatalogMediaLocator {
  Uri? locate(String sha256);
}
