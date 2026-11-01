import AboutFeature
import GrapesFeature
import RegionsFeature
import SearchFeature
import SwiftUI

struct RootView: View {
  let container: AppContainer

  @State private var selectedTab: AppTab = .grapes
  @State private var grapesPath = NavigationPath()
  @State private var regionsPath = NavigationPath()
  @State private var isAboutPresented = false

  var body: some View {
    TabView(selection: $selectedTab) {
      Tab(String(localized: "tab.grapes"), systemImage: "wineglass", value: .grapes) {
        NavigationStack(path: $grapesPath) {
          grapesFactory.makeRoot(onSelectGrape: pushGrape)
            .aboutButton { isAboutPresented = true }
            .navigationDestination(for: GrapesRoute.self) { route in
              switch route {
              case .list:
                grapesFactory.makeRoot(onSelectGrape: pushGrape)
              case .detail(let grapeId):
                grapesFactory.makeDetail(grapeId: grapeId, onSelectGrape: pushGrape)
              }
            }
        }
      }

      Tab(String(localized: "tab.regions"), systemImage: "map", value: .regions) {
        NavigationStack(path: $regionsPath) {
          regionsFactory.makeRoot(onSelectRegion: pushRegion)
            .aboutButton { isAboutPresented = true }
            .navigationDestination(for: RegionsRoute.self) { route in
              switch route {
              case .list:
                regionsFactory.makeRoot(onSelectRegion: pushRegion)
              case .detail(let regionId):
                regionsFactory.makeDetail(regionId: regionId, onSelectRegion: pushRegion)
              }
            }
        }
      }

      Tab(
        String(localized: "tab.search"), systemImage: "magnifyingglass", value: .search,
        role: .search
      ) {
        SearchTabStack(container: container)
      }
    }
    .sheet(isPresented: $isAboutPresented) {
      NavigationStack {
        container.makeAboutFeatureFactory().makeRoot()
      }
    }
  }

  private var grapesFactory: GrapesFeatureFactory {
    container.makeGrapesFeatureFactory(onSelectRegion: { regionId in
      selectedTab = .regions
      regionsPath.append(RegionsRoute.detail(regionId: regionId))
    })
  }

  private var regionsFactory: RegionsFeatureFactory {
    container.makeRegionsFeatureFactory(onSelectGrape: { grapeId in
      selectedTab = .grapes
      grapesPath.append(GrapesRoute.detail(grapeId: grapeId))
    })
  }

  private func pushGrape(_ grapeId: String) {
    grapesPath.append(GrapesRoute.detail(grapeId: grapeId))
  }

  private func pushRegion(_ regionId: String) {
    regionsPath.append(RegionsRoute.detail(regionId: regionId))
  }
}

/// Search keeps its own stack: results and every cross-link followed from them push here,
/// so the user never loses the query by being bounced to another tab.
private struct SearchTabStack: View {
  let container: AppContainer

  @State private var path = NavigationPath()

  var body: some View {
    NavigationStack(path: $path) {
      container.makeSearchFeatureFactory()
        .makeRoot(onSelectGrape: pushGrape, onSelectRegion: pushRegion)
        .navigationDestination(for: GrapesRoute.self) { route in
          switch route {
          case .list:
            grapesFactory.makeRoot(onSelectGrape: pushGrape)
          case .detail(let grapeId):
            grapesFactory.makeDetail(grapeId: grapeId, onSelectGrape: pushGrape)
          }
        }
        .navigationDestination(for: RegionsRoute.self) { route in
          switch route {
          case .list:
            regionsFactory.makeRoot(onSelectRegion: pushRegion)
          case .detail(let regionId):
            regionsFactory.makeDetail(regionId: regionId, onSelectRegion: pushRegion)
          }
        }
    }
  }

  private var grapesFactory: GrapesFeatureFactory {
    container.makeGrapesFeatureFactory(onSelectRegion: pushRegion)
  }

  private var regionsFactory: RegionsFeatureFactory {
    container.makeRegionsFeatureFactory(onSelectGrape: pushGrape)
  }

  private func pushGrape(_ grapeId: String) {
    path.append(GrapesRoute.detail(grapeId: grapeId))
  }

  private func pushRegion(_ regionId: String) {
    path.append(RegionsRoute.detail(regionId: regionId))
  }
}

extension View {
  /// Toolbar button that opens the About sheet, shown on the root list of each tab.
  fileprivate func aboutButton(action: @escaping () -> Void) -> some View {
    toolbar {
      ToolbarItem(placement: .topBarTrailing) {
        Button(action: action) {
          Label(String(localized: "about.open"), systemImage: "info.circle")
        }
      }
    }
  }
}

private enum AppTab: Hashable {
  case grapes
  case regions
  case search
}

#Preview {
  RootView(container: AppContainer())
}
