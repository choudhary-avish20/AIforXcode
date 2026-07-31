import Foundation

struct CodeSelection: Codable {

    let language: String

    let fileName: String

    let selectedCode: String

    let timestamp: Date
    
    let projectName: String?


}
