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
    #expect(result == .grape(id: "malbec", name: malbec.names, color: .red, match: .alias("Côt")))
  }

  @Test("a name match wins over an alias match and reports no alias")
  func nameBeatsAlias() throws {
    let grape = GrapeFixture.make(
      id: "malbec",
      names: LocalizedText(values: ["es": "Malbec"]),
      aliases: ["Malbeck"]
    )
    let result = try #require(SearchIndex(grapes: [grape], regions: []).search("malb").first)
    #expect(result == .grape(id: "malbec", name: grape.names, color: .red, match: .name))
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

  // MARK: Aroma descriptors

  private static func aromaIndex(grapes: [Grape]) -> SearchIndex {
    SearchIndex(
      grapes: grapes,
      regions: [],
      descriptors: [
        DescriptorFixture.make(id: "violet", names: LocalizedText(values: ["es": "Violeta"])),
        DescriptorFixture.make(id: "blueberry", names: LocalizedText(values: ["es": "Arándano"])),
        DescriptorFixture.make(id: "blackberry", names: LocalizedText(values: ["es": "Mora"])),
        DescriptorFixture.make(
          id: "orange-blossom", names: LocalizedText(values: ["es": "Azahar"])),
      ]
    )
  }

  @Test("an aroma descriptor match returns the grapes that carry it, with the aroma kind")
  func aromaMatch() {
    let malbec = GrapeFixture.make(
      id: "malbec",
      names: LocalizedText(values: ["es": "Malbec"]),
      aromas: [Grape.AromaReference(descriptorId: "violet", kind: .primary)]
    )
    let syrah = GrapeFixture.make(
      id: "syrah",
      names: LocalizedText(values: ["es": "Syrah"]),
      aromas: [Grape.AromaReference(descriptorId: "violet", kind: .secondary)]
    )
    let merlot = GrapeFixture.make(id: "merlot", names: LocalizedText(values: ["es": "Merlot"]))
    let results = Self.aromaIndex(grapes: [syrah, merlot, malbec]).search("violeta")
    #expect(
      results == [
        .grape(
          id: "malbec", name: malbec.names, color: .red,
          match: .aroma(name: "Violeta", kind: .primary)),
        .grape(
          id: "syrah", name: syrah.names, color: .red,
          match: .aroma(name: "Violeta", kind: .secondary)),
      ]
    )
  }

  @Test(
    "aroma matching ignores case and diacritics", arguments: ["arandano", "ARÁNDANO", "azahar"])
  func aromaDiacritics(query: String) {
    let grape = GrapeFixture.make(
      id: "x",
      aromas: [
        Grape.AromaReference(descriptorId: "blueberry", kind: .primary),
        Grape.AromaReference(descriptorId: "orange-blossom", kind: .primary),
      ]
    )
    #expect(Self.aromaIndex(grapes: [grape]).search(query).map(\.id) == ["grape:x"])
  }

  @Test("a grape matching by name reports the name match, not the aroma")
  func nameBeatsAroma() throws {
    let grape = GrapeFixture.make(
      id: "x",
      names: LocalizedText(values: ["es": "Violeta Tinta"]),
      aromas: [Grape.AromaReference(descriptorId: "violet", kind: .primary)]
    )
    let result = try #require(Self.aromaIndex(grapes: [grape]).search("violeta").first)
    #expect(result == .grape(id: "x", name: grape.names, color: .red, match: .name))
  }

  @Test("name and alias matches rank before aroma matches, whatever their match quality")
  func nameMatchesFirst() {
    let byAroma = GrapeFixture.make(
      id: "by-aroma",
      names: LocalizedText(values: ["es": "Bonarda"]),
      aromas: [Grape.AromaReference(descriptorId: "blackberry", kind: .primary)]
    )
    let byNameSubstring = GrapeFixture.make(
      id: "by-name", names: LocalizedText(values: ["es": "Amorado"]))
    let ids = Self.aromaIndex(grapes: [byAroma, byNameSubstring]).search("mor").map(\.id)
    #expect(ids == ["grape:by-name", "grape:by-aroma"])
  }

  @Test("descriptors no grape carries produce no results")
  func unusedDescriptor() {
    #expect(Self.aromaIndex(grapes: [GrapeFixture.make(id: "x")]).search("violeta").isEmpty)
  }

  @Test("aroma references to unknown descriptors are ignored")
  func unknownDescriptor() {
    let grape = GrapeFixture.make(
      id: "x", aromas: [Grape.AromaReference(descriptorId: "ghost", kind: .primary)])
    #expect(Self.aromaIndex(grapes: [grape]).search("ghost").isEmpty)
  }

  @Test("isEmpty reflects whether there is anything to search")
  func isEmpty() {
    #expect(SearchIndex(grapes: [], regions: []).isEmpty)
    #expect(!index.isEmpty)
  }
}
