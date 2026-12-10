import DesignSystem
import SwiftUI
import WebKit

struct RepoWebPage: View {
  let url: URL
  @State private var progress: Double = 0
  @State private var isLoading = true

  var body: some View {
    RepoWebView(url: url, progress: $progress, isLoading: $isLoading)
      .overlay(alignment: .top) {
        if isLoading {
          ProgressView(value: progress)
            .progressViewStyle(.linear)
            .tint(DesignTokens.Color.primary)
            .accessibilityLabel("페이지를 불러오는 중")
        }
      }
      .animation(.easeOut, value: progress)
  }
}

struct RepoWebView: UIViewRepresentable {
  let url: URL
  @Binding var progress: Double
  @Binding var isLoading: Bool

  func makeCoordinator() -> Coordinator {
    Coordinator(progress: $progress, isLoading: $isLoading)
  }

  func makeUIView(context: Context) -> WKWebView {
    let webView = WKWebView()
    webView.allowsBackForwardNavigationGestures = true
    context.coordinator.observe(webView)
    webView.load(URLRequest(url: url))
    return webView
  }

  func updateUIView(_ webView: WKWebView, context: Context) {}

  @MainActor
  final class Coordinator {
    private let progress: Binding<Double>
    private let isLoading: Binding<Bool>
    private var observations: [NSKeyValueObservation] = []

    init(progress: Binding<Double>, isLoading: Binding<Bool>) {
      self.progress = progress
      self.isLoading = isLoading
    }

    func observe(_ webView: WKWebView) {
      observations = [
        webView.observe(\.estimatedProgress, options: [.new]) { [progress] webView, _ in
          MainActor.assumeIsolated { progress.wrappedValue = webView.estimatedProgress }
        },
        webView.observe(\.isLoading, options: [.new]) { [progress, isLoading] webView, _ in
          MainActor.assumeIsolated {
            if webView.isLoading {
              var transaction = Transaction()
              transaction.disablesAnimations = true
              withTransaction(transaction) { progress.wrappedValue = 0 }
            }
            isLoading.wrappedValue = webView.isLoading
          }
        },
      ]
    }
  }
}
