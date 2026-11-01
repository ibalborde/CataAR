import Domain
import SwiftUI

@MainActor
public struct SearchFeatureFactory {
  private let grapeRepository: GrapeRepository
  private let regionRepository: RegionRepository

  public init(grapeRepository: GrapeRepository, regionRepository: RegionRepository) {
    self.grapeRepository = grapeRepository
    self.regionRepository = regionRepository
  }

  public func makeRoot(
    onSelectGrape: @escaping (String) -> Void,
    onSelectRegion: @escaping (String) -> Void
  ) -> some View {
    SearchView(
      viewModel: SearchViewModel(
        grapeRepository: grapeRepository,
        regionRepository: regionRepository
      ),
      onSelectGrape: onSelectGrape,
      onSelectRegion: onSelectRegion
    )
  }
}
