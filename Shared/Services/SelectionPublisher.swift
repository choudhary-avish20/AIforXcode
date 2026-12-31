import Foundation

enum SelectionPublisher {

    static func publish(
        _ selection: CodeSelection
    ) throws {

        let encoder = JSONEncoder()

        encoder.outputFormatting = [.prettyPrinted]

        encoder.dateEncodingStrategy = .iso8601

        let data = try encoder.encode(selection)

        try data.write(
            to: SharedContainer.selectionFileURL
        )
    }

}
