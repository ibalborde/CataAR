import DesignSystem
import Domain
import SwiftUI

struct RegionProtectedDesignationsSection: View {
  let designations: [Region.ProtectedDesignation]

  var body: some View {
    if !designations.isEmpty {
      VStack(alignment: .leading, spacing: Spacing.s) {
        Text(String(localized: "regions.detail.protectedDesignations", bundle: .module))
          .font(.title3.bold())
        ForEach(Array(designations.enumerated()), id: \.offset) { _, designation in
          VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("\(designation.kind.rawValue) — \(designation.name.es)")
              .font(.headline)
            Text(designation.rules.es)
              .font(.callout)
              .foregroundStyle(.secondary)
          }
        }
      }
    }
  }
}
