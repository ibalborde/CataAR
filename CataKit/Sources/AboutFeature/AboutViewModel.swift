import DesignSystem
import Domain
import Foundation
import Observation

@MainActor
@Observable
public final class AboutViewModel {
  public private(set) var state: ViewState<AboutContent> = .loading

  private let appVersion: String
  private let manifestRepository: ManifestRepository
  private let grapeRepository: GrapeRepository
  private let regionRepository: RegionRepository

  public init(
    appVersion: String,
    manifestRepository: ManifestRepository,
    grapeRepository: GrapeRepository,
    regionRepository: RegionRepository
  ) {
    self.appVersion = appVersion
    self.manifestRepository = manifestRepository
    self.grapeRepository = grapeRepository
    self.regionRepository = regionRepository
  }

  public func load() async {
    state = .loading
    do {
      async let manifestTask = manifestRepository.manifest()
      async let grapesTask = grapeRepository.allGrapes()
      async let regionsTask = regionRepository.allRegions()
      let (manifest, grapes, regions) = try await (manifestTask, grapesTask, regionsTask)

      let sourcesPerSheet = grapes.map(\.sources) + regions.map(\.sources)
      state = .loaded(
        AboutContent(
          appVersion: appVersion,
          contentVersion: manifest.contentVersion,
          sources: Self.mergeSources(sourcesPerSheet)
        )
      )
    } catch {
      state = .failed(error)
    }
  }

  /// Deduplicates by URL (first title wins) and counts each sheet at most once per source.
  private static func mergeSources(_ sourcesPerSheet: [[Source]]) -> [AboutSource] {
    var titles: [URL: String] = [:]
    var counts: [URL: Int] = [:]
    for sheetSources in sourcesPerSheet {
      for url in Set(sheetSources.map(\.url)) {
        counts[url, default: 0] += 1
      }
      for source in sheetSources where titles[source.url] == nil {
        titles[source.url] = source.title
      }
    }
    return
      titles
      .map { url, title in AboutSource(title: title, url: url, citedBy: counts[url] ?? 0) }
      .sorted { lhs, rhs in
        lhs.title.compare(
          rhs.title,
          options: [.caseInsensitive, .diacriticInsensitive],
          locale: Locale(identifier: "es")
        ) == .orderedAscending
      }
  }
}
