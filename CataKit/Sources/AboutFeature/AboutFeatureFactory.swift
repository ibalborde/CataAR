import Domain
import SwiftUI

@MainActor
public struct AboutFeatureFactory {
  private let appVersion: String
  private let manifestRepository: ManifestRepository
  private let grapeRepository: GrapeRepository
  private let regionRepository: RegionRepository

  public init(
    appVersion: String,
    manifestRepository: ManifestRepository,
    grapeRepository: GrapeRepository,
    regionRepository: RegionRepository
  ) {
    self.appVersion = appVersion
    self.manifestRepository = manifestRepository
    self.grapeRepository = grapeRepository
    self.regionRepository = regionRepository
  }

  public func makeRoot() -> some View {
    AboutView(
      viewModel: AboutViewModel(
        appVersion: appVersion,
        manifestRepository: manifestRepository,
        grapeRepository: grapeRepository,
        regionRepository: regionRepository
      )
    )
  }
}
