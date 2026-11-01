import SwiftUI

/// Label for a list row that pushes a detail screen: content plus a trailing chevron.
/// Wrap it in a `Button` so VoiceOver announces the row as a single, actionable element.
public struct NavigationRowLabel<Content: View>: View {
  private let content: Content

  public init(@ViewBuilder content: () -> Content) {
    self.content = content()
  }

  public var body: some View {
    HStack(spacing: Spacing.s) {
      content
        .frame(maxWidth: .infinity, alignment: .leading)
      Image(systemName: "chevron.right")
        .font(.footnote.weight(.semibold))
        .foregroundStyle(.tertiary)
        .accessibilityHidden(true)
    }
    .contentShape(Rectangle())
  }
}
