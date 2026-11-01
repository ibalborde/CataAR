/// A single hit returned by `SearchIndex`. `id` is namespaced by kind so grape and region slugs
/// never collide in a mixed list.
public enum SearchResult: Sendable, Hashable, Identifiable {
  case grape(id: String, name: LocalizedText, color: WineColor, matchedAlias: String?)
  case region(id: String, name: LocalizedText, level: RegionLevel)

  public var id: String {
    switch self {
    case .grape(let id, _, _, _): "grape:\(id)"
    case .region(let id, _, _): "region:\(id)"
    }
  }
}
