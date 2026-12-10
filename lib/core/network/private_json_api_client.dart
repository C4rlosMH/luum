/// Separate contract for private JSON requests; public GET and ZIP stay unchanged.
enum PrivateJsonMethod { get, post }

abstract interface class PrivateJsonApiClient {
  Future<Object?> requestPrivateJson(
    String path, {
    required PrivateJsonMethod method,
    required int expectedStatus,
    Map<String, Object?>? body,
    String? bearer,
  });
}
