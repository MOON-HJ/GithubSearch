import SwiftUI

struct RepoSkeletonList: View {
  private static let rowCount = 10

  var body: some View {
    List {
      Section {
        RepoSkeletonRows(count: Self.rowCount, accessibilityLabel: "검색 결과를 불러오는 중")
      } header: {
        Text("000,000개 저장소")
          .font(.footnote)
          .redacted(reason: .placeholder)
          .accessibilityHidden(true)
      }
    }
    .listStyle(.plain)
    .allowsHitTesting(false)
  }
}
