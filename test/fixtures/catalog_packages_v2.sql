CREATE TABLE catalog_packages_fixture (
  package_id TEXT NOT NULL PRIMARY KEY CHECK (length(package_id) = 36 AND package_id GLOB '[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f]-[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]'),
  scope_key TEXT NOT NULL REFERENCES catalog_scopes (scope_key),
  version TEXT NOT NULL CHECK (length(version) BETWEEN 1 AND 19 AND version NOT GLOB '*[^0-9]*' AND substr(version, 1, 1) BETWEEN '1' AND '9' AND (length(version) < 19 OR version <= '9223372036854775807')),
  schema_version INTEGER NOT NULL CHECK (schema_version = 1),
  zip_sha256 TEXT NOT NULL CHECK (length(zip_sha256) = 64 AND zip_sha256 NOT GLOB '*[^0-9a-f]*'),
  zip_bytes INTEGER NOT NULL CHECK (typeof(zip_bytes) = 'integer' AND zip_bytes BETWEEN 1 AND 268435456),
  published_at TEXT NOT NULL CHECK (length(published_at) > 0),
  installed_at TEXT NOT NULL CHECK (length(installed_at) > 0),
  UNIQUE (scope_key, version),
  UNIQUE (scope_key, package_id)
);
