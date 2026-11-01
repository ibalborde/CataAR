import GrapesFeature
import RegionsFeature
import SwiftUI

struct RootView: View {
  let container: AppContainer

  @State private var selectedTab: Tab = .grapes
  @State private var grapesPath = NavigationPath()
  @State private var regionsPath = NavigationPath()

  var body: some View {
    TabView(selection: $selectedTab) {
      NavigationStack(path: $grapesPath) {
        grapesFactory.makeRoot(onSelectGrape: pushGrape)
          .navigationDestination(for: GrapesRoute.self) { route in
            switch route {
            case .list:
              grapesFactory.makeRoot(onSelectGrape: pushGrape)
            case .detail(let grapeId):
              grapesFactory.makeDetail(grapeId: grapeId, onSelectGrape: pushGrape)
            }
          }
      }
      .tabItem { Label(String(localized: "tab.grapes"), systemImage: "wineglass") }
      .tag(Tab.grapes)

      NavigationStack(path: $regionsPath) {
        regionsFactory.makeRoot(onSelectRegion: pushRegion)
          .navigationDestination(for: RegionsRoute.self) { route in
            switch route {
            case .list:
              regionsFactory.makeRoot(onSelectRegion: pushRegion)
            case .detail(let regionId):
              regionsFactory.makeDetail(regionId: regionId, onSelectRegion: pushRegion)
            }
          }
      }
      .tabItem { Label(String(localized: "tab.regions"), systemImage: "map") }
      .tag(Tab.regions)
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

private enum Tab: Hashable {
  case grapes
  case regions
}

#Preview {
  RootView(container: AppContainer())
}
