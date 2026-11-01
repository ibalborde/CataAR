import DesignSystem
import Domain
import Observation

@MainActor
@Observable
public final class SearchViewModel {
  public private(set) var state: ViewState<SearchIndex> = .loading
  public var query = ""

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

  public var results: [SearchResult] {
    guard case .loaded(let index) = state else { return [] }
    return index.search(query)
  }

  public var isQueryBlank: Bool {
    query.allSatisfy(\.isWhitespace)
  }

  public func load() async {
    state = .loading
    do {
      async let grapes = grapeRepository.allGrapes()
      async let regions = regionRepository.allRegions()
      async let descriptors = descriptorRepository.allDescriptors()
      let index = try await SearchIndex(
        grapes: grapes, regions: regions, descriptors: descriptors)
      state = index.isEmpty ? .empty : .loaded(index)
    } catch {
      state = .failed(error)
    }
  }
}
