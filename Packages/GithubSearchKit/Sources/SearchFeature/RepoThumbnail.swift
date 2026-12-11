import DesignSystem
import SwiftUI
import UIKit

struct RepoThumbnail: View {
  private struct LoadedImage {
    let url: URL
    let image: UIImage
  }

  private static let side: CGFloat = 36

  let url: URL?

  @Environment(\.imageLoader) private var loader
  @Environment(\.displayScale) private var displayScale
  @State private var loaded: LoadedImage?

  var body: some View {
    Group {
      if let image = currentImage {
        Image(uiImage: image).resizable().scaledToFill()
      } else {
        DesignTokens.Color.surface
      }
    }
    .frame(width: Self.side, height: Self.side)
    .clipShape(Circle())
    .accessibilityHidden(true)
    .task(id: url) { await load() }
  }

  private var maxPixelSize: Int {
    Int((Self.side * displayScale).rounded(.up))
  }

  private var currentImage: UIImage? {
    guard let url else { return nil }
    if let loaded, loaded.url == url {
      return loaded.image
    }
    return loader.cachedImage(for: url, maxPixelSize: maxPixelSize)
  }

  private func load() async {
    guard let url, currentImage == nil else { return }
    guard let image = try? await loader.image(for: url, maxPixelSize: maxPixelSize), !Task.isCancelled else { return }
    loaded = LoadedImage(url: url, image: image)
  }
}

extension EnvironmentValues {
  @Entry var imageLoader: any ImageLoading = ImageLoader.fallback
}

extension ImageLoader {
  static let fallback = ImageLoader()
}

public extension View {
  func imageLoader(_ loader: ImageLoader) -> some View {
    environment(\.imageLoader, loader)
  }
}
