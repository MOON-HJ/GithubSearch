import DesignSystem
import Domain
import SwiftUI

public struct SearchView: View {
  @Bindable private var presenter: SearchPresenter

  public init(presenter: SearchPresenter) {
    self.presenter = presenter
  }

  public var body: some View {
    NavigationStack {
      VStack(spacing: 0) {
        SearchBar(
          text: $presenter.query,
          isFocused: $presenter.isFocused,
          prompt: "저장소 검색",
          onCancel: { presenter.cancel() },
          onSubmit: { Task { await presenter.search() } }
        )
        .padding(.horizontal)
        .padding(.vertical, DesignTokens.Spacing.small)
        content
      }
      .navigationTitle("Search")
    }
    .tint(DesignTokens.Color.primary)
    .alert("최근 검색어를 모두 삭제할까요?", isPresented: $presenter.isDeleteAllConfirmationPresented) {
      Button("취소", role: .cancel) { presenter.cancelDeleteAll() }
      Button("삭제", role: .destructive) { presenter.confirmDeleteAll() }
    }
  }

  @ViewBuilder
  private var content: some View {
    switch presenter.content {
    case .results:
      SearchResultView(presenter: presenter.results)
    case .suggestions:
      List { suggestionSection }
        .listStyle(.plain)
    case .recentSearches:
      List {
        if !presenter.recentSearches.isEmpty {
          recentSearchSection
        }
      }
      .listStyle(.plain)
      .overlay {
        if presenter.recentSearches.isEmpty {
          Text("최근 검색어가 없습니다")
            .font(.subheadline)
            .foregroundStyle(DesignTokens.Color.muted)
        }
      }
    }
  }

  private var suggestionSection: some View {
    ForEach(presenter.suggestions, id: \.keyword) { search in
      Button {
        Task { await presenter.select(search) }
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
          onSelect: { Task { await presenter.select(search) } },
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
