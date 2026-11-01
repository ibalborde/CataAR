/// A single hit returned by `SearchIndex`. `id` is namespaced by kind so grape and region slugs
/// never collide in a mixed list.
public enum SearchResult: Sendable, Hashable, Identifiable {
  case grape(id: String, name: LocalizedText, color: WineColor, match: GrapeMatch)
  case region(id: String, name: LocalizedText, level: RegionLevel)

  public var id: String {
    switch self {
    case .grape(let id, _, _, _): "grape:\(id)"
    case .region(let id, _, _): "region:\(id)"
    }
  }
}

/// Why a grape matched a query, so the UI can explain the hit.
public enum GrapeMatch: Sendable, Hashable {
  case name
  case alias(String)
  case aroma(name: String, kind: AromaKind)
}
