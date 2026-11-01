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

  @Test("load() exposes regions in hierarchical order with depth")
  func loadPopulatesHierarchicalState() async {
    let regions = [
      RegionFixture.make(
        id: "ar-salta", parentId: "ar", names: LocalizedText(values: ["es": "Salta"])),
      RegionFixture.make(
        id: "ar-mendoza-lujan-de-cuyo",
        parentId: "ar-mendoza",
        names: LocalizedText(values: ["es": "Luján de Cuyo"])
      ),
      RegionFixture.make(id: "ar", names: LocalizedText(values: ["es": "Argentina"])),
      RegionFixture.make(
        id: "ar-mendoza", parentId: "ar", names: LocalizedText(values: ["es": "Mendoza"])),
    ]
    let viewModel = RegionsListViewModel(
      repository: FakeRegionRepository(result: .success(regions))
    )
    await viewModel.load()
    guard case .loaded(let nodes) = viewModel.state else {
      Issue.record("expected .loaded, got \(viewModel.state)")
      return
    }
    #expect(nodes.map(\.id) == ["ar", "ar-mendoza", "ar-mendoza-lujan-de-cuyo", "ar-salta"])
    #expect(nodes.map(\.depth) == [0, 1, 2, 1])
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
