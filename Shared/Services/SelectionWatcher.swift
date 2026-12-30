import Foundation

final class SelectionWatcher {
    private let url: URL

    init(url: URL = SharedContainer.selectionFileURL) {
        self.url = url
    }

    func clearSelection() throws {
        // Keep the watched file in place for subsequent extension writes.
        try Data().write(to: url)
    }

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
        
        if !FileManager.default.fileExists(atPath: url.path) {
            FileManager.default.createFile(atPath: url.path, contents: nil)
        }
        let fd = open(
            url.path,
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
            queue: .main
        )

        src.setEventHandler { [weak self] in
            // Read on the main queue so queued events cannot restore a cleared selection.
            guard let self, let selection = self.loadCurrentSelection() else { return }
            self.onSelectionChanged?(selection)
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
            contentsOf: url
        )
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        return try decoder.decode(
            CodeSelection.self,
            from: data
        )
    }
}
