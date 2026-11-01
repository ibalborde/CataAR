import DesignSystem
import Domain
import SwiftUI

struct GrapeSourcesSection: View {
  let sources: [Source]

  var body: some View {
    if !sources.isEmpty {
      VStack(alignment: .leading, spacing: Spacing.s) {
        SectionHeader(String(localized: "grapes.detail.sources", bundle: .module))
        ForEach(sources, id: \.url) { source in
          Link(source.title, destination: source.url)
            .font(.caption)
        }
      }
    }
  }
}
