import DesignSystem
import Domain
import SwiftUI

struct RepoSkeletonList: View {
  private static let rowCount = 10
  private static let placeholderRepos = (0..<rowCount).map {
    GitHubRepo(
      id: $0,
      name: "repository-name",
      ownerLogin: "owner-login",
      avatarURL: nil,
      htmlURL: URL(string: "https://github.com")!
    )
  }

  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var isDimmed = false

  var body: some View {
    List {
      Section {
        ForEach(Self.placeholderRepos) { RepoRow(repo: $0) }
      } header: {
        Text("000,000개 저장소")
          .font(.footnote)
      }
    }
    .listStyle(.plain)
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
    .accessibilityLabel("검색 결과를 불러오는 중")
  }
}
