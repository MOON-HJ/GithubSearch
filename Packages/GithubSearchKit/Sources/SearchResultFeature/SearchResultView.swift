import DesignSystem
import Domain
import SwiftUI

public struct SearchResultView: View {
  private static let nextPageSkeletonRowCount = 3

  @State private var presenter: SearchResultPresenter

  public init(presenter: @autoclosure () -> SearchResultPresenter) {
    _presenter = State(wrappedValue: presenter())
  }

  public var body: some View {
    content
      .navigationTitle(presenter.keyword)
      .navigationBarTitleDisplayMode(.inline)
      .task { await presenter.load() }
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
            .font(.footnote)
            .foregroundStyle(DesignTokens.Color.muted)
        }
      }
      .listStyle(.plain)
    case .empty:
      message("검색 결과가 없습니다")
    case .failed(let failure):
      VStack(spacing: DesignTokens.Spacing.medium) {
        message(failure.message)
        Button("다시 시도") {
          Task { await presenter.retry() }
        }
        .buttonStyle(.borderedProminent)
        .tint(DesignTokens.Color.primary)
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
  }

  private var nextPageRetryRow: some View {
    VStack(spacing: DesignTokens.Spacing.small) {
      Text("다음 결과를 불러오지 못했습니다.")
        .font(.footnote)
        .foregroundStyle(DesignTokens.Color.muted)
      Button("다시 시도") {
        Task { await presenter.retryNextPage() }
      }
      .buttonStyle(.bordered)
      .tint(DesignTokens.Color.primary)
    }
    .frame(maxWidth: .infinity)
    .padding(.vertical, DesignTokens.Spacing.medium)
    .listRowSeparator(.hidden)
  }

  private func message(_ text: String) -> some View {
    Text(text)
      .font(.body)
      .foregroundStyle(DesignTokens.Color.muted)
      .multilineTextAlignment(.center)
      .padding(.horizontal, DesignTokens.Spacing.large)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

private extension SearchResultFailure {
  var message: String {
    switch self {
    case .rateLimited: "요청 한도를 넘었습니다.\n잠시 후 다시 시도해 주세요."
    case .general: "검색 결과를 불러오지 못했습니다."
    }
  }
}
