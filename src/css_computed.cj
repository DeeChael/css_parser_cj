package css_parser

import std.collection.*

public struct CssComputedStyle {
    public let properties: HashMap<String, String>
    public init() { this.properties = HashMap() }
    public func get(property: String): Option<String> { return properties.get(property.toAsciiLower()) }
    public func set(property: String, value: String, important: Bool) {
        let key = property.toAsciiLower()
        if (important || properties.contains(key) == false) { properties[key] = value }
    }
}