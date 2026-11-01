import Domain
import TestSupport
import Testing

@Suite("SearchIndex")
struct SearchIndexTests {
  private let malbec = GrapeFixture.make(
    id: "malbec",
    names: LocalizedText(values: ["es": "Malbec"]),
    aliases: ["Côt", "Auxerrois"]
  )
  private let torrontes = GrapeFixture.make(
    id: "torrontes-riojano",
    names: LocalizedText(values: ["es": "Torrontés Riojano"]),
    color: .white
  )
  private let mendoza = RegionFixture.make(
    id: "ar-mendoza",
    level: .province,
    names: LocalizedText(values: ["es": "Mendoza"])
  )
  private let lujan = RegionFixture.make(
    id: "ar-mendoza-lujan-de-cuyo",
    level: .department,
    names: LocalizedText(values: ["es": "Luján de Cuyo"])
  )

  private var index: SearchIndex {
    SearchIndex(grapes: [malbec, torrontes], regions: [mendoza, lujan])
  }

  @Test("empty or whitespace-only query returns no results", arguments: ["", "   ", "\n"])
  func blankQuery(query: String) {
    #expect(index.search(query).isEmpty)
  }

  @Test("matching ignores case and diacritics", arguments: ["torrontes", "TORRONTÉS", "Torrontes"])
  func caseAndDiacriticInsensitive(query: String) {
    #expect(index.search(query).map(\.id) == ["grape:torrontes-riojano"])
  }

  @Test("diacritics in the query match plain names too")
  func diacriticInQuery() {
    #expect(index.search("lujan").map(\.id) == ["region:ar-mendoza-lujan-de-cuyo"])
    #expect(index.search("mendozá").map(\.id) == ["region:ar-mendoza"])
  }

  @Test("matching by alias reports the matched alias")
  func aliasMatch() throws {
    let result = try #require(index.search("cot").first)
    #expect(result == .grape(id: "malbec", name: malbec.names, color: .red, matchedAlias: "Côt"))
  }

  @Test("a name match wins over an alias match and reports no alias")
  func nameBeatsAlias() throws {
    let grape = GrapeFixture.make(
      id: "malbec",
      names: LocalizedText(values: ["es": "Malbec"]),
      aliases: ["Malbeck"]
    )
    let result = try #require(SearchIndex(grapes: [grape], regions: []).search("malb").first)
    #expect(result == .grape(id: "malbec", name: grape.names, color: .red, matchedAlias: nil))
  }

  @Test("regions carry their level")
  func regionResult() {
    #expect(
      index.search("mendoza")
        == [.region(id: "ar-mendoza", name: mendoza.names, level: .province)]
    )
  }

  @Test("prefix matches rank before word-start matches, which rank before substring matches")
  func ranking() {
    let grapes = [
      GrapeFixture.make(id: "substring", names: LocalizedText(values: ["es": "Alcaya"])),
      GrapeFixture.make(id: "word-start", names: LocalizedText(values: ["es": "Gran Caya"])),
      GrapeFixture.make(id: "prefix", names: LocalizedText(values: ["es": "Cayetana"])),
    ]
    let ids = SearchIndex(grapes: grapes, regions: []).search("cay").map(\.id)
    #expect(ids == ["grape:prefix", "grape:word-start", "grape:substring"])
  }

  @Test("results with the same rank are sorted alphabetically ignoring diacritics")
  func alphabeticalTieBreak() {
    let regions = [
      RegionFixture.make(id: "b", names: LocalizedText(values: ["es": "Valle de Uco"])),
      RegionFixture.make(id: "a", names: LocalizedText(values: ["es": "Valle Calchaquí"])),
      RegionFixture.make(id: "c", names: LocalizedText(values: ["es": "Ávalos"])),
    ]
    let ids = SearchIndex(grapes: [], regions: regions).search("val").map(\.id)
    #expect(ids == ["region:a", "region:b", "region:c"])
  }

  @Test("grapes and regions are mixed in a single ranked list")
  func mixedResults() {
    let grape = GrapeFixture.make(id: "san-x", names: LocalizedText(values: ["es": "Santa X"]))
    let region = RegionFixture.make(
      id: "ar-san-juan", names: LocalizedText(values: ["es": "San Juan"]))
    let ids = SearchIndex(grapes: [grape], regions: [region]).search("san").map(\.id)
    #expect(ids == ["region:ar-san-juan", "grape:san-x"])
  }

  @Test("surrounding whitespace in the query is ignored")
  func trimsQuery() {
    #expect(index.search("  malbec ").map(\.id) == ["grape:malbec"])
  }

  @Test("no match returns an empty list")
  func noMatch() {
    #expect(index.search("riesling").isEmpty)
  }

  @Test("isEmpty reflects whether there is anything to search")
  func isEmpty() {
    #expect(SearchIndex(grapes: [], regions: []).isEmpty)
    #expect(!index.isEmpty)
  }
}
