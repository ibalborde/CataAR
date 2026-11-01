import Domain

public struct FakeManifestRepository: ManifestRepository {
  private let result: Result<ContentManifest, ContentError>

  public init(
    result: Result<ContentManifest, ContentError> = .success(
      ContentManifest(schemaVersion: 1, contentVersion: "2026.10.1", defaultLocale: "es")
    )
  ) {
    self.result = result
  }

  public func manifest() async throws -> ContentManifest {
    try result.get()
  }
}
