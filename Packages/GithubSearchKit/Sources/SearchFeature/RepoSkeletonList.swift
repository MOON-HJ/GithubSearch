import DesignSystem
import SwiftUI

struct RepoSkeletonList: View {
  private static let rowCount = 10

  var body: some View {
    List {
      Section {
        RepoSkeletonRows(count: Self.rowCount)
      } header: {
        Text("000,000개 저장소")
          .font(DesignTokens.Font.sectionHeader)
      }
    }
    .listStyle(.plain)
    .modifier(SkeletonPulse())
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("검색 결과를 불러오는 중")
  }
}
