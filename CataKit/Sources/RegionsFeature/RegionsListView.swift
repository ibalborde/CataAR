import DesignSystem
import Domain
import SwiftUI

#if DEBUG
  import TestSupport
#endif

public struct RegionsListView: View {
  @State private var viewModel: RegionsListViewModel
  private let onSelectRegion: (String) -> Void

  public init(viewModel: RegionsListViewModel, onSelectRegion: @escaping (String) -> Void) {
    _viewModel = State(initialValue: viewModel)
    self.onSelectRegion = onSelectRegion
  }

  public var body: some View {
    content
      .navigationTitle(String(localized: "regions.list.title", bundle: .module))
      .task { await viewModel.load() }
  }

  @ViewBuilder
  private var content: some View {
    switch viewModel.state {
    case .loading:
      ProgressView()
    case .loaded(let nodes):
      List(nodes) { node in
        Button {
          onSelectRegion(node.id)
        } label: {
          NavigationRowLabel { RegionRow(node: node) }
        }
        .buttonStyle(.plain)
      }
    case .empty:
      ContentUnavailableView(
        String(localized: "regions.list.empty", bundle: .module),
        systemImage: "map"
      )
    case .failed:
      ContentUnavailableView(
        String(localized: "regions.list.error", bundle: .module),
        systemImage: "exclamationmark.triangle"
      )
    }
  }
}

private struct RegionRow: View {
  let node: RegionNode

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  var body: some View {
    VStack(alignment: .leading, spacing: Spacing.xs) {
      Text(node.region.names.es)
        .font(.headline)
      Text(String(localized: node.region.level.displayNameKey, bundle: .module))
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }
    .padding(.leading, indentation)
  }

  /// Indentation hints at the hierarchy; dropped at accessibility sizes where width is scarce
  /// and the level subtitle already conveys it.
  private var indentation: CGFloat {
    dynamicTypeSize.isAccessibilitySize ? 0 : CGFloat(node.depth) * Spacing.m
  }
}

#if DEBUG
  #Preview("Con contenido") {
    NavigationStack {
      RegionsListView(
        viewModel: RegionsListViewModel(repository: PreviewCatalog.regionRepository),
        onSelectRegion: { _ in }
      )
    }
  }

  #Preview("Vacía") {
    NavigationStack {
      RegionsListView(
        viewModel: RegionsListViewModel(repository: FakeRegionRepository(result: .success([]))),
        onSelectRegion: { _ in }
      )
    }
  }

  #Preview("Error") {
    NavigationStack {
      RegionsListView(
        viewModel: RegionsListViewModel(
          repository: FakeRegionRepository(result: .failure(.notFound(id: "regions")))
        ),
        onSelectRegion: { _ in }
      )
    }
  }
#endif
