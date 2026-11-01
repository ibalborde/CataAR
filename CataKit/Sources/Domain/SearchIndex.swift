import Foundation

/// In-memory, case- and diacritic-insensitive search over grape and region names.
/// Grapes also match by alias. Results are ranked prefix > word start > substring,
/// then alphabetically.
public struct SearchIndex: Sendable {
  private struct Entry: Sendable {
    let result: SearchResult
    let foldedName: String
    let foldedAliases: [(original: String, folded: String)]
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

  public init(grapes: [Grape], regions: [Region]) {
    let grapeEntries = grapes.map { grape in
      Entry(
        result: .grape(id: grape.id, name: grape.names, color: grape.color, matchedAlias: nil),
        foldedName: Self.fold(grape.names.es),
        foldedAliases: grape.aliases.map { ($0, Self.fold($0)) }
      )
    }
    let regionEntries = regions.map { region in
      Entry(
        result: .region(id: region.id, name: region.names, level: region.level),
        foldedName: Self.fold(region.names.es),
        foldedAliases: []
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
      .compactMap { entry -> (rank: MatchRank, name: String, result: SearchResult)? in
        if let rank = Self.rank(of: needle, in: entry.foldedName) {
          return (rank, entry.foldedName, entry.result)
        }
        let aliasMatch = entry.foldedAliases
          .compactMap { alias in
            Self.rank(of: needle, in: alias.folded).map { ($0, alias.original) }
          }
          .min { $0.0 < $1.0 }
        guard let (rank, alias) = aliasMatch else { return nil }
        return (rank, entry.foldedName, entry.result.withMatchedAlias(alias))
      }
      .sorted { lhs, rhs in
        lhs.rank != rhs.rank ? lhs.rank < rhs.rank : lhs.name < rhs.name
      }
      .map(\.result)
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
  fileprivate func withMatchedAlias(_ alias: String) -> SearchResult {
    guard case .grape(let id, let name, let color, _) = self else { return self }
    return .grape(id: id, name: name, color: color, matchedAlias: alias)
  }
}
