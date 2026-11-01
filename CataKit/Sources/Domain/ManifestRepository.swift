/// Reads the content manifest (schema and content versions). Implementations live in the Data layer.
public protocol ManifestRepository: Sendable {
  func manifest() async throws -> ContentManifest
}
