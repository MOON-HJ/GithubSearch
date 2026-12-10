import Domain
import SwiftUI

struct RepoSkeletonRows: View {
  let count: Int
  let accessibilityLabel: String

  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var isDimmed = false

  var body: some View {
    ForEach(Self.placeholderRepos(count)) { RepoRow(repo: $0) }
      .redacted(reason: .placeholder)
      .opacity(isDimmed ? 0.4 : 1)
      .allowsHitTesting(false)
      .onAppear {
        guard !reduceMotion else { return }
        withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
          isDimmed = true
        }
      }
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(accessibilityLabel)
  }

  private static func placeholderRepos(_ count: Int) -> [GitHubRepo] {
    (0..<count).map {
      GitHubRepo(
        id: -1 - $0,
        name: "repository-name",
        ownerLogin: "owner-login",
        avatarURL: nil,
        htmlURL: URL(string: "https://github.com")!
      )
    }
  }
}
