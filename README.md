# CSS Parser

使用仓颉语言编写的 CSS 解析库，支持完整的 CSS 语法解析、样式查询、序列化和增删改查操作。

## 特性

- **CSS 解析**：完整的词法分析和语法解析
- **样式查询**：支持通过 ID、标签、类名、伪元素查询样式（按优先级：tag → class → id）
- **序列化**：支持压缩输出和美化输出（带 2 空格缩进）
- **精确 CRUD**：通过选择器数组精确操作规则

## 快速开始

### 1. 解析 CSS

```cangjie
// 方式一
let parser = CssParser.default()
let css = parser.parse("body { margin: 0; }")

// 方式二：使用 Builder 创建特化 parser（暂无额外参数）
let css2 = CssParser.builder().build().parse("body { margin: 0; }")
```

### 2. 查询样式

```cangjie
// 通过 ID 查询
let style = css.getStyleById("header")
match (style.get("background-color")) {
    case Some(v) => println(v)
    case None => println("N/A")
}

// 通过标签查询
let bodyStyle = css.getStyleByTag("body")

// 通过类名查询
let containerStyle = css.getStyleByClass("container")

// 伪元素样式
let afterStyle = css.getAfterStyles()
let beforeStyle = css.getBeforeStyles()
```

### 3. 序列化 CSS

```cangjie
// 压缩输出
let serializer = CssSerializer.default()
let minified = serializer.serialize(css)

// 美化输出（带 2 空格缩进和换行）
let prettySerializer = CssSerializer.builder().prettyPrint().build()
let pretty = prettySerializer.serialize(css)
```

输出示例（美化输出）：
```css
body {
  margin: 0;
  padding: 0;
}
header {
  background-color: #333;
  color: white;
}
```

### 4. 精确增删改查（使用选择器数组）

使用 `Array<Selector>` 精确匹配规则：

```cangjie
let css = CssParser.default().parse("body { margin: 0; } .container { width: 100px; }")

// ===== READ - 读取 =====

// 按索引获取规则
let rule0 = css.getRule(0)

// 按选择器精确匹配（精确匹配整个选择器数组）（不存在返回 None）
let bodyRule = css.getRule([Selector.tag("body")])
let containerRule = css.getRule([Selector.`class`("container")])

// body .abc {} 规则（不存在返回 None）
let bodyAbcRule = css.getRule([Selector.tag("body"), Selector.`class`("abc")])

// ===== CREATE - 创建 =====

// 获取或创建规则（不存在则创建）
let footerRule = css.getOrCreateRule([Selector.tag("footer")])
let newRule = css.getOrCreateRule([Selector.tag("body"), Selector.`class`("abc")])

// ===== UPDATE - 更新 =====

// 方法一：直接添加规则
let decl = Declaration("padding", "10px", false)
css.addRule([Selector.tag("footer")], [decl])

// 方法二：获取规则后修改，然后同步
let rule = css.getOrCreateRule([Selector.tag("footer")])
let updatedRule = rule.addDeclaration(Declaration("color", "blue", false))
css.syncRule(updatedRule)

// ===== DELETE - 删除 =====

// 按索引删除
css.removeRule(0)
```

### 5. 创建选择器

```cangjie
// 基础选择器
let idSelector = Selector.id("myId")                    // #myId
let classSelector = Selector.`class`("myClass")         // .myClass（class 是关键字）
let tagSelector = Selector.tag("div")                   // div
let universalSelector = Selector.universal()            // *

// 伪类和伪元素
let pseudoElement = Selector.pseudoElement("after")     // ::after
let pseudoElement2 = Selector.pseudoElement("before")   // ::before
let pseudoClass = Selector.pseudoClass("hover")         // :hover
let pseudoClass2 = Selector.pseudoClass("focus")        // :focus
```

### 6. 组合选择器

```cangjie
// 后代选择器：body .container
let rule = css.getOrCreateRule([Selector.tag("body"), Selector.`class`("container")])

// 子选择器：div > p（需要在 CSS 中正确解析 > 操作符）
// 当前版本后代选择器用逗号分隔的选择器数组表示
let childRule = css.getOrCreateRule([Selector.tag("div"), Selector.tag("p")])
```

## 已实现的 CSS 功能

### 选择器

| 类型 | 示例 | 状态 |
|------|------|------|
| 通用选择器 | `*` | ✅ 支持 |
| 元素选择器 | `div`, `span` | ✅ 支持 |
| ID 选择器 | `#header` | ✅ 支持 |
| 类选择器 | `.container` | ✅ 支持 |
| 属性选择器 | `[type="text"]` | ⚠️ 词法支持，解析不完整 |
| 后代选择器 | `div p` | ✅ 支持 |
| 子选择器 | `div > p` | ✅ 支持 |
| 相邻兄弟选择器 | `h1 + p` | ✅ 支持 |
| 通用兄弟选择器 | `h1 ~ p` | ✅ 支持 |
| 伪类 | `:hover`, `:focus`, `:active` | ✅ 支持 |
| 伪元素 | `::after`, `::before`, `::first-line` | ✅ 支持 |

