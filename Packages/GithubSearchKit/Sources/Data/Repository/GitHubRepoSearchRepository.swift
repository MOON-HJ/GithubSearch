import Foundation
import Domain

public final class GitHubRepoSearchRepository: RepoSearchRepository {
  private static let endpoint = "https://api.github.com/search/repositories"
  private static let rateLimitStatusCodes: Set<Int> = [403, 429]
  // URLComponents는 "+"를 인코딩하지 않아 서버가 공백으로 읽으므로 직접 인코딩함.
  private static let queryValueAllowed = CharacterSet.urlQueryAllowed.subtracting(CharacterSet(charactersIn: "+&=?#"))

  private let session: URLSession

  public init(session: URLSession = .shared) {
    self.session = session
  }

  public func search(_ keyword: String, page: Int) async throws(RepoSearchError) -> RepoSearchPage {
    let data: Data
    let response: URLResponse
    do {
      (data, response) = try await session.data(for: makeRequest(keyword: keyword, page: page))
    } catch is CancellationError {
      throw .cancelled
    } catch let error as URLError where error.code == .cancelled {
      throw .cancelled
    } catch {
      throw .network
    }

    guard let statusCode = (response as? HTTPURLResponse)?.statusCode else { throw .network }
    if Self.rateLimitStatusCodes.contains(statusCode) { throw .rateLimited }
    guard (200..<300).contains(statusCode) else { throw .network }

    do {
      let decoder = JSONDecoder()
      decoder.keyDecodingStrategy = .convertFromSnakeCase
      return try decoder.decode(RepoSearchResponseDTO.self, from: data).toEntity()
    } catch {
      throw .decoding
    }
  }

  private func makeRequest(keyword: String, page: Int) -> URLRequest {
    let query = keyword.addingPercentEncoding(withAllowedCharacters: Self.queryValueAllowed) ?? ""
    var request = URLRequest(url: URL(string: "\(Self.endpoint)?q=\(query)&page=\(page)")!)
    request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
    return request
  }
}
