import Domain

/// Small, internally consistent content graph for SwiftUI previews: every grape, region and
/// descriptor reference resolves, so cross-links work while navigating a preview.
/// Text is placeholder on purpose; it is not real viticultural content.
public enum PreviewCatalog {
  public static let grapes: [Grape] = [
    GrapeFixture.make(
      id: "malbec",
      names: text("Malbec"),
      aliases: ["Côt", "Auxerrois"],
      aromas: [
        Grape.AromaReference(descriptorId: "plum", kind: .primary),
        Grape.AromaReference(descriptorId: "violet", kind: .primary),
        Grape.AromaReference(descriptorId: "vanilla", kind: .secondary),
      ],
      blindTastingKeys: [text("Clave de ejemplo 1."), text("Clave de ejemplo 2.")],
      confusedWith: [
        Grape.ConfusedWithReference(grapeId: "bonarda", howToTell: text("Diferencia de ejemplo."))
      ],
      regionalExpressions: [
        Grape.RegionalExpression(
          regionId: "ar-mendoza-lujan-de-cuyo",
          notes: text("Expresión regional de ejemplo.")
        )
      ]
    ),
    GrapeFixture.make(
      id: "bonarda",
      names: text("Bonarda"),
      aromas: [Grape.AromaReference(descriptorId: "plum", kind: .primary)],
      confusedWith: [
        Grape.ConfusedWithReference(grapeId: "malbec", howToTell: text("Diferencia de ejemplo."))
      ]
    ),
    GrapeFixture.make(
      id: "torrontes-riojano",
      names: text("Torrontés Riojano"),
      color: .white
    ),
  ]

  public static let regions: [Region] = [
    RegionFixture.make(
      id: "ar",
      level: .country,
      names: text("Argentina"),
      altitudeMeters: nil,
      coordinates: nil
    ),
    RegionFixture.make(
      id: "ar-mendoza",
      parentId: "ar",
      level: .province,
      names: text("Mendoza"),
      keyGrapeIds: ["malbec", "bonarda"]
    ),
    RegionFixture.make(
      id: "ar-mendoza-lujan-de-cuyo",
      parentId: "ar-mendoza",
      level: .department,
      names: text("Luján de Cuyo"),
      keyGrapeIds: ["malbec"],
      protectedDesignations: [
        Region.ProtectedDesignation(
          kind: .doc,
          name: text("DOC de ejemplo"),
          rules: text("Reglas de ejemplo.")
        )
      ]
    ),
  ]

  public static let descriptors: [Descriptor] = [
    DescriptorFixture.make(id: "plum", names: text("Ciruela"), family: .blackFruit),
    DescriptorFixture.make(id: "violet", names: text("Violeta"), family: .floral),
    DescriptorFixture.make(id: "vanilla", names: text("Vainilla"), family: .aging),
  ]

  public static var grapeRepository: FakeGrapeRepository {
    FakeGrapeRepository(result: .success(grapes))
  }

  public static var regionRepository: FakeRegionRepository {
    FakeRegionRepository(result: .success(regions))
  }

  public static var descriptorRepository: FakeDescriptorRepository {
    FakeDescriptorRepository(result: .success(descriptors))
  }

  private static func text(_ es: String) -> LocalizedText {
    LocalizedText(values: ["es": es])
  }
}
