import DesignSystem
import Domain
import SwiftUI

struct RegionParentSection: View {
  let parentId: String?
  let parentName: String?
  let onSelectRegion: (String) -> Void

  var body: some View {
    if let parentId, let parentName {
      Button {
        onSelectRegion(parentId)
      } label: {
        HStack {
          Image(systemName: "chevron.up")
          Text(parentName)
            .font(.subheadline.weight(.semibold))
        }
        .foregroundStyle(.tint)
      }
      .buttonStyle(.plain)
      .accessibilityLabel(String(localized: "regions.detail.parent \(parentName)", bundle: .module))
    }
  }
}
