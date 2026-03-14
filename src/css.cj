package css_parser

import std.collection.*

public class CSS {
    private var stylesheet: CssStylesheet

    public init(css: String) {
        let lexer = CssLexer(css)
        let tokens = lexer.lex()
        let parser = CssParser(tokens)
        this.stylesheet = parser.parseStylesheet(css)
    }

    public init(stylesheet: CssStylesheet) {
        this.stylesheet = stylesheet
    }

    public func getStyleById(id: String): CssComputedStyle { return computeStyleWithPriority(stylesheet.getRulesForTag(id), stylesheet.getRulesForClass(id), stylesheet.getRulesForId(id)) }
    public func getStyleByTag(tag: String): CssComputedStyle { return computeStyleWithPriority(stylesheet.getRulesForTag(tag), Array<Rule>(), Array<Rule>()) }
    public func getStyleByClass(className: String): CssComputedStyle { let cleanedClass = if (className.startsWith(".")) { className[1..] } else { className }; return computeStyleWithPriority(Array<Rule>(), stylesheet.getRulesForClass(cleanedClass), Array<Rule>()) }
    public func getAfterStyles(): CssComputedStyle { return getStyleByPseudoElement("after") }
    public func getBeforeStyles(): CssComputedStyle { return getStyleByPseudoElement("before") }
    public func getStyleByPseudoElement(pseudo: String): CssComputedStyle { return computeStyle(stylesheet.getRulesForPseudoElement(pseudo)) }

    private func computeStyleWithPriority(tagRules: Array<Rule>, classRules: Array<Rule>, idRules: Array<Rule>): CssComputedStyle {
        let style = CssComputedStyle()
        
        let tagDecls = collectDeclarations(tagRules)
        var i: Int64 = 0
        while (i < tagDecls.size) {
            style.set(tagDecls[i].property, tagDecls[i].value, tagDecls[i].important)
            i += 1
        }
        
        let classDecls = collectDeclarations(classRules)
        i = 0
        while (i < classDecls.size) {
            style.set(classDecls[i].property, classDecls[i].value, classDecls[i].important)
            i += 1
        }
        
        let idDecls = collectDeclarations(idRules)
        i = 0
        while (i < idDecls.size) {
            style.set(idDecls[i].property, idDecls[i].value, idDecls[i].important)
            i += 1
        }
        
        return style
    }

    private func collectDeclarations(rules: Array<Rule>): Array<Declaration> {
        let list = ArrayList<Declaration>()
        let arr = rules.toArray()
        var i: Int64 = 0
        while (i < arr.size) {
            let decls = arr[i].declarations.toArray()
            var j: Int64 = 0
            while (j < decls.size) {
                list.add(decls[j])
                j += 1
            }
            i += 1
        }
        return list.toArray()
    }

    public func getStylesheet(): CssStylesheet { return this.stylesheet }

    public func getRules(): Array<Rule> { return this.stylesheet.getRules() }

    public func getRuleCount(): Int64 { return this.stylesheet.rules.size }

    public func getRule(selectors: Array<Selector>): Option<Rule> {
        let rules = this.stylesheet.rules
        let arr = rules.toArray()
        var i: Int64 = 0
        while (i < arr.size) {
            let rule = arr[i]
            if (selectorsMatch(rule.selectors, selectors)) {
                return Some(rule)
            }
            i += 1
        }
        return None
    }

    public func getOrCreateRule(selectors: Array<Selector>): Rule {
        match (this.getRule(selectors)) {
            case Some(rule) => return rule
            case None =>
                let newRule = Rule(selectors, Array<Declaration>())
                this.stylesheet = this.stylesheet.addRule(newRule)
                return newRule
        }
    }

    private func selectorsMatch(ruleSelectors: Array<Selector>, targetSelectors: Array<Selector>): Bool {
        let ruleArr = ruleSelectors.toArray()
        let targetArr = targetSelectors.toArray()
        if (ruleArr.size != targetArr.size) { return false }
        var i: Int64 = 0
        while (i < ruleArr.size) {
            if (ruleArr[i].value != targetArr[i].value) { return false }
            i += 1
        }
        return true
    }

    public func getRule(index: Int64): Option<Rule> {
        if (index < 0 || index >= this.stylesheet.rules.size) { return None }
        return Some(this.stylesheet.rules[index])
    }

    public func syncRule(rule: Rule): CSS {
        let arr = this.stylesheet.rules.toArray()
        var i: Int64 = 0
        while (i < arr.size) {
            if (selectorsMatch(arr[i].selectors, rule.selectors)) {
                this.stylesheet = this.stylesheet.updateRule(i, rule)
                return this
            }
            i += 1
        }
        return this
    }

    public func addRule(selectors: Array<Selector>, declarations: Array<Declaration>): CSS {
        let rule = Rule(selectors, declarations)
        this.stylesheet = this.stylesheet.addRule(rule)
        return this
    }

    public func removeRule(index: Int64): CSS {
        this.stylesheet = this.stylesheet.removeRule(index)
        return this
    }

    public func updateRule(index: Int64, selectors: Array<Selector>, declarations: Array<Declaration>): CSS {
        let rule = Rule(selectors, declarations)
        this.stylesheet = this.stylesheet.updateRule(index, rule)
        return this
    }

    public func addDeclaration(ruleIndex: Int64, property: String, value: String, important: Bool): CSS {
        if (ruleIndex < 0 || ruleIndex >= this.stylesheet.rules.size) { return this }
        let rule = this.stylesheet.rules[ruleIndex]
        let declaration = Declaration(property, value, important)
        let newRule = rule.addDeclaration(declaration)
        this.stylesheet = this.stylesheet.updateRule(ruleIndex, newRule)
        return this
    }

    public func addDeclaration(ruleIndex: Int64, property: String, value: String): CSS {
        return this.addDeclaration(ruleIndex, property, value, false)
    }

    public func removeDeclaration(ruleIndex: Int64, property: String): CSS {
        if (ruleIndex < 0 || ruleIndex >= this.stylesheet.rules.size) { return this }
        let rule = this.stylesheet.rules[ruleIndex]
        let newRule = rule.removeDeclaration(property)
        this.stylesheet = this.stylesheet.updateRule(ruleIndex, newRule)
        return this
    }

    public func updateDeclaration(ruleIndex: Int64, property: String, value: String, important: Option<Bool>): CSS {
        if (ruleIndex < 0 || ruleIndex >= this.stylesheet.rules.size) { return this }
        let rule = this.stylesheet.rules[ruleIndex]
        let newRule = rule.updateDeclaration(property, value, important)
        this.stylesheet = this.stylesheet.updateRule(ruleIndex, newRule)
        return this
    }

    public func updateDeclaration(ruleIndex: Int64, property: String, value: String): CSS {
        return this.updateDeclaration(ruleIndex, property, value, None)
    }

    private func computeStyle(rules: Array<Rule>): CssComputedStyle {
        let style = CssComputedStyle()
        var allDecls = ArrayList<Declaration>()
        let rulesArr = rules.toArray()
        var i: Int64 = 0
        while (i < rulesArr.size) {
            let rule = rulesArr[i]
            let declsArr = rule.declarations.toArray()
            var j: Int64 = 0
            while (j < declsArr.size) {
                allDecls.add(declsArr[j])
                j += 1
            }
            i += 1
        }
        let declsArr = allDecls.toArray()
        var k: Int64 = 0
        while (k < declsArr.size) {
            let decl = declsArr[k]
            style.set(decl.property, decl.value, decl.important)
            k += 1
        }
        return style
    }
    
}