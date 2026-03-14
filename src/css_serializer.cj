package css_parser
public class CssSerializerBuilder {
    private var prettyPrintEnabled: Bool = false

    public init() {}

    public func prettyPrint(): CssSerializerBuilder {
        this.prettyPrintEnabled = true
        return this
    }

    public func build(): CssSerializer {
        return CssSerializer(prettyPrintEnabled)
    }
}

public class CssSerializer {
    private let prettyPrint: Bool

    public init(prettyPrint: Bool) {
        this.prettyPrint = prettyPrint
    }

    public static func default(): CssSerializer {
        return CssSerializer(false)
    }

    public static func builder(): CssSerializerBuilder {
        return CssSerializerBuilder()
    }

    public func serialize(css: CSS): String {
        let stylesheet = css.getStylesheet()
        return serializeStylesheet(stylesheet)
    }

    public func serializeStylesheet(stylesheet: CssStylesheet): String {
        var result = ""
        let rules = stylesheet.rules
        let rulesArr = rules.toArray()
        
        var i: Int64 = 0
        while (i < rulesArr.size) {
            let rule = rulesArr[i]
            if (i > 0) {
                if (prettyPrint) {
                    result += "\n"
                } else {
                    result += " "
                }
            }
            result += serializeRule(rule)
            i += 1
        }
        
        return result.trimAscii()
    }

    private func serializeRule(rule: Rule): String {
        var result = ""
        let selectors = rule.selectors
        let decls = rule.declarations
        
        let selectorsStr = serializeSelectors(selectors)
        result += selectorsStr
        
        if (prettyPrint) {
            result += " {\n"
        } else {
            result += " { "
        }
        
        let declsStr = serializeDeclarations(decls)
        result += declsStr
        
        if (prettyPrint) {
            result += "\n}"
        } else {
            result += " }"
        }
        
        return result
    }

    private func serializeSelectors(selectors: Array<Selector>): String {
        var result = ""
        let arr = selectors.toArray()
        var i: Int64 = 0
        while (i < arr.size) {
            if (i > 0) {
                result += ", "
            }
            result += arr[i].value
            i += 1
        }
        return result
    }

    private func serializeDeclarations(decls: Array<Declaration>): String {
        var result = ""
        let arr = decls.toArray()
        var i: Int64 = 0
        while (i < arr.size) {
            let decl = arr[i]
            if (prettyPrint) {
                result += "  "  // 2 spaces indentation
            }
            result += decl.property + ": " + decl.value
            if (decl.important) {
                result += " !important"
            }
            if (i < arr.size - 1) {
                if (prettyPrint) {
                    result += ";\n"
                } else {
                    result += "; "
                }
            } else {
                if (prettyPrint) {
                    result += ";"
                }
            }
            i += 1
        }
        
        return result
    }
}