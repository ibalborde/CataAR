import DesignSystem
import Domain
import SwiftUI

struct GrapeStructureSection: View {
  let structure: Grape.Structure

  private var rows: [(key: String, labelKey: String.LocalizationValue, value: Int)] {
    [
      ("body", "grapes.detail.structure.body", structure.body),
      ("tannin", "grapes.detail.structure.tannin", structure.tannin),
      ("acidity", "grapes.detail.structure.acidity", structure.acidity),
      ("alcohol", "grapes.detail.structure.alcohol", structure.alcohol),
      ("colorIntensity", "grapes.detail.structure.colorIntensity", structure.colorIntensity),
    ]
  }

  var body: some View {
    VStack(alignment: .leading, spacing: Spacing.s) {
      Text(String(localized: "grapes.detail.structure", bundle: .module))
        .font(.title3.bold())
      ForEach(rows, id: \.key) { row in
        StructureRow(labelKey: row.labelKey, value: row.value)
      }
    }
  }
}

private struct StructureRow: View {
  let labelKey: String.LocalizationValue
  let value: Int

  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  var body: some View {
    let layout =
      dynamicTypeSize.isAccessibilitySize
      ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xs))
      : AnyLayout(HStackLayout(spacing: Spacing.m))
    let label = String(localized: labelKey, bundle: .module)

    layout {
      Text(label)
        .frame(maxWidth: .infinity, alignment: .leading)
      StructureScaleView(value: value)
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(label)
    .accessibilityValue(
      String(localized: "grapes.detail.structure.value \(value)", bundle: .module))
  }
}

private struct StructureScaleView: View {
  let value: Int

  @ScaledMetric(relativeTo: .body) private var dotSize: CGFloat = 10

  var body: some View {
    HStack(spacing: Spacing.xs) {
      ForEach(1...5, id: \.self) { step in
        Circle()
          .fill(step <= value ? Color.accentColor : Color.secondary.opacity(0.25))
          .frame(width: dotSize, height: dotSize)
      }
    }
  }
}
