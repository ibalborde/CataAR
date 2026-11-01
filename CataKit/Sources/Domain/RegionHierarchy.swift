import Foundation

/// A region positioned in the region tree, for flat hierarchical lists.
public struct RegionNode: Sendable, Hashable, Identifiable {
  public let region: Region
  public let depth: Int

  public init(region: Region, depth: Int) {
    self.region = region
    self.depth = depth
  }

  public var id: String { region.id }
}

/// Orders regions as a depth-first walk of the `parentId` tree.
public enum RegionHierarchy {
  /// Each region is followed by its descendants; siblings are sorted by Spanish name
  /// ignoring case and diacritics. Regions whose parent is missing become roots, and a
  /// parent cycle is broken so every region appears exactly once.
  public static func flatten(_ regions: [Region]) -> [RegionNode] {
    let ids = Set(regions.map(\.id))
    let children = Dictionary(grouping: regions) { region in
      region.parentId.flatMap { ids.contains($0) ? $0 : nil }
    }
    .mapValues(sortedByName)

    var visited: Set<String> = []
    var result: [RegionNode] = []

    func visit(_ region: Region, depth: Int) {
      guard visited.insert(region.id).inserted else { return }
      result.append(RegionNode(region: region, depth: depth))
      for child in children[region.id] ?? [] {
        visit(child, depth: depth + 1)
      }
    }

    for root in children[nil] ?? [] {
      visit(root, depth: 0)
    }
    for region in sortedByName(regions) where !visited.contains(region.id) {
      visit(region, depth: 0)
    }
    return result
  }

  private static func sortedByName(_ regions: [Region]) -> [Region] {
    regions.sorted { lhs, rhs in
      lhs.names.es.compare(
        rhs.names.es,
        options: [.caseInsensitive, .diacriticInsensitive],
        locale: Locale(identifier: "es")
      ) == .orderedAscending
    }
  }
}
