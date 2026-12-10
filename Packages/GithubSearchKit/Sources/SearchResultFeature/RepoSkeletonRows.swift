import Domain
import SwiftUI

struct RepoSkeletonRows: View {
  let count: Int
  var accessibilityLabel: String?

  var body: some View {
    ForEach(Array(Self.placeholderRepos(count).enumerated()), id: \.element.id) { index, repo in
      if let accessibilityLabel {
        RepoRow(repo: repo)
          .accessibilityElement(children: .ignore)
          .accessibilityLabel(accessibilityLabel)
          .accessibilityHidden(index > 0)
      } else {
        RepoRow(repo: repo)
      }
    }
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
