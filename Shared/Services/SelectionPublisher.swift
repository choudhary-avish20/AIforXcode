import Foundation

enum SelectionPublisher {

//    private static var fileURL: URL {
//
//        SharedContainer.containerURL
//            .appendingPathComponent("selected_code.json")
//
//    }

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
