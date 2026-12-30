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

    @MainActor
    func generate(prompt: String, model: String, onUpdate: (String) -> Void) async throws -> String {
        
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
            stream: true
        )
        
        request.httpBody = try JSONEncoder().encode(body)
        
        let (bytes, response) = try await URLSession.shared.bytes(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        let transfer = bytes.task
        return try await withTaskCancellationHandler {
            var answer = ""
            for try await line in bytes.lines {
                try Task.checkCancellation()
                guard !line.isEmpty else { continue }
                let chunk = try decoder.decode(OllamaGenerateResponse.self, from: Data(line.utf8))
                if !chunk.response.isEmpty {
                    answer += chunk.response
                    onUpdate(answer)
                }
                if chunk.done {
                    guard !answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                        throw URLError(.zeroByteResource)
                    }
                    return answer
                }
            }
            throw URLError(.networkConnectionLost)
        } onCancel: {
            transfer.cancel()
        }
    }
}
