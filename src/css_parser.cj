package css_parser

import std.collection.*

public class CssParserBuilder {

    private var keepComments: Bool = false

    public init() {}

    public func preserveComments(keep: Bool): CssParserBuilder {
        this.keepComments = keep
        return this
    }

    public func build(): CssParser {
        return CssParser(Array<Token>(), keepComments)
    }

}

public class CssParser {
    private var tokens: Array<Token>
    private var position: Int64 = 0
    private let preserveComments: Bool

    public init(tokens: Array<Token>) {
        this.tokens = tokens
        this.preserveComments = false
    }

    public init(tokens: Array<Token>, preserveComments: Bool) {
        this.tokens = tokens
        this.preserveComments = preserveComments
    }

    public static func default(): CssParser {
        return CssParser(Array<Token>(), false)
    }

    public static func builder(): CssParserBuilder {
        return CssParserBuilder()
    }

    public func parse(input: String): CSS {
        let lexer = CssLexer(input)
        let tokens = lexer.lex()
        this.tokens = tokens
        this.position = 0
        let stylesheet = parseRules(Array<Rule>())
        return CSS(stylesheet)
    }

    public func parseStylesheet(input: String): CssStylesheet {
        let lexer = CssLexer(input)
        let tokens = lexer.lex()
        this.tokens = tokens
        this.position = 0
        return parseRules(Array<Rule>())
    }

    private func parseRules(rules: Array<Rule>): CssStylesheet {
        if (position >= tokens.size) { 
            return CssStylesheet(rules) 
        }
        let t = currentToken()
        if (t.tokenType == TokenType.Eof) { return CssStylesheet(rules) }
        if (t.tokenType == TokenType.At) {
            let rule = parseAtRule()
            match (rule) { 
                case Some(r) => 
                    let ruleList = ArrayList<Rule>(rules.clone())
                    ruleList.add(r)
                    return parseRules(ruleList.toArray()); 
                case None => 
                    position += 1
                    return parseRules(rules) 
            }
        }
        if (isSelectorStart(t)) {
            let rule = parseRule()
            match (rule) { 
                case Some(r) => 
                    let ruleList = ArrayList<Rule>(rules.clone())
                    ruleList.add(r)
                    return parseRules(ruleList.toArray()); 
                case None => 
                    position += 1
                    return parseRules(rules) 
            }
        }
        position += 1
        return parseRules(rules)
    }

    private func currentToken(): Token { if (position >= tokens.size) { return Token(TokenType.Eof, "", 0, 0) }; return tokens[position] }
    private func isSelectorStart(t: Token): Bool { match (t.tokenType) { case TokenType.Identifier => true; case TokenType.Asterisk => true; case TokenType.Hash => true; case TokenType.Dot => true; case TokenType.LeftBracket => true; case TokenType.LeftParen => true; case TokenType.Colon => true; case _ => false } }

    private func parseRule(): Option<Rule> {
        let selectors = parseSelectors()
        if (selectors.size == 0) { return None }
        if (currentToken().tokenType != TokenType.LeftBrace) { return None }
        position += 1
        let declarations = parseDeclarations(Array<Declaration>())
        if (currentToken().tokenType != TokenType.RightBrace) { return None }
        position += 1
        return Some(Rule(selectors, declarations))
    }

    private func parseAtRule(): Option<Rule> {
        position += 1
        var name = ""
        while (position < tokens.size) {
            let t = currentToken()
            if (t.tokenType == TokenType.LeftBrace || t.tokenType == TokenType.Semicolon || t.tokenType == TokenType.Whitespace) { break }
            name += t.value
            position += 1
        }
        if (currentToken().tokenType == TokenType.Semicolon) { position += 1; return None }
        if (currentToken().tokenType != TokenType.LeftBrace) { return None }
        position += 1
        let declarations = parseDeclarations(Array<Declaration>())
        if (currentToken().tokenType != TokenType.RightBrace) { return None }
        position += 1
        let sel = Selector(SelectorType.Type, Combinator.None, "@${name}", None)
        return Some(Rule([sel], declarations))
    }

