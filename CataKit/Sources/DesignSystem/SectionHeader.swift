import SwiftUI

/// Title of a section inside a detail sheet. Exposed as an accessibility heading so
/// VoiceOver users can jump between sections with the rotor.
public struct SectionHeader: View {
  private let title: String

  public init(_ title: String) {
    self.title = title
  }

  public var body: some View {
    Text(title)
      .font(.title3.bold())
      .accessibilityAddTraits(.isHeader)
      .accessibilityHeading(.h2)
  }
}

extension View {
  /// Marks a subsection title (one level under `SectionHeader`) as an accessibility heading.
  public func subsectionHeading() -> some View {
    accessibilityAddTraits(.isHeader)
      .accessibilityHeading(.h3)
  }
}