### 声明

| 类型 | 示例 | 状态 |
|------|------|------|
| 普通属性 | `color: red` | ✅ 支持 |
| !important | `color: red !important` | ✅ 支持 |
| 多值 | `margin: 10px 20px` | ✅ 支持 |
| 函数值 | `url(...)`, `rgb(...)` | ✅ 支持 |
| 计算属性 | `calc(...)` | ✅ 支持 |

### @规则

| 类型 | 示例 | 状态 |
|------|------|------|
| @media | `@media screen { ... }` | ⚠️ 部分支持 |
| @keyframes | `@keyframes ...` | ⚠️ 部分支持 |
| @import | `@import "style.css"` | ⚠️ 部分支持 |
| @font-face | `@font-face { ... }` | ⚠️ 部分支持 |

### 其他特性

| 特性 | 状态 |
|------|------|
| 注释 | ✅ 词法分析支持 |
| 字符串转义 | ✅ 支持 |
| 多选择器 | ✅ 支持 |
| 声明合并 | ✅ 支持 |
| 美化输出（缩进） | ✅ 2 空格缩进 |

## 缺失的解析功能

### 选择器相关

- **属性选择器完整解析**：`[attr|=value]`, `[attr~=value]`, `[attr^=value]`, `[attr$=value]`, `[attr*=value]`
- **:not() 伪类**：`:not(.class)` 等
- **:nth-child() 等函数伪类**：`:nth-child(2n+1)`, `:nth-of-type()`
- **:is() 和 :where()**：现代 CSS 选择器
- **组合选择器的 combinator 信息**：当前用数组表示，未保留 `>`, `+`, `~` 的组合关系

### @规则相关

- **@media 完整解析**：媒体查询条件
- **@keyframes**：关键帧
- **@supports**：特性检测
- **@charset**：字符集

### CSS 值相关

- **CSS 变量**：`var(--name)`
- **calc() 表达式计算**：数学计算

### 其他缺失

- **CSS 嵌套规则**：现代 CSS 嵌套语法
- **@layer 和 @scope**
- **错误恢复**

## API 参考

### CSS 类

```cangjie
// 构造函数
public init(css: String)                    // 从字符串解析
public init(stylesheet: CssStylesheet)      // 从样式表构造

// 查询方法
public func getStyleById(id: String): CssComputedStyle
public func getStyleByTag(tag: String): CssComputedStyle
public func getStyleByClass(className: String): CssComputedStyle
public func getAfterStyles(): CssComputedStyle
public func getBeforeStyles(): CssComputedStyle

// 精确查询（使用选择器数组）
public func getRule(selectors: Array<Selector>): Option<Rule>
public func getRule(index: Int64): Option<Rule>
public func getRules(): Array<Rule>
public func getRuleCount(): Int64

// 创建和修改
public func getOrCreateRule(selectors: Array<Selector>): Rule
public func addRule(selectors: Array<Selector>, declarations: Array<Declaration>): CSS
public func syncRule(rule: Rule): CSS
public func removeRule(index: Int64): CSS
```

### Selector 类（静态工厂方法）

```cangjie
public static func id(id: String): Selector
public static func `class`(className: String): Selector  // class 是关键字
public static func tag(tagName: String): Selector
public static func universal(): Selector
public static func pseudoElement(name: String): Selector
public static func pseudoClass(name: String): Selector
```

### CssParser 类

```cangjie
public static func default(): CssParser
public static func builder(): CssParserBuilder
public func parse(input: String): CSS
public func parseStylesheet(input: String): CssStylesheet
```

### CssSerializer 类

```cangjie
public static func default(): CssSerializer
public static func builder(): CssSerializerBuilder
public func serialize(css: CSS): String
public func serializeStylesheet(stylesheet: CssStylesheet): String
```

### CssSerializerBuilder 类

```cangjie
public func prettyPrint(): CssSerializerBuilder  // 开启美化输出
public func build(): CssSerializer
```

### Rule 类

```cangjie
public let selectors: Array<Selector>
public let declarations: Array<Declaration>
public func addDeclaration(declaration: Declaration): Rule
public func removeDeclaration(property: String): Rule
public func updateDeclaration(property: String, value: String, important: Option<Bool>): Rule
```

### Declaration 类

```cangjie
public let property: String
public let value: String
public let important: Bool
```

## 许可证

MIT License