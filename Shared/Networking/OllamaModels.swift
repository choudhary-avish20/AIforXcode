struct OllamaGenerateRequest: Encodable {
    let model: AIModel
    let prompt: String
    let stream: Bool
}
struct OllamaGenerateResponse: Decodable {
    let model: String
    let createdAt: String
    let response: String
    let done: Bool
    
    enum CodingKeys: String, CodingKey {
        case model
        case createdAt = "created_at"
        case response
        case done
    }
}
