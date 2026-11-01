import DesignSystem
import Domain
import SwiftUI

struct GrapeConfusedWithSection: View {
  let confusedWith: [Grape.ConfusedWithReference]
  let grapeNames: [String: String]
  let onSelectGrape: (String) -> Void

  var body: some View {
    if !confusedWith.isEmpty {
      VStack(alignment: .leading, spacing: Spacing.m) {
        SectionHeader(String(localized: "grapes.detail.confusedWith", bundle: .module))
        ForEach(confusedWith, id: \.grapeId) { entry in
          Button {
            onSelectGrape(entry.grapeId)
          } label: {
            CrossLinkLabel(grapeNames[entry.grapeId] ?? entry.grapeId) {
              Text(entry.howToTell.es)
                .font(.callout)
                .foregroundStyle(.secondary)
            }
          }
          .buttonStyle(.plain)
        }
      }
    }
  }
}
