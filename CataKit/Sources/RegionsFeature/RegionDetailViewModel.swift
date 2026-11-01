import DesignSystem
import Domain
import Observation

@MainActor
@Observable
public final class RegionDetailViewModel {
  public private(set) var state: ViewState<RegionDetailContent> = .loading

  private let regionId: String
  private let regionRepository: RegionRepository
  private let grapeRepository: GrapeRepository

  public init(
    regionId: String,
    regionRepository: RegionRepository,
    grapeRepository: GrapeRepository
  ) {
    self.regionId = regionId
    self.regionRepository = regionRepository
    self.grapeRepository = grapeRepository
  }

  public func load() async {
    state = .loading
    do {
      let region = try await regionRepository.region(id: regionId)
      async let allGrapesTask = grapeRepository.allGrapes()
      async let allRegionsTask = regionRepository.allRegions()
      let (allGrapes, allRegions) = try await (allGrapesTask, allRegionsTask)

      let neededGrapeIds = Set(region.keyGrapeIds)
      let grapeNames = Dictionary(
        uniqueKeysWithValues:
          allGrapes
          .filter { neededGrapeIds.contains($0.id) }
          .map { ($0.id, $0.names.es) }
      )

      let parentName = region.parentId.flatMap { parentId in
        allRegions.first { $0.id == parentId }?.names.es
      }

      state = .loaded(
        RegionDetailContent(region: region, grapeNames: grapeNames, parentName: parentName)
      )
    } catch {
      state = .failed(error)
    }
  }
}
