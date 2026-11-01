import DesignSystem
import Domain
import SwiftUI

struct RegionKeyGrapesSection: View {
  let keyGrapeIds: [String]
  let grapeNames: [String: String]
  let onSelectGrape: (String) -> Void

  var body: some View {
    if !keyGrapeIds.isEmpty {
      VStack(alignment: .leading, spacing: Spacing.s) {
        Text(String(localized: "regions.detail.keyGrapes", bundle: .module))
          .font(.title3.bold())
        ForEach(keyGrapeIds, id: \.self) { grapeId in
          Button {
            onSelectGrape(grapeId)
          } label: {
            CrossLinkLabel(grapeNames[grapeId] ?? grapeId)
          }
          .buttonStyle(.plain)
        }
      }
    }
  }
}
