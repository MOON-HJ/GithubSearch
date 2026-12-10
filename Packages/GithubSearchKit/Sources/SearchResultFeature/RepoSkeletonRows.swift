import Domain
import SwiftUI

struct RepoSkeletonRows: View {
  let count: Int

  var body: some View {
    ForEach(Self.placeholderRepos(count)) { RepoRow(repo: $0) }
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
