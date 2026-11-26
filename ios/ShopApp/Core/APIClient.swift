import Foundation

enum APIError: LocalizedError {
    case server(String)
    case network
    case decoding

    var errorDescription: String? {
        switch self {
        case .server(let m): return m
        case .network: return "Can't reach the server. Check your connection and try again."
        case .decoding: return "Unexpected response from the server."
        }
    }
}

/// Thin typed wrapper over URLSession. No product knowledge lives here.
struct APIClient {
    let baseURL: URL
    var session: URLSession = .shared

    func get<T: Decodable>(_ path: String, query: [String: String] = [:]) async throws -> T {
        var comps = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
        if !query.isEmpty { comps.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) } }
        return try await send(URLRequest(url: comps.url!))
    }

    func post<B: Encodable>(_ path: String, body: B) async throws {
        var req = URLRequest(url: baseURL.appendingPathComponent(path))
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(body)
        let _: EmptyResponse = try await send(req)
    }

    private struct EmptyResponse: Decodable {}
    private struct ErrorBody: Decodable { struct Inner: Decodable { let message: String }; let error: Inner }

    private func send<T: Decodable>(_ request: URLRequest) async throws -> T {
        let data: Data, response: URLResponse
        do { (data, response) = try await session.data(for: request) }
        catch let e as URLError where e.code == .cancelled { throw e }
        catch { throw APIError.network }

        guard let http = response as? HTTPURLResponse else { throw APIError.network }
        guard (200..<300).contains(http.statusCode) else {
            let msg = (try? JSONDecoder().decode(ErrorBody.self, from: data))?.error.message
            throw APIError.server(msg ?? "Something went wrong (\(http.statusCode)).")
        }
        do { return try JSONDecoder().decode(T.self, from: data) } catch { throw APIError.decoding }
    }
}
