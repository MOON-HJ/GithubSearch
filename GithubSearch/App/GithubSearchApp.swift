import SwiftUI

@main
struct GithubSearchApp: App {
  @State private var container = AppContainer()

  var body: some Scene {
    WindowGroup {
      container.makeSearchView()
    }
  }
}
