import DesignSystem
import Domain
import Observation

@MainActor
@Observable
public final class RegionsListViewModel {
  public private(set) var state: ViewState<[Region]> = .loading

  private let repository: RegionRepository

  public init(repository: RegionRepository) {
    self.repository = repository
  }

  public func load() async {
    state = .loading
    do {
      let regions = try await repository.allRegions()
      state = regions.isEmpty ? .empty : .loaded(regions)
    } catch {
      state = .failed(error)
    }
  }
}