    private func parseDeclarations(decls: Array<Declaration>): Array<Declaration> {
        if (position >= tokens.size) { return decls }
        let t = currentToken()
        if (t.tokenType == TokenType.RightBrace) { return decls }
        if (t.tokenType == TokenType.Identifier) {
            let declaration = parseDeclaration()
            match (declaration) { 
                case Some(d) => 
                    let declList = ArrayList<Declaration>(decls.clone())
                    declList.add(d)
                    return parseDeclarations(declList.toArray()); 
                case None => 
                    return parseDeclarations(decls) 
                }
        }
        position += 1
        return parseDeclarations(decls)
    }

    private func parseDeclaration(): Option<Declaration> {
        let t = currentToken()
        if (t.tokenType != TokenType.Identifier) { return None }
        let property = t.value
        position += 1
        if (currentToken().tokenType != TokenType.Colon) { return None }
        position += 1
        let value = parsePropertyValue()
        var important = false
        if (currentToken().tokenType == TokenType.Identifier && currentToken().value.toAsciiLower() == "important") { important = true; position += 1 }
        if (currentToken().tokenType == TokenType.Semicolon) { position += 1 }
        return Some(Declaration(property, value, important))
    }

    private func parsePropertyValue(): String {
        var value = ""
        var depth = 0
        while (position < tokens.size) {
            let t = currentToken()
            if (t.tokenType == TokenType.Semicolon && depth == 0) { break }
            if (t.tokenType == TokenType.RightBrace && depth == 0) { break }
            if (t.tokenType == TokenType.LeftParen) { depth += 1 } else if (t.tokenType == TokenType.RightParen) { depth -= 1 }
            value += t.value
            position += 1
        }
        return value.trimAscii()
    }

    private func parseSelectors(): Array<Selector> { return parseSelectorList(Array<Selector>(), Combinator.None) }

    private func parseSelectorList(selectors: Array<Selector>, combinator: Combinator): Array<Selector> {
        if (position >= tokens.size) { return selectors }
        let t = currentToken()
        if (t.tokenType == TokenType.LeftBrace) { return selectors }
        if (t.tokenType == TokenType.Comma) { position += 1; return parseSelectorList(selectors, Combinator.None) }
        if (t.tokenType == TokenType.GreaterThan) { position += 1; return parseSelectorList(selectors, Combinator.Child) }
        if (t.tokenType == TokenType.Plus) { position += 1; return parseSelectorList(selectors, Combinator.AdjacentSibling) }
        if (t.tokenType == TokenType.Tilde) { position += 1; return parseSelectorList(selectors, Combinator.GeneralSibling) }
        if (t.tokenType == TokenType.Whitespace) {
            let next = peekNext()
            if (next.tokenType == TokenType.GreaterThan || next.tokenType == TokenType.Plus || next.tokenType == TokenType.Tilde) { position += 1; return parseSelectorList(selectors, Combinator.Descendant) }
            if (next.tokenType == TokenType.LeftBrace) { return selectors }
            position += 1
            return parseSelectorList(selectors, Combinator.Descendant)
        }
        let selector = parseSingleSelector(combinator)
        match (selector) { 
            case Some(s) => 
                let selectorList = ArrayList<Selector>(selectors.clone())
                selectorList.add(s)
                return parseSelectorList(selectorList.toArray(), Combinator.None); 
            case None => 
                return selectors }
    }

    private func peekNext(): Token { if (position + 1 >= tokens.size) { return Token(TokenType.Eof, "", 0, 0) }; return tokens[position + 1] }

