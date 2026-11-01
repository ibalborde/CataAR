import DesignSystem
import Domain
import SwiftUI

struct GrapeRegionalExpressionsSection: View {
  let regionalExpressions: [Grape.RegionalExpression]
  let regionNames: [String: String]
  let onSelectRegion: (String) -> Void

  var body: some View {
    if !regionalExpressions.isEmpty {
      VStack(alignment: .leading, spacing: Spacing.m) {
        SectionHeader(String(localized: "grapes.detail.regionalExpressions", bundle: .module))
        ForEach(regionalExpressions, id: \.regionId) { expression in
          Button {
            onSelectRegion(expression.regionId)
          } label: {
            CrossLinkLabel(regionNames[expression.regionId] ?? expression.regionId) {
              Text(expression.notes.es)
                .font(.callout)
            }
          }
          .buttonStyle(.plain)
        }
      }
    }
  }
}
