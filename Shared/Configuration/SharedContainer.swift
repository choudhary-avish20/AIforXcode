import Foundation

enum SharedContainer {
    
    static let appGroupID = "group.com.AvishC.AIForXcode"
    
    static var containerURL: URL {
        
        guard let url = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupID
        ) else {
            
            fatalError("Unable to locate App Group container.")
            
        }
        
        return url
    }
    static var selectionFileURL: URL {
        containerURL.appendingPathComponent("selected_code.json")
        
    }
}
