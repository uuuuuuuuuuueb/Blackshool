import ActivityKit
import Foundation

struct SchoolActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var targetDate: Date
        var caption: String
    }
    var className: String
    var room: String
}
