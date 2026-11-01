import ContentBundle
import Domain
import Foundation

public struct JSONManifestRepository: ManifestRepository {
  private let bundle: Bundle

  public init(bundle: Bundle = ContentBundle.resourceBundle) {
    self.bundle = bundle
  }

  public func manifest() async throws -> ContentManifest {
    guard
      let url = bundle.url(forResource: "manifest", withExtension: "json", subdirectory: "Content")
    else {
      throw ContentError.notFound(id: "manifest")
    }
    return try ContentBundleJSONLoader.decode(ManifestDTO.self, from: url).toDomain()
  }
}
