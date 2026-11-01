import Domain
import Foundation
import TestSupport
import Testing

@testable import AboutFeature

@Suite("AboutViewModel")
@MainActor
struct AboutViewModelTests {
  private static func source(_ title: String, _ url: String) -> Source {
    Source(title: title, url: URL(string: url)!, accessed: "2026-10-01")
  }

  private let inv = source("INV — Informe", "https://inv.gob.ar/informe")
  private let wofa = source("Wines of Argentina", "https://winesofargentina.org")
  private let ley = source("Ley 25.163", "https://argentina.gob.ar/ley-25163")

  private func makeViewModel(
    manifest: Result<ContentManifest, ContentError> = .success(
      ContentManifest(schemaVersion: 1, contentVersion: "2026.10.1", defaultLocale: "es")
    ),
    grapes: Result<[Grape], ContentError> = .success([]),
    regions: Result<[Region], ContentError> = .success([])
  ) -> AboutViewModel {
    AboutViewModel(
      appVersion: "1.0 (7)",
      manifestRepository: FakeManifestRepository(result: manifest),
      grapeRepository: FakeGrapeRepository(result: grapes),
      regionRepository: FakeRegionRepository(result: regions)
    )
  }

  @Test("starts in loading state")
  func startsLoading() {
    guard case .loading = makeViewModel().state else {
      Issue.record("expected .loading")
      return
    }
  }

  @Test("load() exposes app and content versions")
  func loadExposesVersions() async throws {
    let viewModel = makeViewModel()
    await viewModel.load()
    guard case .loaded(let content) = viewModel.state else {
      Issue.record("expected .loaded, got \(viewModel.state)")
      return
    }
    #expect(content.appVersion == "1.0 (7)")
    #expect(content.contentVersion == "2026.10.1")
  }

  @Test("load() merges sources from grapes and regions, deduplicated by URL and sorted by title")
  func loadDeduplicatesSources() async throws {
    let viewModel = makeViewModel(
      grapes: .success([
        GrapeFixture.make(id: "malbec", sources: [wofa, inv]),
        GrapeFixture.make(id: "bonarda", sources: [inv]),
      ]),
      regions: .success([RegionFixture.make(id: "ar", sources: [ley, inv])])
    )
    await viewModel.load()
    guard case .loaded(let content) = viewModel.state else {
      Issue.record("expected .loaded, got \(viewModel.state)")
      return
    }
    #expect(content.sources.map(\.title) == ["INV — Informe", "Ley 25.163", "Wines of Argentina"])
    #expect(content.sources.map(\.citedBy) == [3, 1, 1])
  }

  @Test("the same source cited twice by one sheet counts once for that sheet")
  func duplicateWithinSheetCountsOnce() async throws {
    let viewModel = makeViewModel(
      grapes: .success([GrapeFixture.make(id: "malbec", sources: [inv, inv])])
    )
    await viewModel.load()
    guard case .loaded(let content) = viewModel.state else {
      Issue.record("expected .loaded, got \(viewModel.state)")
      return
    }
    #expect(content.sources.map(\.citedBy) == [1])
  }

  @Test(
    "load() fails if any repository fails",
    arguments: [
      ("manifest", true, false, false),
      ("grapes", false, true, false),
      ("regions", false, false, true),
    ]
  )
  func loadFails(name: String, manifestFails: Bool, grapesFail: Bool, regionsFail: Bool) async {
    let viewModel = makeViewModel(
      manifest: manifestFails
        ? .failure(.notFound(id: name))
        : .success(ContentManifest(schemaVersion: 1, contentVersion: "x", defaultLocale: "es")),
      grapes: grapesFail ? .failure(.notFound(id: name)) : .success([]),
      regions: regionsFail ? .failure(.notFound(id: name)) : .success([])
    )
    await viewModel.load()
    guard case .failed = viewModel.state else {
      Issue.record("expected .failed for \(name), got \(viewModel.state)")
      return
    }
  }
}
