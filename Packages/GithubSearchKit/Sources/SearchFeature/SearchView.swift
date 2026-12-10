import DesignSystem
import Domain
import SwiftUI

public struct SearchView<ResultView: View>: View {
  @Bindable private var presenter: SearchPresenter
  private let makeResultView: (String) -> ResultView

  public init(presenter: SearchPresenter, @ViewBuilder makeResultView: @escaping (String) -> ResultView) {
    self.presenter = presenter
    self.makeResultView = makeResultView
  }

  public var body: some View {
    NavigationStack(path: $presenter.path) {
      List {
        SearchBar(text: $presenter.query, prompt: "저장소 검색") { presenter.search() }
          .listRowSeparator(.hidden)
        if presenter.isShowingSuggestions {
          suggestionSection
        } else if !presenter.recentSearches.isEmpty {
          recentSearchSection
        }
      }
      .listStyle(.plain)
      .overlay {
        if !presenter.isShowingSuggestions && presenter.recentSearches.isEmpty {
          Text("최근 검색어가 없습니다")
            .font(.subheadline)
            .foregroundStyle(DesignTokens.Color.muted)
        }
      }
      .navigationTitle("Search")
      .navigationDestination(for: SearchRoute.self) { route in
        switch route {
        case .results(let keyword):
          makeResultView(keyword)
        }
      }
    }
    .tint(DesignTokens.Color.primary)
    .overlay {
      if presenter.isDeleteAllConfirmationPresented {
        ConfirmDialog(
          message: "최근 검색어를 모두 삭제할까요?",
          confirmTitle: "삭제",
          onCancel: { presenter.cancelDeleteAll() },
          onConfirm: { presenter.confirmDeleteAll() }
        )
      }
    }
  }

  private var suggestionSection: some View {
    ForEach(presenter.suggestions, id: \.keyword) { search in
      Button {
        presenter.select(search)
      } label: {
        HStack {
          Text(search.keyword)
            .foregroundStyle(DesignTokens.Color.ink)
          Spacer()
          Text(presenter.dateText(for: search))
            .font(.caption)
            .foregroundStyle(DesignTokens.Color.muted)
        }
      }
      .listRowSeparator(.hidden)
    }
  }

  private var recentSearchSection: some View {
    Section {
      ForEach(presenter.recentSearches, id: \.keyword) { search in
        RecentSearchRow(
          keyword: search.keyword,
          onSelect: { presenter.select(search) },
          onDelete: { presenter.delete(search) }
        )
      }
      HStack {
        Spacer()
        Button("전체삭제") { presenter.requestDeleteAll() }
          .font(.footnote)
          .foregroundStyle(DesignTokens.Color.accent)
          .buttonStyle(.borderless)
      }
      .listRowSeparator(.hidden)
    } header: {
      Text("최근 검색")
        .font(.footnote.weight(.semibold))
        .foregroundStyle(DesignTokens.Color.ink)
    }
  }
}

private struct RecentSearchRow: View {
  let keyword: String
  let onSelect: () -> Void
  let onDelete: () -> Void

  var body: some View {
    HStack(spacing: DesignTokens.Spacing.small) {
      Button(action: onSelect) {
        Text(keyword)
          .foregroundStyle(DesignTokens.Color.ink)
      }
      .buttonStyle(.borderless)
      Button(action: onDelete) {
        Image(systemName: "xmark")
          .font(.caption2.weight(.semibold))
          .foregroundStyle(DesignTokens.Color.muted)
          .padding(DesignTokens.Spacing.xSmall)
          .background(DesignTokens.Color.surface, in: Circle())
      }
      .buttonStyle(.borderless)
      .accessibilityLabel("\(keyword) 삭제")
      Spacer()
    }
    .contentShape(Rectangle())
    .onTapGesture(perform: onSelect)
    .listRowSeparator(.hidden)
  }
}
