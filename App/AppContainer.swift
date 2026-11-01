import AboutFeature
import ContentBundle
import Data
import Domain
import Foundation
import GrapesFeature
import RegionsFeature
import SearchFeature

@MainActor
struct AppContainer {
  let grapeRepository: GrapeRepository
  let regionRepository: RegionRepository
  let descriptorRepository: DescriptorRepository
  let manifestRepository: ManifestRepository
  let appVersion: String

  init(
    grapeRepository: GrapeRepository = JSONGrapeRepository(),
    regionRepository: RegionRepository = JSONRegionRepository(),
    descriptorRepository: DescriptorRepository = JSONDescriptorRepository(),
    manifestRepository: ManifestRepository = JSONManifestRepository(),
    appVersion: String = AppContainer.bundleVersion()
  ) {
    self.grapeRepository = grapeRepository
    self.regionRepository = regionRepository
    self.descriptorRepository = descriptorRepository
    self.manifestRepository = manifestRepository
    self.appVersion = appVersion
  }

  /// "1.0 (7)" from the app's Info.plist (marketing version and build number).
  nonisolated static func bundleVersion(bundle: Bundle = .main) -> String {
    let short = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
    let build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?"
    return "\(short) (\(build))"
  }

  func makeGrapesFeatureFactory(onSelectRegion: @escaping (String) -> Void) -> GrapesFeatureFactory
  {
    GrapesFeatureFactory(
      grapeRepository: grapeRepository,
      descriptorRepository: descriptorRepository,
      regionRepository: regionRepository,
      onSelectRegion: onSelectRegion
    )
  }

  func makeRegionsFeatureFactory(onSelectGrape: @escaping (String) -> Void)
    -> RegionsFeatureFactory
  {
    RegionsFeatureFactory(
      regionRepository: regionRepository,
      grapeRepository: grapeRepository,
      onSelectGrape: onSelectGrape
    )
  }

  func makeSearchFeatureFactory() -> SearchFeatureFactory {
    SearchFeatureFactory(
      grapeRepository: grapeRepository,
      regionRepository: regionRepository,
      descriptorRepository: descriptorRepository
    )
  }

  func makeAboutFeatureFactory() -> AboutFeatureFactory {
    AboutFeatureFactory(
      appVersion: appVersion,
      manifestRepository: manifestRepository,
      grapeRepository: grapeRepository,
      regionRepository: regionRepository
    )
  }
}
