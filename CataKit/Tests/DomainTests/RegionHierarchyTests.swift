import Domain
import TestSupport
import Testing

@Suite("RegionHierarchy")
struct RegionHierarchyTests {
  private func region(_ id: String, _ name: String, parent: String? = nil) -> Region {
    RegionFixture.make(id: id, parentId: parent, names: LocalizedText(values: ["es": name]))
  }

  @Test("each parent is followed by its descendants, depth-first")
  func depthFirstOrder() {
    let regions = [
      region("ar-mendoza-lujan-de-cuyo", "Luján de Cuyo", parent: "ar-mendoza"),
      region("ar-salta", "Salta", parent: "ar"),
      region("ar", "Argentina"),
      region("ar-salta-cafayate", "Cafayate", parent: "ar-salta"),
      region("ar-mendoza", "Mendoza", parent: "ar"),
    ]
    let nodes = RegionHierarchy.flatten(regions)
    #expect(
      nodes.map(\.id) == [
        "ar", "ar-mendoza", "ar-mendoza-lujan-de-cuyo", "ar-salta", "ar-salta-cafayate",
      ]
    )
    #expect(nodes.map(\.depth) == [0, 1, 2, 1, 2])
  }

  @Test("siblings are sorted alphabetically ignoring diacritics")
  func siblingsAlphabetical() {
    let regions = [
      region("ar", "Argentina"),
      region("c", "Valle de Uco", parent: "ar"),
      region("a", "Luján de Cuyo", parent: "ar"),
      region("b", "Ándalo", parent: "ar"),
    ]
    #expect(RegionHierarchy.flatten(regions).map(\.id) == ["ar", "b", "a", "c"])
  }

  @Test("a region whose parent is missing is treated as a root")
  func orphanIsRoot() {
    let regions = [
      region("ar-mendoza", "Mendoza", parent: "ar"),
      region("ar-mendoza-lujan-de-cuyo", "Luján de Cuyo", parent: "ar-mendoza"),
    ]
    let nodes = RegionHierarchy.flatten(regions)
    #expect(nodes.map(\.id) == ["ar-mendoza", "ar-mendoza-lujan-de-cuyo"])
    #expect(nodes.map(\.depth) == [0, 1])
  }

  @Test("a parent cycle does not loop forever and keeps every region once")
  func cycleIsBroken() {
    let regions = [region("a", "A", parent: "b"), region("b", "B", parent: "a")]
    let ids = RegionHierarchy.flatten(regions).map(\.id)
    #expect(Set(ids) == ["a", "b"])
    #expect(ids.count == 2)
  }

  @Test("empty input yields no nodes")
  func empty() {
    #expect(RegionHierarchy.flatten([]).isEmpty)
  }
}
