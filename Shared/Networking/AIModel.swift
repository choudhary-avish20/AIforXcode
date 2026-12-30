struct AIModel: Decodable {
    let name: String
    let remote_host: String?
    let capabilities: [String]?
}

struct ModelList: Decodable {
    let models: [AIModel]

    var localNames: [String] {
        models.filter {
            ($0.remote_host ?? "").isEmpty && !$0.name.hasSuffix("cloud")
                && ($0.capabilities?.contains("completion") ?? true)
        }
            .map(\.name).sorted()
    }
}
