import Testing
@testable import SearchFeature

struct StateMessageTests {
  @Test func searchFailuresOfferRetryWithCause() {
    #expect(StateMessage(SearchResultFailure.rateLimited) == StateMessage(
      symbol: "clock", title: "요청 한도를 넘었습니다", guidance: "잠시 후 다시 시도해 주세요.", showsRetry: true
    ))
    #expect(StateMessage(SearchResultFailure.connection) == StateMessage(
      symbol: "wifi.slash", title: "인터넷에 연결되어 있지 않습니다", guidance: "연결을 확인한 뒤 다시 시도해 주세요.", showsRetry: true
    ))
    #expect(StateMessage(SearchResultFailure.general) == StateMessage(
      symbol: "exclamationmark.triangle", title: "검색 결과를 불러오지 못했습니다", guidance: "잠시 후 다시 시도해 주세요.", showsRetry: true
    ))
  }

  @Test func emptyResultSuggestsAnotherKeywordWithoutRetry() {
    #expect(StateMessage.empty == StateMessage(
      symbol: "magnifyingglass", title: "검색 결과가 없습니다", guidance: "철자를 확인하거나 다른 검색어로 검색해 보세요.", showsRetry: false
    ))
  }

  @Test func nextPageFailureIsShortWithRetry() {
    #expect(StateMessage.nextPageFailed == StateMessage(
      symbol: "exclamationmark.triangle", title: "다음 결과를 불러오지 못했습니다", guidance: nil, showsRetry: true
    ))
  }

  @Test func webFailuresShareConnectionWordingWithSearch() {
    #expect(StateMessage(RepoWebFailure.connection) == StateMessage(SearchResultFailure.connection))
    #expect(StateMessage(RepoWebFailure.general) == StateMessage(
      symbol: "exclamationmark.triangle", title: "페이지를 불러오지 못했습니다", guidance: "잠시 후 다시 시도해 주세요.", showsRetry: true
    ))
  }

  @Test func announcementReadsTitleThenGuidance() {
    #expect(StateMessage.empty.announcement == "검색 결과가 없습니다. 철자를 확인하거나 다른 검색어로 검색해 보세요.")
  }

  @Test func announcementWithoutGuidanceReadsTitleOnly() {
    #expect(StateMessage.nextPageFailed.announcement == "다음 결과를 불러오지 못했습니다")
  }
}
