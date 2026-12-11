import DesignSystem
import SwiftUI
import WebKit

struct RepoWebPage: View {
  @State private var progress: Double = 0
  @State private var isLoading = true
  @State private var loadState: RepoWebLoadState
  @State private var reloadRequest: RepoWebView.ReloadRequest?

  init(url: URL) {
    _loadState = State(initialValue: RepoWebLoadState(url: url))
  }

  var body: some View {
    RepoWebView(
      url: loadState.retryURL,
      progress: $progress,
      isLoading: $isLoading,
      loadState: $loadState,
      reloadRequest: reloadRequest
    )
    .overlay {
      if case .failed(let failure) = loadState.phase {
        failureView(failure)
      }
    }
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

  private func failureView(_ failure: RepoWebFailure) -> some View {
    VStack(spacing: DesignTokens.Spacing.medium) {
      Text(failure.message)
        .font(.body)
        .foregroundStyle(DesignTokens.Color.muted)
        .multilineTextAlignment(.center)
        .padding(.horizontal, DesignTokens.Spacing.large)
      Button("다시 시도") {
        if let url = loadState.retry() {
          reloadRequest = RepoWebView.ReloadRequest(url: url)
        }
      }
      .buttonStyle(.borderedProminent)
      .tint(DesignTokens.Color.primary)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(uiColor: .systemBackground))
  }
}

struct RepoWebView: UIViewRepresentable {
  struct ReloadRequest: Equatable {
    let id = UUID()
    let url: URL
  }

  let url: URL
  @Binding var progress: Double
  @Binding var isLoading: Bool
  @Binding var loadState: RepoWebLoadState
  let reloadRequest: ReloadRequest?

  func makeCoordinator() -> Coordinator {
    Coordinator(progress: $progress, isLoading: $isLoading, loadState: $loadState)
  }

  func makeUIView(context: Context) -> WKWebView {
    let webView = WKWebView()
    webView.allowsBackForwardNavigationGestures = true
    webView.navigationDelegate = context.coordinator
    context.coordinator.observe(webView)
    webView.load(URLRequest(url: url))
    return webView
  }

  func updateUIView(_ webView: WKWebView, context: Context) {
    guard let reloadRequest, reloadRequest != context.coordinator.lastReloadRequest else { return }
    context.coordinator.lastReloadRequest = reloadRequest
    webView.load(URLRequest(url: reloadRequest.url))
  }

  @MainActor
  final class Coordinator: NSObject, WKNavigationDelegate {
    var lastReloadRequest: ReloadRequest?
    private let progress: Binding<Double>
    private let isLoading: Binding<Bool>
    private let loadState: Binding<RepoWebLoadState>
    private var observations: [NSKeyValueObservation] = []

    init(progress: Binding<Double>, isLoading: Binding<Bool>, loadState: Binding<RepoWebLoadState>) {
      self.progress = progress
      self.isLoading = isLoading
      self.loadState = loadState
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

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
      loadState.wrappedValue.start()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
      loadState.wrappedValue.finish()
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: any Error) {
      loadState.wrappedValue.fail(error)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: any Error) {
      loadState.wrappedValue.fail(error)
    }
  }
}

private extension RepoWebFailure {
  var message: String {
    switch self {
    case .connection: "인터넷 연결을 확인한 뒤\n다시 시도해 주세요."
    case .general: "페이지를 불러오지 못했습니다."
    }
  }
}
