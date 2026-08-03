import Foundation

final class SelectionWatcher {
    

    var onSelectionChanged: ((CodeSelection) -> Void)?

    private var fileDescriptor: CInt = -1
    private var source: DispatchSourceFileSystemObject?

    func loadCurrentSelection() -> CodeSelection? {

        do {
            return try loadSelection()
        } catch {
            return nil
        }

    }
    
    func start() {
        stop()
        
        let url = SharedContainer.selectionFileURL

        if !FileManager.default.fileExists(atPath: url.path) {

            let emptySelection = CodeSelection(
                language: "swift",
                fileName: "",
                selectedCode: "",
                timestamp: Date(),
                projectName: nil
            )

            try? SelectionPublisher.publish(emptySelection)
        }
        fileDescriptor = open(
            SharedContainer.selectionFileURL.path,
            O_EVTONLY
        )

        guard fileDescriptor != -1 else {
            print("SelectionWatcher: file not found.")
            return
        }
        source = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: fileDescriptor,
            eventMask: .write,
            queue: .global()
        )
        source?.setEventHandler { [weak self] in

            guard let self else { return }

            do {

                let selection = try self.loadSelection()

                Task { @MainActor in
                    self.onSelectionChanged?(selection)
                }

            } catch {

                print("SelectionWatcher:", error)
            }

        }

        source?.resume()

    }

    func stop() {

        source?.cancel()
        source = nil

        if fileDescriptor != -1 {

            close(fileDescriptor)
            fileDescriptor = -1
        }
    }
    private func loadSelection() throws -> CodeSelection {
        let data = try Data(
            contentsOf: SharedContainer.selectionFileURL
        )
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        return try decoder.decode(
            CodeSelection.self,
            from: data
        )
    }
}
