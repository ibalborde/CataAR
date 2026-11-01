import DesignSystem
import Domain
import SwiftUI

#if DEBUG
  import TestSupport
#endif

public struct RegionDetailView: View {
  @State private var viewModel: RegionDetailViewModel
  private let onSelectGrape: (String) -> Void
  private let onSelectRegion: (String) -> Void

  public init(
    viewModel: RegionDetailViewModel,
    onSelectGrape: @escaping (String) -> Void,
    onSelectRegion: @escaping (String) -> Void
  ) {
    _viewModel = State(initialValue: viewModel)
    self.onSelectGrape = onSelectGrape
    self.onSelectRegion = onSelectRegion
  }

  public var body: some View {
    content
      .task { await viewModel.load() }
  }

  @ViewBuilder
  private var content: some View {
    switch viewModel.state {
    case .loading:
      ProgressView()
    case .loaded(let detail):
      RegionDetailContentView(
        detail: detail,
        onSelectGrape: onSelectGrape,
        onSelectRegion: onSelectRegion
      )
    case .empty, .failed:
      ContentUnavailableView(
        String(localized: "regions.detail.error", bundle: .module),
        systemImage: "exclamationmark.triangle"
      )
    }
  }
}

private struct RegionDetailContentView: View {
  let detail: RegionDetailContent
  let onSelectGrape: (String) -> Void
  let onSelectRegion: (String) -> Void

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: Spacing.l) {
        RegionParentSection(
          parentId: detail.region.parentId,
          parentName: detail.parentName,
          onSelectRegion: onSelectRegion
        )
        RegionGeographySection(region: detail.region)
        RegionKeyGrapesSection(
          keyGrapeIds: detail.region.keyGrapeIds,
          grapeNames: detail.grapeNames,
          onSelectGrape: onSelectGrape
        )
        RegionProtectedDesignationsSection(designations: detail.region.protectedDesignations)
        RegionSourcesSection(sources: detail.region.sources)
      }
      .padding(Spacing.m)
    }
    .navigationTitle(detail.region.names.es)
  }
}

#if DEBUG
  #Preview("Luján de Cuyo") {
    NavigationStack {
      RegionDetailView(
        viewModel: RegionDetailViewModel(
          regionId: "ar-mendoza-lujan-de-cuyo",
          regionRepository: PreviewCatalog.regionRepository,
          grapeRepository: PreviewCatalog.grapeRepository
        ),
        onSelectGrape: { _ in },
        onSelectRegion: { _ in }
      )
    }
  }

  #Preview("País (sin padre)") {
    NavigationStack {
      RegionDetailView(
        viewModel: RegionDetailViewModel(
          regionId: "ar",
          regionRepository: PreviewCatalog.regionRepository,
          grapeRepository: PreviewCatalog.grapeRepository
        ),
        onSelectGrape: { _ in },
        onSelectRegion: { _ in }
      )
    }
  }

  #Preview("No encontrada") {
    NavigationStack {
      RegionDetailView(
        viewModel: RegionDetailViewModel(
          regionId: "inexistente",
          regionRepository: PreviewCatalog.regionRepository,
          grapeRepository: PreviewCatalog.grapeRepository
        ),
        onSelectGrape: { _ in },
        onSelectRegion: { _ in }
      )
    }
  }
#endif
