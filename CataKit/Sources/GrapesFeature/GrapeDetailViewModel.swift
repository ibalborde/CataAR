import DesignSystem
import Domain
import Observation

@MainActor
@Observable
public final class GrapeDetailViewModel {
  public private(set) var state: ViewState<GrapeDetailContent> = .loading

  private let grapeId: String
  private let grapeRepository: GrapeRepository
  private let descriptorRepository: DescriptorRepository
  private let regionRepository: RegionRepository

  public init(
    grapeId: String,
    grapeRepository: GrapeRepository,
    descriptorRepository: DescriptorRepository,
    regionRepository: RegionRepository
  ) {
    self.grapeId = grapeId
    self.grapeRepository = grapeRepository
    self.descriptorRepository = descriptorRepository
    self.regionRepository = regionRepository
  }

  public func load() async {
    state = .loading
    do {
      let grape = try await grapeRepository.grape(id: grapeId)
      async let descriptorsTask = descriptorRepository.allDescriptors()
      async let allGrapesTask = grapeRepository.allGrapes()
      async let allRegionsTask = regionRepository.allRegions()
      let (allDescriptors, allGrapes, allRegions) = try await (
        descriptorsTask, allGrapesTask, allRegionsTask
      )

      let neededDescriptorIds = Set(grape.aromas.map(\.descriptorId))
      let descriptors = Dictionary(
        uniqueKeysWithValues:
          allDescriptors
          .filter { neededDescriptorIds.contains($0.id) }
          .map { ($0.id, $0) }
      )

      let neededGrapeIds = Set(grape.confusedWith.map(\.grapeId))
      let grapeNames = Dictionary(
        uniqueKeysWithValues:
          allGrapes
          .filter { neededGrapeIds.contains($0.id) }
          .map { ($0.id, $0.names.es) }
      )

      let neededRegionIds = Set(grape.regionalExpressions.map(\.regionId))
      let regionNames = Dictionary(
        uniqueKeysWithValues:
          allRegions
          .filter { neededRegionIds.contains($0.id) }
          .map { ($0.id, $0.names.es) }
      )

      state = .loaded(
        GrapeDetailContent(
          grape: grape,
          descriptors: descriptors,
          grapeNames: grapeNames,
          regionNames: regionNames
        )
      )
    } catch {
      state = .failed(error)
    }
  }
}
