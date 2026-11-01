import ContentBundle
import Data
import Domain
import GrapesFeature
import RegionsFeature
import SearchFeature

@MainActor
struct AppContainer {
  let grapeRepository: GrapeRepository
  let regionRepository: RegionRepository
  let descriptorRepository: DescriptorRepository

  init(
    grapeRepository: GrapeRepository = JSONGrapeRepository(),
    regionRepository: RegionRepository = JSONRegionRepository(),
    descriptorRepository: DescriptorRepository = JSONDescriptorRepository()
  ) {
    self.grapeRepository = grapeRepository
    self.regionRepository = regionRepository
    self.descriptorRepository = descriptorRepository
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
    SearchFeatureFactory(grapeRepository: grapeRepository, regionRepository: regionRepository)
  }
}
