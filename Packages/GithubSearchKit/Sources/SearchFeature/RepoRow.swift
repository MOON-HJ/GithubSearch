import DesignSystem
import Domain
import SwiftUI

struct RepoRow: View {
  let repo: GitHubRepo

  var body: some View {
    HStack(spacing: DesignTokens.Spacing.medium) {
      RepoThumbnail(url: repo.avatarURL)
      VStack(alignment: .leading, spacing: DesignTokens.Spacing.xSmall) {
        Text(repo.name)
          .font(.body.weight(.semibold))
          .foregroundStyle(DesignTokens.Color.ink)
        Text(repo.ownerLogin)
          .font(.caption)
          .foregroundStyle(DesignTokens.Color.muted)
      }
    }
    .accessibilityElement(children: .combine)
  }
}