    private func parseSingleSelector(combinator: Combinator): Option<Selector> {
        let t = currentToken()
        if (t.tokenType == TokenType.Asterisk) { position += 1; return Some(Selector(SelectorType.Universal, combinator, "*", None)) }
        if (t.tokenType == TokenType.Hash) { 
            position += 1
            if (t.value.size > 1) {
                let value = t.value[1..]
                return Some(Selector(SelectorType.Id, combinator, value, None))
            }
            let t2 = currentToken()
            if (t2.tokenType == TokenType.Identifier) { position += 1; return Some(Selector(SelectorType.Id, combinator, t2.value, None)) }
            return Some(Selector(SelectorType.Id, combinator, "", None))
        }
        if (t.tokenType == TokenType.Dot) {
            position += 1
            if (t.value.size > 1) {
                return Some(Selector(SelectorType.Class, combinator, t.value, None))
            }
            let t2 = currentToken()
            if (t2.tokenType == TokenType.Identifier) { position += 1; let value = "." + t2.value; return Some(Selector(SelectorType.Class, combinator, value, None)) }
            return Some(Selector(SelectorType.Class, combinator, ".", None))
        }
        if (t.tokenType == TokenType.Colon) { return parsePseudoSelector(combinator) }
        if (t.tokenType == TokenType.Identifier) {
            position += 1
            if (currentToken().tokenType == TokenType.Colon) { return parsePseudoSelectorWithPrefix(combinator, t.value) }
            return Some(Selector(SelectorType.Type, combinator, t.value, None))
        }
        return None
    }

    private func parsePseudoSelector(combinator: Combinator): Option<Selector> {
        position += 1
        let t = currentToken()
        if (t.tokenType == TokenType.Colon) {
            position += 1
            let t2 = currentToken()
            if (t2.tokenType == TokenType.Identifier) {
                position += 1
                let pseudoName = t2.value.toAsciiLower()
                if (pseudoName == "after" || pseudoName == "before" || pseudoName == "first-line" || pseudoName == "first-letter") {
                    let kind = match (pseudoName) { case "after" => PseudoKind.After; case "before" => PseudoKind.Before; case "first-line" => PseudoKind.FirstLine; case "first-letter" => PseudoKind.FirstLetter; case _ => PseudoKind.Custom(pseudoName) }
                    return Some(Selector(SelectorType.PseudoElement, combinator, "::${t2.value}", Some(kind)))
                }
                return Some(Selector(SelectorType.PseudoClass, combinator, ":${t2.value}", Some(PseudoKind.Custom(t2.value))))
            }
            return Some(Selector(SelectorType.PseudoElement, combinator, "::", None))
        }
        if (t.tokenType == TokenType.Identifier) {
            position += 1
            let pseudoName = t.value.toAsciiLower()
            let kind = match (pseudoName) { case "hover" => PseudoKind.Hover; case "focus" => PseudoKind.Focus; case "active" => PseudoKind.Active; case _ => PseudoKind.Custom(pseudoName) }
            return Some(Selector(SelectorType.PseudoClass, combinator, ":${t.value}", Some(kind)))
        }
        return Some(Selector(SelectorType.PseudoClass, combinator, ":", None))
    }

    private func parsePseudoSelectorWithPrefix(combinator: Combinator, prefix: String): Option<Selector> {
        position += 1
        let t = currentToken()
        if (t.tokenType == TokenType.Identifier) {
            position += 1
            let pseudoName = t.value.toAsciiLower()
            if (pseudoName == "after" || pseudoName == "before" || pseudoName == "first-line" || pseudoName == "first-letter") {
                let kind = match (pseudoName) { case "after" => PseudoKind.After; case "before" => PseudoKind.Before; case "first-line" => PseudoKind.FirstLine; case "first-letter" => PseudoKind.FirstLetter; case _ => PseudoKind.Custom(pseudoName) }
                return Some(Selector(SelectorType.PseudoElement, combinator, "${prefix}::${t.value}", Some(kind)))
            }
        }
        return Some(Selector(SelectorType.PseudoClass, combinator, prefix, None))
    }
}