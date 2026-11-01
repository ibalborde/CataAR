import Domain
import SwiftUI

@MainActor
public struct RegionsFeatureFactory {
  private let regionRepository: RegionRepository
  private let grapeRepository: GrapeRepository
  private let onSelectGrape: (String) -> Void

  public init(
    regionRepository: RegionRepository,
    grapeRepository: GrapeRepository,
    onSelectGrape: @escaping (String) -> Void
  ) {
    self.regionRepository = regionRepository
    self.grapeRepository = grapeRepository
    self.onSelectGrape = onSelectGrape
  }

  public func makeRoot(onSelectRegion: @escaping (String) -> Void) -> some View {
    RegionsListView(
      viewModel: RegionsListViewModel(repository: regionRepository),
      onSelectRegion: onSelectRegion
    )
  }

  public func makeDetail(regionId: String, onSelectRegion: @escaping (String) -> Void) -> some View
  {
    RegionDetailView(
      viewModel: RegionDetailViewModel(
        regionId: regionId,
        regionRepository: regionRepository,
        grapeRepository: grapeRepository
      ),
      onSelectGrape: onSelectGrape,
      onSelectRegion: onSelectRegion
    )
  }
}
