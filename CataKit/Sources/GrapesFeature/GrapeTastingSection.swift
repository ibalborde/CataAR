import DesignSystem
import Domain
import SwiftUI

struct GrapeTastingSection: View {
  let palate: LocalizedText
  let blindTastingKeys: [LocalizedText]

  var body: some View {
    VStack(alignment: .leading, spacing: Spacing.s) {
      SectionHeader(String(localized: "grapes.detail.palate", bundle: .module))
      Text(palate.es)
      if !blindTastingKeys.isEmpty {
        Text(String(localized: "grapes.detail.blindTastingKeys", bundle: .module))
          .font(.headline)
          .subsectionHeading()
          .padding(.top, Spacing.xs)
        ForEach(Array(blindTastingKeys.enumerated()), id: \.offset) { _, key in
          Label(key.es, systemImage: "checkmark.circle")
            .font(.callout)
        }
      }
    }
  }
}
