package css_parser

import std.collection.*

public class CssLexer {
    private let input: String
    private var position: Int64 = 0
    private var line: Int64 = 1
    private var column: Int64 = 1

    public init(input: String) { this.input = input }

    public func lex(): Array<Token> {
        var tokens = ArrayList<Token>()
        while (position < input.size) {
            let token = nextToken()
            if (token.tokenType != TokenType.Whitespace && token.tokenType != TokenType.Comment) {
                tokens.add(token)
            }
        }
        tokens.add(Token(TokenType.Eof, "", line, column))
        return tokens.toArray()
    }

    private func nextToken(): Token {
        let c = peek(0)
        if (c == r'\0') { return Token(TokenType.Eof, "", line, column) }
        if (isWhitespace(c)) { return lexWhitespace() }
        if (c == r'/') { let next = peek(1); if (next == r'*') { return lexComment() } }
        if (c == r'{') { advance(); return Token(TokenType.LeftBrace, "{", line, column - 1) }
        if (c == r'}') { advance(); return Token(TokenType.RightBrace, "}", line, column - 1) }
        if (c == r':') { advance(); return Token(TokenType.Colon, ":", line, column - 1) }
        if (c == r';') { advance(); return Token(TokenType.Semicolon, ";", line, column - 1) }
        if (c == r',') { advance(); return Token(TokenType.Comma, ",", line, column - 1) }
        if (c == r'(') { advance(); return Token(TokenType.LeftParen, "(", line, column - 1) }
        if (c == r')') { advance(); return Token(TokenType.RightParen, ")", line, column - 1) }
        if (c == r'[') { advance(); return Token(TokenType.LeftBracket, "[", line, column - 1) }
        if (c == r']') { advance(); return Token(TokenType.RightBracket, "]", line, column - 1) }
        if (c == r'@') { advance(); return Token(TokenType.At, "@", line, column - 1) }
        if (c == r'#') { return lexHash() }
        if (c == r'.') { return lexDot() }
        if (c == r'*') { advance(); return Token(TokenType.Asterisk, "*", line, column - 1) }
        if (c == r'>') { advance(); return Token(TokenType.GreaterThan, ">", line, column - 1) }
        if (c == r'+') { advance(); return Token(TokenType.Plus, "+", line, column - 1) }
        if (c == r'~') { advance(); return Token(TokenType.Tilde, "~", line, column - 1) }
        if (c == r'|') { advance(); return Token(TokenType.Pipe, "|", line, column - 1) }
        if (c == r'^') { advance(); return Token(TokenType.Caret, "^", line, column - 1) }
        if (isDigit(c) || (c == r'-' && isDigit(peek(1)))) { return lexNumber() }
        if (isLetter(c) || c == r'_' || c == r'-') { return lexIdentifier() }
        if (c == r'"' || c == r'\'') { return lexString(c) }
        advance()
        return Token(TokenType.Invalid, String([c]), line, column - 1)
    }

    private func lexWhitespace(): Token {
        let startColumn = column
        var value = ""
        while (position < input.size && isWhitespace(peek(0))) {
            if (peek(0) == r'\n') { line += 1; column = 1 } else { column += 1 }
            value += String([peek(0)])
            position += 1
        }
        return Token(TokenType.Whitespace, value, line, startColumn)
    }

    private func lexComment(): Token {
        let startLine = line
        let startColumn = column
        advance(); advance()
        var value = "/*"
        while (position < input.size) {
            let c = peek(0)
            if (c == r'\n') { line += 1; column = 1 } else { column += 1 }
            if (c == r'*' && peek(1) == r'/') { value += "*/"; position += 2; column += 2; break }
            value += String([c])
            position += 1
        }
        return Token(TokenType.Comment, value, startLine, startColumn)
    }

    private func lexHash(): Token {
        let startColumn = column
        advance()
        var value = "#"
        while (position < input.size) {
            let c = peek(0)
            if (isLetter(c) || isDigit(c) || c == r'-' || c == r'_') { value += String([c]); advance() } else { break }
        }
        return Token(TokenType.Hash, value, line, startColumn)
    }

