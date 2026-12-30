import Foundation
final class OllamaClient {
    
    private let decoder = JSONDecoder()

    func installedModels() async throws -> [String] {
        let url = URL(string: "\(AIConfiguration.host)/api/tags")!
        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 4)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return try decoder.decode(ModelList.self, from: data).localNames
    }

    func generate(prompt: String, model: String) async throws -> String {
        
        let url = URL(
            string: "\(AIConfiguration.host)/api/generate"
        )!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )
        let body = OllamaGenerateRequest(
            model: model,
            prompt: prompt,
            stream: false
        )
        
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        let ollamaResponse = try decoder.decode(
            OllamaGenerateResponse.self,
            from: data
        )
        return ollamaResponse.response
    }
}
