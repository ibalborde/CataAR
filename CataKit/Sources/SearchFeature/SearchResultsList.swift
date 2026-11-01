import DesignSystem
import Domain
import SwiftUI

struct SearchResultsList: View {
  let results: [SearchResult]
  let onSelectGrape: (String) -> Void
  let onSelectRegion: (String) -> Void

  var body: some View {
    List(results) { result in
      Button {
        select(result)
      } label: {
        NavigationRowLabel { SearchResultRow(result: result) }
      }
      .buttonStyle(.plain)
    }
  }

  private func select(_ result: SearchResult) {
    switch result {
    case .grape(let id, _, _, _): onSelectGrape(id)
    case .region(let id, _, _): onSelectRegion(id)
    }
  }
}

private struct SearchResultRow: View {
  let result: SearchResult

  var body: some View {
    HStack(spacing: Spacing.m) {
      Image(systemName: systemImage)
        .foregroundStyle(.secondary)
        .accessibilityHidden(true)
      VStack(alignment: .leading, spacing: Spacing.xs) {
        Text(title)
          .font(.headline)
        Text(subtitle)
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }
    }
    .contentShape(Rectangle())
    .accessibilityElement(children: .combine)
  }

  private var systemImage: String {
    switch result {
    case .grape: "wineglass"
    case .region: "map"
    }
  }

  private var title: String {
    switch result {
    case .grape(_, let name, _, _), .region(_, let name, _): name.es
    }
  }

  private var subtitle: String {
    switch result {
    case .grape(_, _, let color, .name):
      String(localized: color.displayNameKey, bundle: .module)
    case .grape(_, _, _, .alias(let alias)):
      String(localized: "search.result.alias \(alias)", bundle: .module)
    case .grape(_, _, _, .aroma(let name, .primary)):
      String(localized: "search.result.aroma.primary \(name)", bundle: .module)
    case .grape(_, _, _, .aroma(let name, .secondary)):
      String(localized: "search.result.aroma.secondary \(name)", bundle: .module)
    case .grape(_, _, _, .aroma(let name, .tertiary)):
      String(localized: "search.result.aroma.tertiary \(name)", bundle: .module)
    case .region(_, _, let level):
      String(localized: level.displayNameKey, bundle: .module)
    }
  }
}
