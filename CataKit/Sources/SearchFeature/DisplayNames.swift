import Domain
import Foundation

extension WineColor {
  var displayNameKey: String.LocalizationValue {
    switch self {
    case .red: "wineColor.red"
    case .white: "wineColor.white"
    case .rosado: "wineColor.rosado"
    }
  }
}

extension RegionLevel {
  var displayNameKey: String.LocalizationValue {
    switch self {
    case .country: "regionLevel.country"
    case .province: "regionLevel.province"
    case .region: "regionLevel.region"
    case .department: "regionLevel.department"
    case .district: "regionLevel.district"
    case .gi: "regionLevel.gi"
    }
  }
}
