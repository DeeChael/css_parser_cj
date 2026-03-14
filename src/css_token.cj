package css_parser

import std.core.String as CjString

public enum TokenType <: Equatable<TokenType> {
    | LeftBrace
    | RightBrace
    | Colon
    | Semicolon
    | Comma
    | LeftParen
    | RightParen
    | LeftBracket
    | RightBracket
    | At
    | Identifier
    | String
    | Number
    | Dimension
    | Hash
    | Dot
    | Asterisk
    | GreaterThan
    | Plus
    | Tilde
    | Pipe
    | Caret
    | Function
    | Url
    | Eof
    | Comment
    | Whitespace
    | Invalid

    public func getName(): CjString {
        return match (this) {
            case TokenType.LeftBrace => "LeftBrace"
            case TokenType.RightBrace => "RightBrace"
            case TokenType.Colon => "Colon"
            case TokenType.Semicolon => "Semicolon"
            case TokenType.Comma => "Comma"
            case TokenType.LeftParen => "LeftParen"
            case TokenType.RightParen => "RightParen"
            case TokenType.LeftBracket => "LeftBracket"
            case TokenType.RightBracket => "RightBracket"
            case TokenType.At => "At"
            case TokenType.Identifier => "Identifier"
            case TokenType.String => "String"
            case TokenType.Number => "Number"
            case TokenType.Dimension => "Dimension"
            case TokenType.Hash => "Hash"
            case TokenType.Dot => "Dot"
            case TokenType.Asterisk => "Asterisk"
            case TokenType.GreaterThan => "GreaterThan"
            case TokenType.Plus => "Plus"
            case TokenType.Tilde => "Tilde"
            case TokenType.Pipe => "Pipe"
            case TokenType.Caret => "Caret"
            case TokenType.Function => "Function"
            case TokenType.Url => "Url"
            case TokenType.Eof => "Eof"
            case TokenType.Comment => "Comment"
            case TokenType.Whitespace => "Whitespace"
            case TokenType.Invalid => "Invalid"
        }
    }

    public override operator func ==(another: TokenType): Bool {
        return this.getName() == another.getName()
    }
}

public struct Token {
    public let tokenType: TokenType
    public let value: String
    public let line: Int64
    public let column: Int64

    public init(tokenType: TokenType, value: String, line: Int64, column: Int64) {
        this.tokenType = tokenType
        this.value = value
        this.line = line
        this.column = column
    }
}