    private func lexDot(): Token {
        let startColumn = column
        advance()
        var value = "."
        while (position < input.size) {
            let c = peek(0)
            if (isLetter(c) || isDigit(c) || c == r'-' || c == r'_') { value += String([c]); advance() } else { break }
        }
        return Token(TokenType.Dot, value, line, startColumn)
    }

    private func lexNumber(): Token {
        let startColumn = column
        var value = ""
        var hasDot = false
        if (peek(0) == r'-') { value += String([advance()]) }
        while (position < input.size) {
            let c = peek(0)
            if (isDigit(c)) { value += String([c]); advance() }
            else if (c == r'.' && hasDot == false) { hasDot = true; value += String([c]); advance() }
            else { break }
        }
        if (position < input.size) {
            let c = peek(0)
            if (isLetter(c) || c == r'%') {
                value += String([advance()])
                while (position < input.size) {
                    let next = peek(0)
                    if (isLetter(next) || isDigit(next) || next == r'-') { value += String([advance()]) } else { break }
                }
                return Token(TokenType.Dimension, value, line, startColumn)
            }
        }
        let runes = value.toRuneArray()
        var hasDot2 = false
        for (r in runes) {
            if (r == r'.') { hasDot2 = true }
        }
        if (hasDot || hasDot2) { return Token(TokenType.Number, value, line, startColumn) }
        return Token(TokenType.Number, value, line, startColumn)
    }

    private func lexIdentifier(): Token {
        let startColumn = column
        var value = ""
        while (position < input.size) {
            let c = peek(0)
            if (isLetter(c) || isDigit(c) || c == r'_' || c == r'-') { value += String([c]); advance() } else { break }
        }
        if (position < input.size && peek(0) == r'(') {
            let lower = value.toAsciiLower()
            if (lower == "url") { return Token(TokenType.Url, value, line, startColumn) }
            return Token(TokenType.Function, value, line, startColumn)
        }
        let lower = value.toAsciiLower()
        match (lower) {
            case "em" | "rem" | "ex" | "ch" | "vw" | "vh" | "vmin" | "vmax" | "px" | "cm" | "mm" | "in" | "pt" | "pc" | "deg" | "rad" | "grad" | "turn" | "s" | "ms" | "hz" | "khz" | "dpi" | "dpcm" | "dppx" | "res" => return Token(TokenType.Dimension, value, line, startColumn)
            case _ => ()
        }
        return Token(TokenType.Identifier, value, line, startColumn)
    }

    private func lexString(q: Rune): Token {
        let startColumn = column
        advance()
        var value = ""
        while (position < input.size) {
            let c = peek(0)
            if (c == q) { advance(); return Token(TokenType.String, value, line, startColumn) }
            if (c == r'\\' && position + 1 < input.size) {
                advance()
                let next = peek(0)
                match (next) {
                    case r'n' => value += "\n"
                    case r't' => value += "\t"
                    case r'r' => value += "\r"
                    case r'\\' => value += "\\"
                    case r'\'' => value += "'"
                    case r'"' => value += "\""
                    case _ => value += String([next])
                }
                advance()
            } else if (c == r'\n') { break }
            else { value += String([c]); advance() }
        }
        return Token(TokenType.String, value, line, startColumn)
    }

    private func peek(offset: Int64): Rune {
        let idx = position + offset
        if (idx >= input.size) { return r'\0' }
        let runes = input.toRuneArray()
        if (idx >= runes.size) { return r'\0' }
        return runes[idx]
    }

    private func advance(): Rune {
        let c = peek(0)
        position += 1
        if (c == r'\n') { line += 1; column = 1 } else { column += 1 }
        return c
    }

    private func isWhitespace(c: Rune): Bool { c == r' ' || c == r'\t' || c == r'\n' || c == r'\r' }
    private func isDigit(c: Rune): Bool { c >= r'0' && c <= r'9' }
    private func isLetter(c: Rune): Bool { (c >= r'a' && c <= r'z') || (c >= r'A' && c <= r'Z') }
}