package css_parser

public enum SelectorType { | Universal | Type | Id | Class | Attribute | PseudoClass | PseudoElement }

extend SelectorType {
    public func getName(): String {
        match (this) {
            case SelectorType.Universal => "Universal"
            case SelectorType.Type => "Type"
            case SelectorType.Id => "Id"
            case SelectorType.Class => "Class"
            case SelectorType.Attribute => "Attribute"
            case SelectorType.PseudoClass => "PseudoClass"
            case SelectorType.PseudoElement => "PseudoElement"
        }
    }
}

public enum PseudoKind { | After | Before | FirstLine | FirstLetter | Hover | Focus | Active | Custom(String) }

extend PseudoKind {
    public func getName(): String {
        match (this) {
            case PseudoKind.After => "After"
            case PseudoKind.Before => "Before"
            case PseudoKind.FirstLine => "FirstLine"
            case PseudoKind.FirstLetter => "FirstLetter"
            case PseudoKind.Hover => "Hover"
            case PseudoKind.Focus => "Focus"
            case PseudoKind.Active => "Active"
            case PseudoKind.Custom(s) => "Custom(${s})"
        }
    }
}

public enum Combinator { | None | Descendant | Child | AdjacentSibling | GeneralSibling }

extend Combinator {
    public func getName(): String {
        match (this) {
            case Combinator.None => "None"
            case Combinator.Descendant => "Descendant"
            case Combinator.Child => "Child"
            case Combinator.AdjacentSibling => "AdjacentSibling"
            case Combinator.GeneralSibling => "GeneralSibling"
        }
    }
}

public class Selector {
    public let selectorType: SelectorType
    public let combinator: Combinator
    public let value: String
    public let pseudoKind: Option<PseudoKind>

    public init(selectorType: SelectorType, combinator: Combinator, value: String, pseudoKind: Option<PseudoKind>) {
        this.selectorType = selectorType
        this.combinator = combinator
        this.value = value
        this.pseudoKind = pseudoKind
    }

    public static func id(id: String): Selector {
        return Selector(SelectorType.Id, Combinator.None, id, None)
    }

    public static func `class`(className: String): Selector {
        let value = if (className.startsWith(".")) { className } else { "." + className }
        return Selector(SelectorType.Class, Combinator.None, value, None)
    }

    public static func tag(tagName: String): Selector {
        return Selector(SelectorType.Type, Combinator.None, tagName, None)
    }

    public static func universal(): Selector {
        return Selector(SelectorType.Universal, Combinator.None, "*", None)
    }

    public static func pseudoElement(name: String): Selector {
        let lowerName = name.toAsciiLower()
        let kind = match (lowerName) {
            case "after" => PseudoKind.After
            case "before" => PseudoKind.Before
            case "first-line" => PseudoKind.FirstLine
            case "first-letter" => PseudoKind.FirstLetter
            case _ => PseudoKind.Custom(name)
        }
        return Selector(SelectorType.PseudoElement, Combinator.None, "::${name}", Some(kind))
    }

    public static func pseudoClass(name: String): Selector {
        let lowerName = name.toAsciiLower()
        let kind = match (lowerName) {
            case "hover" => PseudoKind.Hover
            case "focus" => PseudoKind.Focus
            case "active" => PseudoKind.Active
            case _ => PseudoKind.Custom(name)
        }
        return Selector(SelectorType.PseudoClass, Combinator.None, ":${name}", Some(kind))
    }
}