import Foundation
import SwiftData

@Model
class Category {
    var id: UUID = UUID()
    var name: String = ""
    var icon: String = "questionmark"
    var color: String = "#AEB6BF"

    init(name: String, icon: String, color: String) {
        self.id = UUID()
        self.name = name
        self.icon = icon
        self.color = color
    }
}
