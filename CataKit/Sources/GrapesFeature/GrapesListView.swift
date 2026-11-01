import DesignSystem
import Domain
import SwiftUI

#if DEBUG
  import TestSupport
#endif

public struct GrapesListView: View {
  @State private var viewModel: GrapesListViewModel
  private let onSelectGrape: (String) -> Void

  public init(viewModel: GrapesListViewModel, onSelectGrape: @escaping (String) -> Void) {
    _viewModel = State(initialValue: viewModel)
    self.onSelectGrape = onSelectGrape
  }

  public var body: some View {
    content
      .navigationTitle(String(localized: "grapes.list.title", bundle: .module))
      .task { await viewModel.load() }
  }

  @ViewBuilder
  private var content: some View {
    switch viewModel.state {
    case .loading:
      ProgressView()
    case .loaded(let grapes):
      List(grapes) { grape in
        Button {
          onSelectGrape(grape.id)
        } label: {
          NavigationRowLabel { GrapeRow(grape: grape) }
        }
        .buttonStyle(.plain)
      }
    case .empty:
      ContentUnavailableView(
        String(localized: "grapes.list.empty", bundle: .module),
        systemImage: "wineglass"
      )
    case .failed:
      ContentUnavailableView(
        String(localized: "grapes.list.error", bundle: .module),
        systemImage: "exclamationmark.triangle"
      )
    }
  }
}

private struct GrapeRow: View {
  let grape: Grape

  var body: some View {
    VStack(alignment: .leading, spacing: Spacing.xs) {
      Text(grape.names.es)
        .font(.headline)
      Text(String(localized: grape.color.displayNameKey, bundle: .module))
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }
  }
}

#if DEBUG
  #Preview("Con contenido") {
    NavigationStack {
      GrapesListView(
        viewModel: GrapesListViewModel(repository: PreviewCatalog.grapeRepository),
        onSelectGrape: { _ in }
      )
    }
  }

  #Preview("Vacía") {
    NavigationStack {
      GrapesListView(
        viewModel: GrapesListViewModel(repository: FakeGrapeRepository(result: .success([]))),
        onSelectGrape: { _ in }
      )
    }
  }

  #Preview("Error") {
    NavigationStack {
      GrapesListView(
        viewModel: GrapesListViewModel(
          repository: FakeGrapeRepository(result: .failure(.notFound(id: "grapes")))
        ),
        onSelectGrape: { _ in }
      )
    }
  }
#endif
