import SwiftUI

/// Label for a button that navigates to another sheet (grape ↔ region).
/// Tinted title plus trailing chevron, so cross-links read as tappable,
/// with optional supporting content underneath.
public struct CrossLinkLabel<Detail: View>: View {
  private let title: String
  private let detail: Detail

  public init(_ title: String, @ViewBuilder detail: () -> Detail) {
    self.title = title
    self.detail = detail()
  }

  public var body: some View {
    HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
      VStack(alignment: .leading, spacing: Spacing.xs) {
        Text(title)
          .font(.headline)
          .foregroundStyle(.tint)
        detail
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      Image(systemName: "chevron.right")
        .font(.footnote.weight(.semibold))
        .foregroundStyle(.tertiary)
        .accessibilityHidden(true)
    }
    .contentShape(Rectangle())
  }
}

extension CrossLinkLabel where Detail == EmptyView {
  public init(_ title: String) {
    self.init(title) { EmptyView() }
  }
}

#Preview {
  VStack(alignment: .leading, spacing: Spacing.m) {
    Button {
    } label: {
      CrossLinkLabel("Bonarda") {
        Text("Texto de ejemplo para la diferencia entre cepas.")
          .font(.callout)
          .foregroundStyle(.secondary)
      }
    }
    Button {
    } label: {
      CrossLinkLabel("Malbec")
    }
  }
  .buttonStyle(.plain)
  .padding()
}
