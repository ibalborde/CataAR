import Domain
import SwiftUI

@MainActor
public struct SearchFeatureFactory {
  private let grapeRepository: GrapeRepository
  private let regionRepository: RegionRepository
  private let descriptorRepository: DescriptorRepository

  public init(
    grapeRepository: GrapeRepository,
    regionRepository: RegionRepository,
    descriptorRepository: DescriptorRepository
  ) {
    self.grapeRepository = grapeRepository
    self.regionRepository = regionRepository
    self.descriptorRepository = descriptorRepository
  }

  public func makeRoot(
    onSelectGrape: @escaping (String) -> Void,
    onSelectRegion: @escaping (String) -> Void
  ) -> some View {
    SearchView(
      viewModel: SearchViewModel(
        grapeRepository: grapeRepository,
        regionRepository: regionRepository,
        descriptorRepository: descriptorRepository
      ),
      onSelectGrape: onSelectGrape,
      onSelectRegion: onSelectRegion
    )
  }
}
