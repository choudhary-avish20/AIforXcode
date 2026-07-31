import Foundation

enum SharedContainer {

    static let appGroupID = "group.com.yourname.AIForXcode"

    static var containerURL: URL {

        guard let url = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupID
        ) else {

            fatalError("Unable to locate App Group container.")

        }

        return url
    }

}
