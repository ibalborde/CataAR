import Foundation

public struct AboutContent: Sendable {
  public let appVersion: String
  public let contentVersion: String
  public let sources: [AboutSource]

  public init(appVersion: String, contentVersion: String, sources: [AboutSource]) {
    self.appVersion = appVersion
    self.contentVersion = contentVersion
    self.sources = sources
  }
}

/// A bibliographic source cited across the content, with how many sheets cite it.
public struct AboutSource: Sendable, Hashable, Identifiable {
  public let title: String
  public let url: URL
  public let citedBy: Int

  public init(title: String, url: URL, citedBy: Int) {
    self.title = title
    self.url = url
    self.citedBy = citedBy
  }

  public var id: URL { url }
}
