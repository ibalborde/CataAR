import DesignSystem
import Domain
import SwiftUI

#if DEBUG
  import TestSupport
#endif

public struct SearchView: View {
  @State private var viewModel: SearchViewModel
  private let onSelectGrape: (String) -> Void
  private let onSelectRegion: (String) -> Void

  public init(
    viewModel: SearchViewModel,
    onSelectGrape: @escaping (String) -> Void,
    onSelectRegion: @escaping (String) -> Void
  ) {
    _viewModel = State(initialValue: viewModel)
    self.onSelectGrape = onSelectGrape
    self.onSelectRegion = onSelectRegion
  }

  public var body: some View {
    content
      .navigationTitle(String(localized: "search.title", bundle: .module))
      .searchable(
        text: $viewModel.query,
        prompt: Text(String(localized: "search.prompt", bundle: .module))
      )
      .task { await viewModel.load() }
  }

  @ViewBuilder
  private var content: some View {
    switch viewModel.state {
    case .loading:
      ProgressView()
    case .loaded:
      if viewModel.isQueryBlank {
        ContentUnavailableView(
          String(localized: "search.idle.title", bundle: .module),
          systemImage: "magnifyingglass",
          description: Text(String(localized: "search.idle.description", bundle: .module))
        )
      } else if viewModel.results.isEmpty {
        ContentUnavailableView.search(text: viewModel.query)
      } else {
        SearchResultsList(
          results: viewModel.results,
          onSelectGrape: onSelectGrape,
          onSelectRegion: onSelectRegion
        )
      }
    case .empty:
      ContentUnavailableView(
        String(localized: "search.empty", bundle: .module),
        systemImage: "magnifyingglass"
      )
    case .failed:
      ContentUnavailableView(
        String(localized: "search.error", bundle: .module),
        systemImage: "exclamationmark.triangle"
      )
    }
  }
}

#if DEBUG
  #Preview("Con contenido") {
    NavigationStack {
      SearchView(
        viewModel: SearchViewModel(
          grapeRepository: FakeGrapeRepository(
            result: .success([
              GrapeFixture.make(
                id: "malbec",
                names: LocalizedText(values: ["es": "Malbec"]),
                aliases: ["Côt", "Auxerrois"]
              ),
              GrapeFixture.make(
                id: "torrontes-riojano",
                names: LocalizedText(values: ["es": "Torrontés Riojano"]),
                color: .white
              ),
            ])
          ),
          regionRepository: FakeRegionRepository(
            result: .success([
              RegionFixture.make(
                id: "ar-mendoza-lujan-de-cuyo",
                names: LocalizedText(values: ["es": "Luján de Cuyo"])
              )
            ])
          )
        ),
        onSelectGrape: { _ in },
        onSelectRegion: { _ in }
      )
    }
  }

  #Preview("Error") {
    NavigationStack {
      SearchView(
        viewModel: SearchViewModel(
          grapeRepository: FakeGrapeRepository(result: .failure(.notFound(id: "grapes"))),
          regionRepository: FakeRegionRepository(result: .success([]))
        ),
        onSelectGrape: { _ in },
        onSelectRegion: { _ in }
      )
    }
  }
#endif
