import Domain
import Testing

@testable import Data

@Suite("JSONManifestRepository")
struct JSONManifestRepositoryTests {
  @Test("manifest() decodes manifest.json into the domain type")
  func decodesManifest() async throws {
    let bundle = try FixtureBundle.make(resources: [
      "manifest.json":
        #"{ "schemaVersion": 1, "contentVersion": "2026.10.1", "defaultLocale": "es" }"#
    ])
    let manifest = try await JSONManifestRepository(bundle: bundle).manifest()
    #expect(
      manifest
        == ContentManifest(schemaVersion: 1, contentVersion: "2026.10.1", defaultLocale: "es")
    )
  }

  @Test("manifest() throws notFound when manifest.json is missing")
  func throwsWhenMissing() async throws {
    let bundle = try FixtureBundle.make(resources: [:])
    await #expect(throws: ContentError.notFound(id: "manifest")) {
      _ = try await JSONManifestRepository(bundle: bundle).manifest()
    }
  }

  @Test("the real content bundle ships a readable manifest")
  func realBundle() async throws {
    let manifest = try await JSONManifestRepository().manifest()
    #expect(!manifest.contentVersion.isEmpty)
  }
}
