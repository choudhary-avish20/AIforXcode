import Foundation

final class SelectionWatcher {
    deinit { source?.cancel() }
    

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
        let fd = open(
            SharedContainer.selectionFileURL.path,
            O_EVTONLY
        )

        guard fd != -1 else {
            print("SelectionWatcher: file not found.")
            return
        }
        fileDescriptor = fd

        let src = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: fd,
            eventMask: [.write, .extend, .delete],
            queue: .global()
        )

        src.setEventHandler { [weak self] in
            guard let self else { return }
            do {
                let selection = try self.loadSelection()
                Task { @MainActor in
                    self.onSelectionChanged?(selection)
                }
            } catch {
                print("SelectionWatcher read error:", error)
            }
        }

        src.setCancelHandler {
            close(fd)
        }

        self.source = src
        src.resume()
    }

    func stop() {
        if let s = source {
            s.cancel()
            source = nil
            fileDescriptor = -1
        } else if fileDescriptor != -1 {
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
