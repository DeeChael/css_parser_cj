package css_parser

import std.collection.*

public class Declaration {
    public let property: String
    public let value: String
    public let important: Bool

    public init(property: String, value: String, important: Bool) {
        this.property = property
        this.value = value
        this.important = important
    }

    public func withProperty(property: String): Declaration {
        return Declaration(property, this.value, this.important)
    }

    public func withValue(value: String): Declaration {
        return Declaration(this.property, value, this.important)
    }

    public func withImportant(important: Bool): Declaration {
        return Declaration(this.property, this.value, important)
    }
}

public class Rule {
    public let selectors: Array<Selector>
    public let declarations: Array<Declaration>

    public init(selectors: Array<Selector>, declarations: Array<Declaration>) {
        this.selectors = selectors
        this.declarations = declarations
    }

    public func withSelectors(selectors: Array<Selector>): Rule {
        return Rule(selectors, this.declarations)
    }

    public func withDeclarations(declarations: Array<Declaration>): Rule {
        return Rule(this.selectors, declarations)
    }

    public func addDeclaration(declaration: Declaration): Rule {
        let list = ArrayList<Declaration>(this.declarations.toArray())
        list.add(declaration)
        return Rule(this.selectors, list.toArray())
    }

    public func removeDeclaration(property: String): Rule {
        let newDecls = this.declarations.filter { d => d.property.toAsciiLower() != property.toAsciiLower() }
        return Rule(this.selectors, newDecls)
    }

    public func updateDeclaration(property: String, value: String, important: Option<Bool>): Rule {
        let newDecls = this.declarations.map { d =>
            if (d.property.toAsciiLower() == property.toAsciiLower()) {
                let imp = match (important) {
                    case Some(v) => v
                    case None => d.important
                }
                Declaration(property, value, imp)
            } else {
                d
            }
        }
        return Rule(this.selectors, newDecls)
    }
}

public class CssStylesheet {
    public let rules: Array<Rule>

    public init(rules: Array<Rule>) { this.rules = rules }

    public func withRules(rules: Array<Rule>): CssStylesheet {
        return CssStylesheet(rules)
    }

    public func addRule(rule: Rule): CssStylesheet {
        let list = ArrayList<Rule>(this.rules.toArray())
        list.add(rule)
        return CssStylesheet(list.toArray())
    }

    public func removeRule(index: Int64): CssStylesheet {
        if (index < 0 || index >= this.rules.size) { return this }
        let arr = this.rules.toArray()
        let list = ArrayList<Rule>()
        var i: Int64 = 0
        while (i < arr.size) {
            if (i != index) {
                list.add(arr[i])
            }
            i += 1
        }
        return CssStylesheet(list.toArray())
    }

    public func updateRule(index: Int64, rule: Rule): CssStylesheet {
        if (index < 0 || index >= this.rules.size) { return this }
        let arr = this.rules.toArray()
        arr[index] = rule
        return CssStylesheet(arr)
    }

    public func getRules(): Array<Rule> { return this.rules }

    public func getRulesForId(id: String): Array<Rule> {
        return rules.filter { rule => 
            let matched = rule.selectors.filter { sel => 
                match (sel.selectorType) {
                    case SelectorType.Id => sel.value == id
                    case _ => false
                }
            }
            matched.size > 0
        }
    }

    public func getRulesForTag(tag: String): Array<Rule> {
        let lowerTag = tag.toAsciiLower()
        return rules.filter { rule => 
            let matched = rule.selectors.filter { sel => 
                match (sel.selectorType) {
                    case SelectorType.Type => sel.value.toAsciiLower() == lowerTag
                    case _ => false
                }
            }
            matched.size > 0
        }
    }

    public func getRulesForClass(className: String): Array<Rule> {
        let dotClassName = "." + className
        return rules.filter { rule => 
            let matched = rule.selectors.filter { sel => 
                match (sel.selectorType) {
                    case SelectorType.Class => sel.value == className || sel.value == dotClassName
                    case _ => false
                }
            }
            matched.size > 0
        }
    }

    public func getRulesForPseudoElement(pseudo: String): Array<Rule> {
        return rules.filter { rule => 
            let matched = rule.selectors.filter { sel => 
                match (sel.pseudoKind) {
                    case Some(PseudoKind.After) => pseudo.toAsciiLower() == "after"
                    case Some(PseudoKind.Before) => pseudo.toAsciiLower() == "before"
                    case Some(PseudoKind.FirstLine) => pseudo.toAsciiLower() == "first-line"
                    case Some(PseudoKind.FirstLetter) => pseudo.toAsciiLower() == "first-letter"
                    case Some(PseudoKind.Hover) => false
                    case Some(PseudoKind.Focus) => false
                    case Some(PseudoKind.Active) => false
                    case Some(PseudoKind.Custom(s)) => s.toAsciiLower() == pseudo.toAsciiLower()
                    case None => false
                }
            }
            matched.size > 0
        }
    }
}