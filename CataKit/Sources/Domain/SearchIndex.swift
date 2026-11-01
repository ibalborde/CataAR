import Foundation

/// In-memory, case- and diacritic-insensitive search over grape and region names.
/// Grapes also match by alias and by aroma descriptor name. Name and alias hits come first,
/// aroma hits after; within each tier results rank prefix > word start > substring, then
/// alphabetically.
public struct SearchIndex: Sendable {
  private struct Entry: Sendable {
    let result: SearchResult
    let foldedName: String
    let foldedAliases: [(original: String, folded: String)]
    let aromas: [(name: String, folded: String, kind: AromaKind)]
  }

  private enum MatchTier: Int, Comparable {
    case nameOrAlias
    case aroma

    static func < (lhs: MatchTier, rhs: MatchTier) -> Bool {
      lhs.rawValue < rhs.rawValue
    }
  }

  private struct Hit {
    let tier: MatchTier
    let rank: MatchRank
    let name: String
    let result: SearchResult
  }

  private enum MatchRank: Int, Comparable {
    case prefix
    case wordStart
    case substring

    static func < (lhs: MatchRank, rhs: MatchRank) -> Bool {
      lhs.rawValue < rhs.rawValue
    }
  }

  private let entries: [Entry]

  public init(grapes: [Grape], regions: [Region], descriptors: [Descriptor] = []) {
    let descriptorNames = Dictionary(
      descriptors.map { ($0.id, $0.names.es) }, uniquingKeysWith: { first, _ in first })
    let grapeEntries = grapes.map { grape in
      Entry(
        result: .grape(id: grape.id, name: grape.names, color: grape.color, match: .name),
        foldedName: Self.fold(grape.names.es),
        foldedAliases: grape.aliases.map { ($0, Self.fold($0)) },
        aromas: grape.aromas.compactMap { aroma in
          descriptorNames[aroma.descriptorId].map { ($0, Self.fold($0), aroma.kind) }
        }
      )
    }
    let regionEntries = regions.map { region in
      Entry(
        result: .region(id: region.id, name: region.names, level: region.level),
        foldedName: Self.fold(region.names.es),
        foldedAliases: [],
        aromas: []
      )
    }
    entries = grapeEntries + regionEntries
  }

  public var isEmpty: Bool {
    entries.isEmpty
  }

  public func search(_ query: String) -> [SearchResult] {
    let needle = Self.fold(query.trimmingCharacters(in: .whitespacesAndNewlines))
    guard !needle.isEmpty else { return [] }

    return
      entries
      .compactMap { hit(for: needle, in: $0) }
      .sorted { lhs, rhs in
        if lhs.tier != rhs.tier { return lhs.tier < rhs.tier }
        if lhs.rank != rhs.rank { return lhs.rank < rhs.rank }
        return lhs.name < rhs.name
      }
      .map(\.result)
  }

  private func hit(for needle: String, in entry: Entry) -> Hit? {
    if let rank = Self.rank(of: needle, in: entry.foldedName) {
      return Hit(tier: .nameOrAlias, rank: rank, name: entry.foldedName, result: entry.result)
    }
    let aliasMatch = entry.foldedAliases
      .compactMap { alias in Self.rank(of: needle, in: alias.folded).map { ($0, alias.original) } }
      .min { $0.0 < $1.0 }
    if let (rank, alias) = aliasMatch {
      return Hit(
        tier: .nameOrAlias, rank: rank, name: entry.foldedName,
        result: entry.result.withMatch(.alias(alias)))
    }
    let aromaMatch = entry.aromas
      .compactMap { aroma in Self.rank(of: needle, in: aroma.folded).map { ($0, aroma) } }
      .min { $0.0 < $1.0 }
    if let (rank, aroma) = aromaMatch {
      return Hit(
        tier: .aroma, rank: rank, name: entry.foldedName,
        result: entry.result.withMatch(.aroma(name: aroma.name, kind: aroma.kind)))
    }
    return nil
  }

  private static func rank(of needle: String, in haystack: String) -> MatchRank? {
    if haystack.hasPrefix(needle) { return .prefix }
    let words = haystack.split(whereSeparator: { !$0.isLetter && !$0.isNumber })
    if words.contains(where: { $0.hasPrefix(needle) }) { return .wordStart }
    if haystack.contains(needle) { return .substring }
    return nil
  }

  private static func fold(_ text: String) -> String {
    text.folding(
      options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "es"))
  }
}

extension SearchResult {
  fileprivate func withMatch(_ match: GrapeMatch) -> SearchResult {
    guard case .grape(let id, let name, let color, _) = self else { return self }
    return .grape(id: id, name: name, color: color, match: match)
  }
}
