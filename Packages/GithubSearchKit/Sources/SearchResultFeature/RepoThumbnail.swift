import DesignSystem
import SwiftUI

struct RepoThumbnail: View {
  let url: URL?

  var body: some View {
    AsyncImage(url: url) { image in
      image.resizable().scaledToFill()
    } placeholder: {
      DesignTokens.Color.surface
    }
    .frame(width: 36, height: 36)
    .clipShape(Circle())
    .accessibilityHidden(true)
  }
}
