import Domain
import TestSupport
import Testing

@testable import RegionsFeature

@Suite("RegionsListViewModel")
@MainActor
struct RegionsListViewModelTests {
  @Test("starts in loading state")
  func startsLoading() {
    let viewModel = RegionsListViewModel(repository: FakeRegionRepository(result: .success([])))
    guard case .loading = viewModel.state else {
      Issue.record("expected .loading, got \(viewModel.state)")
      return
    }
  }

  @Test("load() populates loaded state with non-empty results")
  func loadPopulatesLoadedState() async {
    let regions = [RegionFixture.make(id: "ar-mendoza"), RegionFixture.make(id: "ar-salta")]
    let viewModel = RegionsListViewModel(
      repository: FakeRegionRepository(result: .success(regions))
    )
    await viewModel.load()
    guard case .loaded(let loadedRegions) = viewModel.state else {
      Issue.record("expected .loaded, got \(viewModel.state)")
      return
    }
    #expect(loadedRegions.map(\.id) == ["ar-mendoza", "ar-salta"])
  }

  @Test("load() maps an empty result to the empty state")
  func loadMapsEmptyResult() async {
    let viewModel = RegionsListViewModel(repository: FakeRegionRepository(result: .success([])))
    await viewModel.load()
    guard case .empty = viewModel.state else {
      Issue.record("expected .empty, got \(viewModel.state)")
      return
    }
  }

  @Test("load() maps a repository error to the failed state")
  func loadMapsRepositoryError() async {
    let viewModel = RegionsListViewModel(
      repository: FakeRegionRepository(result: .failure(.notFound(id: "regions")))
    )
    await viewModel.load()
    guard case .failed = viewModel.state else {
      Issue.record("expected .failed, got \(viewModel.state)")
      return
    }
  }
}
