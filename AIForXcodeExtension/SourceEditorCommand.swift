import Foundation
import XcodeKit
import AppKit

final class SourceEditorCommand: NSObject, XCSourceEditorCommand {
    func perform(
        with invocation: XCSourceEditorCommandInvocation,
        completionHandler: @escaping (Error?) -> Void
    ) {
        let buffer = invocation.buffer
        guard
            let selectionRange = buffer.selections.firstObject as? XCSourceTextRange
        else {
            completionHandler(nil)
            return
        }
        let code = selectedText(
            from: buffer,
            range: selectionRange
        )
        guard !code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            completionHandler(nil)
            return
        }
        let selection = CodeSelection(
            language: "swift",
            fileName: "Current.swift",
            selectedCode: code,
            timestamp: Date(),
            projectName: nil
        )
        do {
            try SelectionPublisher.publish(selection)
            let workspace = NSWorkspace.shared
            let identifier = "com.avishC.AI-Companion"
            // Prefer the running build when several copies are registered.
            guard let url = NSRunningApplication.runningApplications(withBundleIdentifier: identifier).first?.bundleURL
                    ?? workspace.urlForApplication(withBundleIdentifier: identifier) else {
                completionHandler(NSError(domain: identifier, code: 1, userInfo: [
                    NSLocalizedDescriptionKey: "Run AI Companion once so macOS can locate it."
                ]))
                return
            }
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.activates = true
            workspace.openApplication(at: url, configuration: configuration) { _, error in
                completionHandler(error)
            }
        } catch {
            print("Failed to publish selection:", error)
            completionHandler(error)
        }
    }
    
    func replaceSelection(
        in buffer: XCSourceTextBuffer,
        range: XCSourceTextRange,
        with replacement: String
    ){
        let startLine = range.start.line
        let startColumn = range.start.column
        
        let endLine = range.end.line
        let endColumn = range.end.column

        guard
            let firstLine = buffer.lines[startLine] as? String,
            let lastLine = buffer.lines[endLine] as? String
        else {
            return
        }
        let start = firstLine.index(firstLine.startIndex,offsetBy: startColumn)
        let end = lastLine.index(lastLine.startIndex,offsetBy: endColumn)
        
        let head = String(firstLine[..<start])
        let tail = String(lastLine[end...])
        
        var replacementLines = replacement.components(separatedBy: .newlines)
        
        replacementLines[0] = head + replacementLines[0]
        replacementLines[replacementLines.count - 1] += tail
        
        print("buffer.lines.count =", buffer.lines.count)
        print("startLine =", startLine)
        print("endLine =", endLine)
        print("range length =", endLine - startLine + 1)
        
        buffer.lines.replaceObjects(
            in: NSRange(
                location: startLine,
                length: endLine - startLine + 1
            ),
            withObjectsFrom: replacementLines
        )
    }

    func selectedText(
        from buffer: XCSourceTextBuffer,
        range: XCSourceTextRange
    ) -> String {
        
        let startLine = range.start.line
        let startColumn = range.start.column
        
        let endLine = range.end.line
        let endColumn = range.end.column
        
        var result = ""
        
        if startLine == endLine {
            
            guard
                startLine < buffer.lines.count,
                let line = buffer.lines[startLine] as? String,
                startColumn >= 0,
                endColumn <= line.count,
                startColumn <= endColumn
            else {
                return ""
            }
            
            let start = line.index(line.startIndex, offsetBy: startColumn)
            let end = line.index(line.startIndex, offsetBy: endColumn)

            return String(line[start..<end])
        }
        for lineNumber in startLine...min(endLine, buffer.lines.count - 1) {
            guard let line = buffer.lines[lineNumber] as? String else {
                continue
            }
            let piece: String
            if lineNumber == startLine {
                guard startColumn <= line.count else { continue }
                let start = line.index(line.startIndex,
                                       offsetBy: startColumn)
                piece = String(line[start...])
            } else if lineNumber == endLine {
                guard endColumn <= line.count else { continue }
                
                let end = line.index(line.startIndex,
                                     offsetBy: endColumn)
                piece = String(line[..<end])
            } else {
                piece = line
            }
            result += piece
        }
        return result
    }
}


