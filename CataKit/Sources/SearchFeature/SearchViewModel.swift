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

  public init(grapeRepository: GrapeRepository, regionRepository: RegionRepository) {
    self.grapeRepository = grapeRepository
    self.regionRepository = regionRepository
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
      let index = try await SearchIndex(grapes: grapes, regions: regions)
      state = index.isEmpty ? .empty : .loaded(index)
    } catch {
      state = .failed(error)
    }
  }
}
