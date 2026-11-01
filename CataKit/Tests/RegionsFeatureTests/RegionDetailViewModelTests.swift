import Domain
import TestSupport
import Testing

@testable import RegionsFeature

@Suite("RegionDetailViewModel")
@MainActor
struct RegionDetailViewModelTests {
  @Test("starts in loading state")
  func startsLoading() {
    let viewModel = makeViewModel(regionId: "ar-mendoza", regions: [], grapes: [])
    guard case .loading = viewModel.state else {
      Issue.record("expected .loading, got \(viewModel.state)")
      return
    }
  }

  @Test("load() populates loaded state with the matching region")
  func loadPopulatesLoadedState() async {
    let region = RegionFixture.make(id: "ar-mendoza", parentId: nil)
    let viewModel = makeViewModel(regionId: "ar-mendoza", regions: [region], grapes: [])

    await viewModel.load()

    guard case .loaded(let content) = viewModel.state else {
      Issue.record("expected .loaded, got \(viewModel.state)")
      return
    }
    #expect(content.region.id == "ar-mendoza")
  }

  @Test("load() resolves keyGrapeIds into display names")
  func loadResolvesKeyGrapeNames() async {
    let region = RegionFixture.make(id: "ar-mendoza", keyGrapeIds: ["malbec"])
    let malbec = GrapeFixture.make(id: "malbec", names: LocalizedText(values: ["es": "Malbec"]))
    let viewModel = makeViewModel(regionId: "ar-mendoza", regions: [region], grapes: [malbec])

    await viewModel.load()

    guard case .loaded(let content) = viewModel.state else {
      Issue.record("expected .loaded, got \(viewModel.state)")
      return
    }
    #expect(content.grapeNames["malbec"] == "Malbec")
  }

  @Test("load() resolves parentId into the parent region's display name")
  func loadResolvesParentName() async {
    let parent = RegionFixture.make(
      id: "ar-mendoza",
      parentId: nil,
      names: LocalizedText(values: ["es": "Mendoza"])
    )
    let child = RegionFixture.make(id: "ar-mendoza-lujan-de-cuyo", parentId: "ar-mendoza")
    let viewModel = makeViewModel(
      regionId: "ar-mendoza-lujan-de-cuyo",
      regions: [parent, child],
      grapes: []
    )

    await viewModel.load()

    guard case .loaded(let content) = viewModel.state else {
      Issue.record("expected .loaded, got \(viewModel.state)")
      return
    }
    #expect(content.parentName == "Mendoza")
  }

  @Test("load() leaves parentName nil at the country level")
  func loadLeavesParentNameNilAtCountryLevel() async {
    let region = RegionFixture.make(id: "ar", parentId: nil)
    let viewModel = makeViewModel(regionId: "ar", regions: [region], grapes: [])

    await viewModel.load()

    guard case .loaded(let content) = viewModel.state else {
      Issue.record("expected .loaded, got \(viewModel.state)")
      return
    }
    #expect(content.parentName == nil)
  }

  @Test("load() maps notFound to the failed state")
  func loadMapsNotFoundToFailedState() async {
    let viewModel = makeViewModel(
      regionId: "unknown-region",
      regions: [RegionFixture.make(id: "ar-mendoza")],
      grapes: []
    )

    await viewModel.load()

    guard case .failed = viewModel.state else {
      Issue.record("expected .failed, got \(viewModel.state)")
      return
    }
  }

  private func makeViewModel(
    regionId: String,
    regions: [Region],
    grapes: [Grape]
  ) -> RegionDetailViewModel {
    RegionDetailViewModel(
      regionId: regionId,
      regionRepository: FakeRegionRepository(result: .success(regions)),
      grapeRepository: FakeGrapeRepository(result: .success(grapes))
    )
  }
}
