import Domain

public struct RegionDetailContent: Sendable {
  public let region: Region
  public let grapeNames: [String: String]
  public let parentName: String?

  public init(region: Region, grapeNames: [String: String], parentName: String?) {
    self.region = region
    self.grapeNames = grapeNames
    self.parentName = parentName
  }
}
