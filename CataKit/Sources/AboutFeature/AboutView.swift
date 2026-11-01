import DesignSystem
import Domain
import SwiftUI

#if DEBUG
  import TestSupport
#endif

public struct AboutView: View {
  @State private var viewModel: AboutViewModel
  @Environment(\.dismiss) private var dismiss

  public init(viewModel: AboutViewModel) {
    _viewModel = State(initialValue: viewModel)
  }

  public var body: some View {
    content
      .navigationTitle(String(localized: "about.title", bundle: .module))
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button(String(localized: "about.done", bundle: .module)) { dismiss() }
        }
      }
      .task { await viewModel.load() }
  }

  @ViewBuilder
  private var content: some View {
    switch viewModel.state {
    case .loading:
      ProgressView()
    case .loaded(let about):
      AboutContentList(content: about)
    case .empty, .failed:
      ContentUnavailableView(
        String(localized: "about.error", bundle: .module),
        systemImage: "exclamationmark.triangle"
      )
    }
  }
}

private struct AboutContentList: View {
  let content: AboutContent

  var body: some View {
    List {
      Section(String(localized: "about.version", bundle: .module)) {
        LabeledContent(
          String(localized: "about.version.app", bundle: .module), value: content.appVersion)
        LabeledContent(
          String(localized: "about.version.content", bundle: .module),
          value: content.contentVersion
        )
      }
      ResponsibleDrinkingSection()
      Section {
        Text(String(localized: "about.authorship", bundle: .module))
      } header: {
        Text(String(localized: "about.authorship.title", bundle: .module))
      }
      AboutSourcesSection(sources: content.sources)
    }
  }
}

private struct ResponsibleDrinkingSection: View {
  var body: some View {
    Section {
      Label(
        String(localized: "about.responsible.moderation", bundle: .module), systemImage: "wineglass"
      )
      Label(
        String(localized: "about.responsible.minors", bundle: .module), systemImage: "18.circle")
    } header: {
      Text(String(localized: "about.responsible.title", bundle: .module))
    } footer: {
      Text(String(localized: "about.responsible.law", bundle: .module))
    }
  }
}

private struct AboutSourcesSection: View {
  let sources: [AboutSource]

  var body: some View {
    Section(String(localized: "about.sources \(sources.count)", bundle: .module)) {
      ForEach(sources) { source in
        Link(destination: source.url) {
          VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(source.title)
            Text(String(localized: "about.sources.citedBy \(source.citedBy)", bundle: .module))
              .font(.caption)
              .foregroundStyle(.secondary)
          }
        }
      }
    }
  }
}

#if DEBUG
  #Preview("Con contenido") {
    NavigationStack {
      AboutView(
        viewModel: AboutViewModel(
          appVersion: "1.0 (1)",
          manifestRepository: FakeManifestRepository(),
          grapeRepository: PreviewCatalog.grapeRepository,
          regionRepository: PreviewCatalog.regionRepository
        )
      )
    }
  }

  #Preview("Error") {
    NavigationStack {
      AboutView(
        viewModel: AboutViewModel(
          appVersion: "1.0 (1)",
          manifestRepository: FakeManifestRepository(result: .failure(.notFound(id: "manifest"))),
          grapeRepository: PreviewCatalog.grapeRepository,
          regionRepository: PreviewCatalog.regionRepository
        )
      )
    }
  }
#endif
