import Domain
import TestSupport
import Testing

@testable import SearchFeature

@Suite("SearchViewModel")
@MainActor
struct SearchViewModelTests {
  private let grapes = [
    GrapeFixture.make(
      id: "malbec", names: LocalizedText(values: ["es": "Malbec"]), aliases: ["Côt"]),
    GrapeFixture.make(id: "merlot", names: LocalizedText(values: ["es": "Merlot"])),
  ]
  private let regions = [
    RegionFixture.make(
      id: "ar-mendoza",
      level: .province,
      names: LocalizedText(values: ["es": "Mendoza"])
    )
  ]

  private func makeViewModel(
    grapes: Result<[Grape], ContentError>,
    regions: Result<[Region], ContentError>,
    descriptors: Result<[Descriptor], ContentError> = .success([])
  ) -> SearchViewModel {
    SearchViewModel(
      grapeRepository: FakeGrapeRepository(result: grapes),
      regionRepository: FakeRegionRepository(result: regions),
      descriptorRepository: FakeDescriptorRepository(result: descriptors)
    )
  }

  @Test("starts in loading state with no results")
  func startsLoading() {
    let viewModel = makeViewModel(grapes: .success(grapes), regions: .success(regions))
    guard case .loading = viewModel.state else {
      Issue.record("expected .loading, got \(viewModel.state)")
      return
    }
    viewModel.query = "malbec"
    #expect(viewModel.results.isEmpty)
  }

  @Test("load() builds the index and moves to loaded")
  func loadPopulatesLoadedState() async {
    let viewModel = makeViewModel(grapes: .success(grapes), regions: .success(regions))
    await viewModel.load()
    guard case .loaded = viewModel.state else {
      Issue.record("expected .loaded, got \(viewModel.state)")
      return
    }
  }

  @Test("load() with only regions still counts as loaded")
  func loadWithOnlyRegions() async {
    let viewModel = makeViewModel(grapes: .success([]), regions: .success(regions))
    await viewModel.load()
    guard case .loaded = viewModel.state else {
      Issue.record("expected .loaded, got \(viewModel.state)")
      return
    }
  }

  @Test("load() maps no grapes and no regions to the empty state")
  func loadMapsEmptyResult() async {
    let viewModel = makeViewModel(grapes: .success([]), regions: .success([]))
    await viewModel.load()
    guard case .empty = viewModel.state else {
      Issue.record("expected .empty, got \(viewModel.state)")
      return
    }
  }

  @Test(
    "load() fails if either repository fails",
    arguments: [
      (
        Result<Void, ContentError>.failure(.notFound(id: "grapes")),
        Result<Void, ContentError>.success(())
      ),
      (.success(()), .failure(.notFound(id: "regions"))),
    ]
  )
  func loadMapsRepositoryError(
    grapeOutcome: Result<Void, ContentError>, regionOutcome: Result<Void, ContentError>
  ) async {
    let viewModel = makeViewModel(
      grapes: grapeOutcome.map { grapes },
      regions: regionOutcome.map { regions }
    )
    await viewModel.load()
    guard case .failed = viewModel.state else {
      Issue.record("expected .failed, got \(viewModel.state)")
      return
    }
  }

  @Test("load() fails if the descriptor repository fails")
  func loadFailsOnDescriptorError() async {
    let viewModel = makeViewModel(
      grapes: .success(grapes),
      regions: .success(regions),
      descriptors: .failure(.notFound(id: "descriptors"))
    )
    await viewModel.load()
    guard case .failed = viewModel.state else {
      Issue.record("expected .failed, got \(viewModel.state)")
      return
    }
  }

  @Test("queries match grapes by aroma descriptor once loaded")
  func aromaQuery() async {
    let syrah = GrapeFixture.make(
      id: "syrah",
      names: LocalizedText(values: ["es": "Syrah"]),
      aromas: [Grape.AromaReference(descriptorId: "black-pepper", kind: .primary)]
    )
    let viewModel = makeViewModel(
      grapes: .success([syrah]),
      regions: .success([]),
      descriptors: .success([
        DescriptorFixture.make(
          id: "black-pepper", names: LocalizedText(values: ["es": "Pimienta negra"]),
          family: .spiced)
      ])
    )
    await viewModel.load()
    viewModel.query = "pimienta"
    #expect(
      viewModel.results == [
        .grape(
          id: "syrah", name: syrah.names, color: .red,
          match: .aroma(name: "Pimienta negra", kind: .primary))
      ]
    )
  }

  @Test("results follow the query once loaded")
  func resultsFollowQuery() async {
    let viewModel = makeViewModel(grapes: .success(grapes), regions: .success(regions))
    await viewModel.load()

    viewModel.query = "me"
    #expect(viewModel.results.map(\.id) == ["region:ar-mendoza", "grape:merlot"])

    viewModel.query = "cot"
    #expect(
      viewModel.results
        == [.grape(id: "malbec", name: grapes[0].names, color: .red, match: .alias("Côt"))]
    )

    viewModel.query = "riesling"
    #expect(viewModel.results.isEmpty)
  }

  @Test("isQueryBlank is true for empty or whitespace-only queries", arguments: ["", "  ", "\t"])
  func blankQuery(query: String) {
    let viewModel = makeViewModel(grapes: .success(grapes), regions: .success(regions))
    viewModel.query = query
    #expect(viewModel.isQueryBlank)
    #expect(viewModel.results.isEmpty)
  }

  @Test("isQueryBlank is false once the query has text")
  func nonBlankQuery() {
    let viewModel = makeViewModel(grapes: .success(grapes), regions: .success(regions))
    viewModel.query = " m "
    #expect(!viewModel.isQueryBlank)
  }
}
