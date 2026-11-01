import DesignSystem
import Domain
import SwiftUI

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
    case .loaded(let regions):
      List(regions) { region in
        RegionRow(region: region)
          .contentShape(Rectangle())
          .onTapGesture { onSelectRegion(region.id) }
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
  let region: Region

  var body: some View {
    VStack(alignment: .leading, spacing: Spacing.xs) {
      Text(region.names.es)
        .font(.headline)
      Text(String(localized: region.level.displayNameKey, bundle: .module))
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }
  }
}
