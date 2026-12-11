import DesignSystem
import Domain
import SwiftUI

struct SearchResultView: View {
  private static let nextPageSkeletonRowCount = 3

  @Bindable var presenter: SearchResultPresenter

  var body: some View {
    content
      .navigationDestination(item: $presenter.selectedRepo) { repo in
        RepoWebPage(url: repo.htmlURL)
          .navigationTitle(repo.name)
          .navigationBarTitleDisplayMode(.inline)
      }
  }

  @ViewBuilder
  private var content: some View {
    switch presenter.state {
    case .loading:
      RepoSkeletonList()
    case .loaded(let totalCountText, let repos):
      List {
        Section {
          ForEach(repos) { repo in
            Button {
              presenter.select(repo)
            } label: {
              RepoRow(repo: repo)
            }
            .task { await presenter.loadNextPageIfNeeded(currentRepo: repo) }
          }
          switch presenter.nextPageState {
          case .idle:
            EmptyView()
          case .loading:
            RepoSkeletonRows(count: Self.nextPageSkeletonRowCount, accessibilityLabel: "다음 결과를 불러오는 중")
              .modifier(SkeletonPulse())
          case .failed:
            nextPageRetryRow
          }
        } header: {
          Text(totalCountText)
            .font(DesignTokens.Font.sectionHeader)
            .foregroundStyle(DesignTokens.Color.muted)
        }
      }
      .listStyle(.plain)
    case .empty:
      StateMessageView(message: .empty)
    case .failed(let failure):
      StateMessageView(message: StateMessage(failure)) {
        Task { await presenter.retry() }
      }
    }
  }

  private var nextPageRetryRow: some View {
    StateMessageView(message: .nextPageFailed, size: .row) {
      Task { await presenter.retryNextPage() }
    }
    .listRowSeparator(.hidden)
  }
}
