import DesignSystem
import Domain
import SwiftUI

struct RegionGeographySection: View {
  let region: Region

  var body: some View {
    VStack(alignment: .leading, spacing: Spacing.s) {
      if let altitude = region.altitudeMeters {
        LabeledRow(
          titleKey: "regions.detail.altitude",
          value: "\(altitude.min)–\(altitude.max) m"
        )
      }
      if let climate = region.climate {
        LabeledBlock(titleKey: "regions.detail.climate", text: climate.es)
      }
      if let soils = region.soils {
        LabeledBlock(titleKey: "regions.detail.soils", text: soils.es)
      }
      if let wineStyle = region.wineStyle {
        LabeledBlock(titleKey: "regions.detail.wineStyle", text: wineStyle.es)
      }
    }
  }
}

private struct LabeledRow: View {
  let titleKey: String.LocalizationValue
  let value: String

  var body: some View {
    HStack {
      Text(String(localized: titleKey, bundle: .module))
        .font(.subheadline.weight(.semibold))
      Spacer()
      Text(value)
        .foregroundStyle(.secondary)
    }
  }
}

private struct LabeledBlock: View {
  let titleKey: String.LocalizationValue
  let text: String

  var body: some View {
    VStack(alignment: .leading, spacing: Spacing.xs) {
      Text(String(localized: titleKey, bundle: .module))
        .font(.headline)
      Text(text)
    }
  }
}
