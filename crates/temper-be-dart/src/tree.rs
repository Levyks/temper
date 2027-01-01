//! Dart's output tree and its printer: a file's directives, declarations,
//! statements, and expressions, printed in `dart format`'s usual style,
//! with parentheses only where precedence needs them, and what doesn't
//! fit in 80 columns broken at its outermost list or operator.

use std::cell::RefCell;
use std::collections::HashMap;
use std::rc::Rc;

/// The widest line, as `dart format`'s, where there's a place to break.
pub const WIDTH: usize = 80;

/// A binary operator.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Bin {
    Mul,
    Div,
    /// `~/`, which truncates.
    IntDiv,
    Add,
    Sub,
    Shl,
    Shr,
    UShr,
    BitAnd,
    BitXor,
    BitOr,
    Lt,
    Le,
    Gt,
    Ge,
    Eq,
    Ne,
    And,
    Or,
    /// `??`.
    Coalesce,
}

impl Bin {
    fn text(self) -> &'static str {
        match self {
            Bin::Mul => "*",
            Bin::Div => "/",
            Bin::IntDiv => "~/",
            Bin::Add => "+",
            Bin::Sub => "-",
            Bin::Shl => "<<",
            Bin::Shr => ">>",
            Bin::UShr => ">>>",
            Bin::BitAnd => "&",
            Bin::BitXor => "^",
            Bin::BitOr => "|",
            Bin::Lt => "<",
            Bin::Le => "<=",
            Bin::Gt => ">",
            Bin::Ge => ">=",
            Bin::Eq => "==",
            Bin::Ne => "!=",
            Bin::And => "&&",
            Bin::Or => "||",
            Bin::Coalesce => "??",
        }
    }

    fn precedence(self) -> u8 {
        match self {
            Bin::Mul | Bin::Div | Bin::IntDiv => 14,
            Bin::Add | Bin::Sub => 13,
            Bin::Shl | Bin::Shr | Bin::UShr => 12,
            Bin::BitAnd => 11,
            Bin::BitXor => 10,
            Bin::BitOr => 9,
            Bin::Lt | Bin::Le | Bin::Gt | Bin::Ge => RELATIONAL,
            Bin::Eq | Bin::Ne => 7,
            Bin::And => 6,
            Bin::Or => 5,
            Bin::Coalesce => 4,
        }
    }

    /// The comparison that's true exactly where this one isn't, for
    /// operands that are never NaN.
    pub fn negated(self) -> Option<Bin> {
        Some(match self {
            Bin::Lt => Bin::Ge,
            Bin::Le => Bin::Gt,
            Bin::Gt => Bin::Le,
            Bin::Ge => Bin::Lt,
            Bin::Eq => Bin::Ne,
            Bin::Ne => Bin::Eq,
            _ => return None,
        })
    }
}

const POSTFIX: u8 = 16;
const PREFIX: u8 = 15;
const RELATIONAL: u8 = 8;
const CONDITIONAL: u8 = 3;

/// A prefix operator.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Unary {
    Neg,
    Not,
    BitNot,
}

/// A part of an interpolated string.
#[derive(Clone, Debug, PartialEq)]
pub enum Hole {
    Text(String),
    Expr(Expr),
}

/// What a function's body is, before its `{` or `=>`.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Marker {
    #[default]
    Plain,
    Async,
    SyncStar,
}

impl Marker {
    fn text(self) -> &'static str {
        match self {
            Marker::Plain => "",
            Marker::Async => "async ",
            Marker::SyncStar => "sync* ",
        }
    }
}

/// A function literal's body.
#[derive(Clone, Debug, PartialEq)]
pub enum Body {
    Expr(Box<Expr>),
    Block(Vec<Stmt>),
}

#[derive(Clone, Debug, PartialEq)]
pub enum Expr {
    /// A name, a type with its arguments, or other text that needs no
    /// parentheses.
    Name(String),
    Int(i64),
    Float(f64),
    Str(String),
    Bool(bool),
    Null,
    Interpolated(Vec<Hole>),
    Member(Box<Expr>, String),
    Index(Box<Expr>, Box<Expr>),
    Call(Box<Expr>, Vec<Expr>),
    /// `e!`.
    NotNull(Box<Expr>),
    Unary(Unary, Box<Expr>),
    Bin(Bin, Box<Expr>, Box<Expr>),
    Cond {
        cond: Box<Expr>,
        then: Box<Expr>,
        els: Box<Expr>,
    },
    /// `e as T`.
    Cast(Box<Expr>, String),
    /// `e is T`, or with `false`, `e is! T`.
    Is(Box<Expr>, String, bool),
    Await(Box<Expr>),
    Throw(Box<Expr>),
    Closure {
        params: Vec<String>,
        marker: Marker,
        body: Body,
    },
    /// `const <T>[…]`, or `<T>[…]`.
    List {
        constant: bool,
        item: String,
        items: Vec<Expr>,
    },
    /// `e[i] = v`.
    SetIndex(Box<Expr>, Box<Expr>, Box<Expr>),
}

impl Expr {
    pub fn name(name: impl Into<String>) -> Expr {
        Expr::Name(name.into())
    }

    pub fn call(self, args: Vec<Expr>) -> Expr {
        Expr::Call(Box::new(self), args)
    }

    pub fn member(self, name: impl Into<String>) -> Expr {
        Expr::Member(Box::new(self), name.into())
    }

    pub fn method(self, name: impl Into<String>, args: Vec<Expr>) -> Expr {
        self.member(name).call(args)
    }

    pub fn bin(op: Bin, a: Expr, b: Expr) -> Expr {
        Expr::Bin(op, Box::new(a), Box::new(b))
    }

    /// `!e`, or a comparison's opposite.
    pub fn negated(self) -> Expr {
        match self {
            Expr::Bool(b) => Expr::Bool(!b),
            Expr::Bin(op, a, b) if op.negated().is_some() => {
                Expr::Bin(op.negated().unwrap_or(op), a, b)
            }
            Expr::Is(e, ty, positive) => Expr::Is(e, ty, !positive),
            Expr::Unary(Unary::Not, e) => *e,
            e => Expr::Unary(Unary::Not, Box::new(e)),
        }
    }

    fn precedence(&self) -> u8 {
        match self {
            Expr::Int(n) if *n < 0 => PREFIX,
            Expr::Float(x) if x.is_sign_negative() && !x.is_nan() && x.is_finite() => PREFIX,
            Expr::Name(_)
            | Expr::Int(_)
            | Expr::Float(_)
            | Expr::Str(_)
            | Expr::Bool(_)
            | Expr::Null
            | Expr::Interpolated(_)
            | Expr::Member(..)
            | Expr::Index(..)
            | Expr::Call(..)
            | Expr::NotNull(_)
            | Expr::List { .. } => POSTFIX,
            Expr::Unary(..) | Expr::Await(_) => PREFIX,
            Expr::Bin(op, ..) => op.precedence(),
            Expr::Cast(..) | Expr::Is(..) => RELATIONAL,
            Expr::Cond { .. } => CONDITIONAL,
            Expr::SetIndex(..) | Expr::Throw(_) | Expr::Closure { .. } => 1,
        }
    }

    /// Whether it can be a constant: a literal, or one's negation.
    pub fn is_literal(&self) -> bool {
        match self {
            Expr::Int(_) | Expr::Float(_) | Expr::Str(_) | Expr::Bool(_) | Expr::Null => true,
            Expr::List { constant, .. } => *constant,
            _ => false,
        }
    }
}

/// A `catch`: `on T catch (e) { … }`.
#[derive(Clone, Debug, PartialEq)]
pub struct Catch {
    pub ty: String,
    pub var: Option<String>,
    /// Its stack trace's name, where the block uses it.
    pub trace: Option<String>,
    pub body: Vec<Stmt>,
}

#[derive(Clone, Debug, PartialEq)]
pub enum Stmt {
    /// `final x = e;`, `var x = e;`, or `T x;`, by its keyword and type.
    Local {
        /// `final`, `late final`, or nothing before a type, else `var`.
        keyword: &'static str,
        ty: Option<String>,
        name: String,
        value: Option<Expr>,
    },
    Function(Function),
    Assign {
        target: Expr,
        value: Expr,
    },
    /// `x ??= e;`.
    Default {
        target: Expr,
        value: Expr,
    },
    Expr(Expr),
    If {
        cond: Expr,
        then: Vec<Stmt>,
        els: Vec<Stmt>,
    },
    While {
        label: Option<String>,
        cond: Expr,
        body: Vec<Stmt>,
    },
    DoWhile {
        label: Option<String>,
        body: Vec<Stmt>,
        cond: Expr,
    },
    /// Cases' labels, none for the default, and bodies.
    Switch {
        scrutinee: Expr,
        cases: Vec<(Vec<Expr>, Vec<Stmt>)>,
    },
    Break(Option<String>),
    Continue(Option<String>),
    Return(Option<Expr>),
    Yield(Expr),
    Rethrow,
    Try {
        body: Vec<Stmt>,
        catch: Catch,
    },
    Block(Vec<Stmt>),
}

/// A function or method, in a file, a class, or another's body.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Function {
    pub doc: Vec<String>,
    /// `@override`.
    pub overrides: bool,
    /// `static ` or nothing.
    pub modifier: &'static str,
    /// The result, or for a getter `T get`, and for a setter, `set`.
    pub result: String,
    /// With its type parameters.
    pub name: String,
    pub generics: String,
    /// `None` for a getter.
    pub params: Option<Params>,
    /// `None` for an abstract one.
    pub body: Option<Vec<Stmt>>,
}

/// Parameters, `T x`, those a caller may leave out last.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Params {
    pub required: Vec<String>,
    pub optional: Vec<String>,
}

/// A class's member.
#[derive(Clone, Debug, PartialEq)]
pub enum Member {
    Field(Variable),
    Constructor {
        doc: Vec<String>,
        constant: bool,
        /// `C`, or `C._`.
        name: String,
        params: Params,
        /// `x = e`, before the body.
        inits: Vec<(String, Expr)>,
        body: Vec<Stmt>,
    },
    Method(Function),
}

/// A field, a static one, or a file's variable.
#[derive(Clone, Debug, PartialEq)]
pub struct Variable {
    pub doc: Vec<String>,
    pub overrides: bool,
    /// `static const`, `late final`, `final`, or nothing.
    pub modifier: String,
    pub ty: String,
    pub name: String,
    pub value: Option<Expr>,
}

#[derive(Clone, Debug, PartialEq)]
pub struct Class {
    pub doc: Vec<String>,
    /// `final class`, `sealed class`, or `abstract mixin class`.
    pub kind: &'static str,
    pub name: String,
    pub generics: String,
    pub extends: Option<String>,
    pub with: Vec<String>,
    pub implements: Vec<String>,
    pub members: Vec<Member>,
}

#[derive(Clone, Debug, PartialEq)]
pub enum Decl {
    Variable(Variable),
    Function(Function),
    Class(Class),
    Typedef {
        doc: Vec<String>,
        name: String,
        generics: String,
        ty: String,
    },
}

/// A file: its `import` and `export` directives, then its declarations.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct File {
    /// The library's doc comment.
    pub doc: Vec<String>,
    /// `// ignore_for_file:`'s rules.
    pub ignores: &'static [&'static str],
    pub directives: Vec<String>,
    pub decls: Vec<Decl>,
}

/// A file's text.
pub fn file(f: &File) -> String {
    let mut p = Printer::default();
    p.doc(&f.doc);
    if !f.doc.is_empty() {
        p.line("library;");
        p.out.push('\n');
    }
    if !f.ignores.is_empty() {
        p.line(&format!("// ignore_for_file: {}", f.ignores.join(", ")));
        p.out.push('\n');
    }
    // `dart:`, then `package:`, then relative ones, then exports.
    let group = |d: &str| match d {
        d if d.starts_with("export") => 3,
        d if d.contains("'dart:") => 0,
        d if d.contains("'package:") => 1,
        _ => 2,
    };
    let mut directives = f.directives.clone();
    directives.sort_by(|a, b| (group(a), a).cmp(&(group(b), b)));
    let mut last = None;
    for d in &directives {
        if last.is_some_and(|l| l != group(d)) {
            p.out.push('\n');
        }
        last = Some(group(d));
        p.directive(d);
    }
    if !directives.is_empty() && !f.decls.is_empty() {
        p.out.push('\n');
    }
    let plain = |d: &Decl| match d {
        Decl::Variable(v) => v.doc.is_empty(),
        Decl::Typedef { doc, .. } => doc.is_empty(),
        _ => false,
    };
    for (i, d) in f.decls.iter().enumerate() {
        if i > 0 && !(plain(d) && plain(&f.decls[i - 1])) {
            p.out.push('\n');
        }
        p.decl(d);
    }
    p.out
}

/// A statement's or expression's text, for tests.
pub fn expr_text(e: &Expr) -> String {
    Printer::default().expr(e, 0, 0)
}

/// Each expression's text on one line, where it has one: made once, as
/// what's around it asks, so that printing takes time in the tree's size.
type Flat = Rc<RefCell<HashMap<*const Expr, Option<Rc<str>>>>>;

#[derive(Default)]
struct Printer {
    out: String,
    indent: usize,
    flat: Flat,
    /// Whether to print on one line, whatever its width.
    one_line: bool,
}

impl Printer {
    fn line(&mut self, text: &str) {
        self.out.push_str(&" ".repeat(self.indent));
        self.out.push_str(text);
        self.out.push('\n');
    }

    fn doc(&mut self, doc: &[String]) {
        for l in doc {
            match l.is_empty() {
                true => self.line("///"),
                false => self.line(&format!("/// {l}")),
            }
        }
    }

    /// An `import` or `export`, its `show` list a name a line where it's
    /// long.
    fn directive(&mut self, d: &str) {
        let Some((head, names)) = d.split_once(" show ").filter(|_| d.len() > WIDTH) else {
            return self.line(d);
        };
        self.line(head);
        let names: Vec<&str> = names.split(", ").collect();
        for (i, n) in names.iter().enumerate() {
            let before = if i == 0 { "    show " } else { "        " };
            let after = if i + 1 < names.len() { "," } else { "" };
            self.line(&format!("{before}{n}{after}"));
        }
    }

    fn decl(&mut self, d: &Decl) {
        match d {
            Decl::Variable(v) => self.variable(v),
            Decl::Function(f) => self.function(f),
            Decl::Class(c) => self.class(c),
            Decl::Typedef {
                doc,
                name,
                generics,
                ty,
            } => {
                self.doc(doc);
                self.line(&format!("typedef {name}{generics} = {ty};"));
            }
        }
    }

    fn class(&mut self, c: &Class) {
        self.doc(&c.doc);
        let mut head = format!("{} {}{}", c.kind, c.name, c.generics);
        let mut clauses = Vec::new();
        clauses.extend(c.extends.iter().map(|e| format!("extends {e}")));
        if !c.with.is_empty() {
            clauses.push(format!("with {}", c.with.join(", ")));
        }
        if !c.implements.is_empty() {
            clauses.push(format!("implements {}", c.implements.join(", ")));
        }
        let flat = format!("{head} {}", clauses.join(" "));
        if flat.len() + 2 > WIDTH {
            for clause in clauses {
                head.push_str(&format!("\n    {clause}"));
            }
        } else if !clauses.is_empty() {
            head = flat;
        }
        if c.members.is_empty() {
            self.line(&format!("{head} {{}}"));
            return;
        }
        self.line(&format!("{head} {{"));
        self.indent += 2;
        let plain = |m: &Member| matches!(m, Member::Field(v) if v.doc.is_empty() && !v.overrides);
        for (i, m) in c.members.iter().enumerate() {
            if i > 0 && !(plain(m) && plain(&c.members[i - 1])) {
                self.out.push('\n');
            }
            self.member(m);
        }
        self.indent -= 2;
        self.line("}");
    }

    fn member(&mut self, m: &Member) {
        match m {
            Member::Field(v) => self.variable(v),
            Member::Method(f) => self.function(f),
            Member::Constructor {
                doc,
                constant,
                name,
                params,
                inits,
                body,
            } => {
                self.doc(doc);
                let constant = if *constant { "const " } else { "" };
                let tail = if body.is_empty() { ";" } else { " {" };
                let after = if inits.is_empty() { tail } else { "" };
                let mut head = self.signature(&format!("{constant}{name}"), params, after);
                for (i, (field, e)) in inits.iter().enumerate() {
                    let last = i + 1 == inits.len();
                    let end = if last { tail } else { "," };
                    // On the signature's line where it's the only one and
                    // fits.
                    let value = self.expr(e, field.len() + 3, self.indent + 8);
                    let flat = format!("{head} : {field} = {value}{end}");
                    if inits.len() == 1 && self.fits(&flat, 0) {
                        head = flat;
                        continue;
                    }
                    let before = if i == 0 { "    : " } else { "      " };
                    head.push_str(&format!(
                        "\n{}{before}{field} = {value}{end}",
                        " ".repeat(self.indent)
                    ));
                }
                self.line(&head);
                if !body.is_empty() {
                    self.block(body);
                    self.line("}");
                }
            }
        }
    }

    fn variable(&mut self, v: &Variable) {
        self.doc(&v.doc);
        if v.overrides {
            self.line("@override");
        }
        let modifier = match v.modifier.as_str() {
            "" => String::new(),
            m => format!("{m} "),
        };
        let head = format!("{modifier}{} {}", v.ty, v.name);
        match &v.value {
            None => self.line(&format!("{head};")),
            Some(e) => self.assigned(&head, "=", e),
        }
    }

    /// A printer of more of the same, from another indent.
    fn inner(&self, indent: usize) -> Printer {
        Printer {
            out: String::new(),
            indent,
            flat: self.flat.clone(),
            one_line: self.one_line,
        }
    }

    /// An expression's text on one line; none for one with a function's
    /// body in it, which takes several.
    fn flat(&self, e: &Expr) -> Option<Rc<str>> {
        let key: *const Expr = e;
        if let Some(text) = self.flat.borrow().get(&key) {
            return text.clone();
        }
        let printer = Printer {
            one_line: true,
            ..self.inner(0)
        };
        let text = printer.laid_out(e, 0, 0);
        let text = (!text.contains('\n')).then(|| Rc::from(text));
        self.flat.borrow_mut().insert(key, text.clone());
        text
    }

    /// A value's line of its own, indented, where it fits there alone.
    fn below(&self, e: &Expr) -> Option<String> {
        let text = self.flat(e)?;
        let pad = " ".repeat(self.indent + 4);
        let line = format!("{pad}{text};");
        (line.chars().count() <= WIDTH).then_some(line)
    }

    /// `HEAD = e;`, the value on a line of its own, indented, where only
    /// that lets it fit.
    fn assigned(&mut self, head: &str, op: &str, e: &Expr) {
        let start = head.len() + op.len() + 2;
        let fits = (self.flat(e)).is_some_and(|t| self.indent + start + t.chars().count() < WIDTH);
        if !fits && let Some(below) = self.below(e) {
            return self.line(&format!("{head} {op}\n{below}"));
        }
        let text = self.expr(e, start, self.indent);
        self.line(&format!("{head} {op} {text};"));
    }

    /// Whether text that starts at this indent fits, with `after` more
    /// columns on its last line.
    fn fits(&self, text: &str, after: usize) -> bool {
        let count = text.lines().count();
        text.lines().enumerate().all(|(i, l)| {
            let first = if i == 0 { self.indent } else { 0 };
            let last = if i + 1 == count { after } else { 0 };
            first + l.chars().count() + last <= WIDTH
        })
    }

    /// `HEAD(params)AFTER`, a parameter a line where it's long.
    fn signature(&self, head: &str, params: &Params, after: &str) -> String {
        let mut all = params.required.clone();
        if !params.optional.is_empty() {
            all.push(format!("[{}]", params.optional.join(", ")));
        }
        let flat = format!("{head}({}){after}", all.join(", "));
        if all.is_empty() || self.fits(&flat, 0) {
            return flat;
        }
        let pad = " ".repeat(self.indent);
        let mut out = format!("{head}(");
        for p in &params.required {
            out.push_str(&format!("\n{pad}  {p},"));
        }
        if !params.optional.is_empty() {
            // `[` ends the line before, as `dart format` puts it.
            match params.required.is_empty() {
                true => out.push('['),
                false => {
                    out.pop();
                    out.push_str(", [");
                }
            }
            for p in &params.optional {
                out.push_str(&format!("\n{pad}  {p},"));
            }
            out.push_str(&format!("\n{pad}]"));
        } else {
            out.push_str(&format!("\n{pad}"));
        }
        out.push(')');
        out.push_str(after);
        out
    }

    fn function(&mut self, f: &Function) {
        self.doc(&f.doc);
        if f.overrides {
            self.line("@override");
        }
        let result = match f.result.as_str() {
            "" => String::new(),
            r => format!("{r} "),
        };
        let head = format!("{}{result}{}{}", f.modifier, f.name, f.generics);
        let signed = |p: &Printer, after: &str| match &f.params {
            Some(params) => p.signature(&head, params, after),
            None => format!("{head}{after}"),
        };
        let Some(body) = &f.body else {
            let text = signed(self, ";");
            return self.line(&text);
        };
        if let [Stmt::Return(Some(e))] = body.as_slice()
            && let Some(flat) = self.flat(e)
        {
            let head = signed(self, " =>");
            let text = format!("{head} {flat};");
            if self.fits(&text, 0) {
                return self.line(&text);
            }
            if let Some(below) = self.below(e) {
                return self.line(&format!("{head}\n{below}"));
            }
        }
        if body.is_empty() {
            let text = signed(self, " {}");
            return self.line(&text);
        }
        let text = signed(self, " {");
        self.line(&text);
        self.block(body);
        self.line("}");
    }

    fn block(&mut self, stmts: &[Stmt]) {
        self.indent += 2;
        for s in stmts {
            self.stmt(s);
        }
        self.indent -= 2;
    }

    fn stmt(&mut self, s: &Stmt) {
        match s {
            Stmt::Local {
                keyword,
                ty,
                name,
                value,
            } => {
                let mut head = keyword.to_string();
                for part in ty.iter().chain([name]) {
                    if !head.is_empty() {
                        head.push(' ');
                    }
                    head.push_str(part);
                }
                match value {
                    None => self.line(&format!("{head};")),
                    Some(e) => self.assigned(&head, "=", e),
                }
            }
            Stmt::Function(f) => self.function(f),
            Stmt::Assign { target, value } => {
                let target = self.expr(target, 0, self.indent);
                self.assigned(&target, "=", value);
            }
            Stmt::Default { target, value } => {
                let target = self.expr(target, 0, self.indent);
                self.assigned(&target, "??=", value);
            }
            Stmt::Expr(e) => {
                let text = self.expr(e, 0, self.indent);
                self.line(&format!("{text};"));
            }
            Stmt::If { cond, then, els } => {
                let cond = self.expr(cond, 4, self.indent);
                self.line(&format!("if ({cond}) {{"));
                self.block(then);
                self.els(els);
            }
            Stmt::While { label, cond, body } => {
                self.label(label);
                let cond = self.expr(cond, 7, self.indent);
                self.line(&format!("while ({cond}) {{"));
                self.block(body);
                self.line("}");
            }
            Stmt::DoWhile { label, body, cond } => {
                self.label(label);
                self.line("do {");
                self.block(body);
                let cond = self.expr(cond, 9, self.indent);
                self.line(&format!("}} while ({cond});"));
            }
            Stmt::Switch { scrutinee, cases } => {
                let scrutinee = self.expr(scrutinee, 8, self.indent);
                self.line(&format!("switch ({scrutinee}) {{"));
                self.indent += 2;
                for (labels, body) in cases {
                    // An empty body falls through to the next case's.
                    for (i, l) in labels.iter().enumerate() {
                        let l = self.expr(l, 5, self.indent);
                        let empty = i + 1 == labels.len() && body.is_empty();
                        self.line(&format!("case {l}:"));
                        if empty {
                            self.line("  break;");
                        }
                    }
                    if labels.is_empty() {
                        if body.is_empty() {
                            continue;
                        }
                        self.line("default:");
                    }
                    self.block(body);
                }
                self.indent -= 2;
                self.line("}");
            }
            Stmt::Break(label) => self.jump("break", label),
            Stmt::Continue(label) => self.jump("continue", label),
            Stmt::Return(None) => self.line("return;"),
            Stmt::Return(Some(e)) => {
                let text = self.expr(e, 7, self.indent);
                self.line(&format!("return {text};"));
            }
            Stmt::Yield(e) => {
                let text = self.expr(e, 6, self.indent);
                self.line(&format!("yield {text};"));
            }
            Stmt::Rethrow => self.line("rethrow;"),
            Stmt::Try { body, catch } => {
                self.line("try {");
                self.block(body);
                let var = match (&catch.var, &catch.trace) {
                    (Some(var), Some(trace)) => format!(" catch ({var}, {trace})"),
                    (Some(var), None) => format!(" catch ({var})"),
                    (None, _) => String::new(),
                };
                self.line(&format!("}} on {}{var} {{", catch.ty));
                self.block(&catch.body);
                self.line("}");
            }
            Stmt::Block(body) => {
                self.line("{");
                self.block(body);
                self.line("}");
            }
        }
    }

    fn jump(&mut self, word: &str, label: &Option<String>) {
        match label {
            Some(l) => self.line(&format!("{word} {l};")),
            None => self.line(&format!("{word};")),
        }
    }

    fn label(&mut self, label: &Option<String>) {
        if let Some(l) = label {
            self.line(&format!("{l}:"));
        }
    }

    /// An `if`'s `else`, or what ends it: one `if` in it goes on its line.
    fn els(&mut self, els: &[Stmt]) {
        match els {
            [] => self.line("}"),
            [Stmt::If { cond, then, els }] => {
                let cond = self.expr(cond, 11, self.indent);
                self.line(&format!("}} else if ({cond}) {{"));
                self.block(then);
                self.els(els);
            }
            _ => {
                self.line("} else {");
                self.block(els);
                self.line("}");
            }
        }
    }

    /// An operand, in parentheses where it binds less tightly than `least`.
    fn operand(&self, e: &Expr, least: u8, column: usize, indent: usize) -> String {
        match e.precedence() < least {
            true => format!("({})", self.expr(e, column + 1, indent)),
            false => self.expr(e, column, indent),
        }
    }

    /// An expression's text, which starts `column` columns into a line
    /// indented by `self.indent`, and whose further lines are indented
    /// from `indent`.
    fn expr(&self, e: &Expr, column: usize, indent: usize) -> String {
        if let Some(text) = self.flat(e)
            && (self.one_line || self.indent + column + text.chars().count() < WIDTH)
        {
            return text.to_string();
        }
        self.laid_out(e, column, indent)
    }

    /// [`Self::expr`], of one that doesn't fit on its line, or for
    /// [`Self::flat`].
    fn laid_out(&self, e: &Expr, column: usize, indent: usize) -> String {
        match e {
            Expr::Name(n) => n.clone(),
            Expr::Int(n) => n.to_string(),
            Expr::Float(x) => float(*x),
            Expr::Str(s) => string(s),
            Expr::Bool(b) => b.to_string(),
            Expr::Null => "null".into(),
            Expr::Interpolated(holes) => self.interpolated(holes, indent),
            Expr::Member(of, name) => {
                let of = self.operand(of, POSTFIX, column, indent);
                format!("{of}.{name}")
            }
            Expr::Index(of, i) => {
                let of = self.operand(of, POSTFIX, column, indent);
                let i = self.expr(i, column + width(&of) + 1, indent);
                format!("{of}[{i}]")
            }
            Expr::SetIndex(of, i, v) => {
                let of = self.operand(of, POSTFIX, column, indent);
                let i = self.expr(i, column + width(&of) + 1, indent);
                let v = self.expr(v, column + width(&of) + width(&i) + 5, indent);
                format!("{of}[{i}] = {v}")
            }
            Expr::NotNull(e) => format!("{}!", self.operand(e, POSTFIX, column, indent)),
            Expr::Unary(op, e) => {
                let text = self.operand(e, PREFIX, column + 1, indent);
                match op {
                    // `- -x`, as `--x` would decrement.
                    Unary::Neg if text.starts_with('-') => format!("-({text})"),
                    Unary::Neg => format!("-{text}"),
                    Unary::Not => format!("!{text}"),
                    Unary::BitNot => format!("~{text}"),
                }
            }
            Expr::Await(e) => {
                format!("await {}", self.operand(e, PREFIX, column + 6, indent))
            }
            Expr::Throw(e) => format!("throw {}", self.expr(e, column + 6, indent)),
            Expr::Cast(e, ty) => {
                let e = self.operand(e, RELATIONAL + 1, column, indent);
                format!("{e} as {ty}")
            }
            Expr::Is(e, ty, positive) => {
                let e = self.operand(e, RELATIONAL + 1, column, indent);
                format!("{e} is{} {ty}", if *positive { "" } else { "!" })
            }
            Expr::Bin(op, ..) => {
                let mut parts = Vec::new();
                chain(*op, e, &mut parts);
                let least = op.precedence();
                if self.one_line || !matches!(op, Bin::And | Bin::Or | Bin::Coalesce | Bin::Add) {
                    return self.joined(*op, &parts, least, column, indent, " ");
                }
                let pad = format!("\n{}", " ".repeat(indent + 4));
                match op {
                    Bin::Coalesce => self.joined_before(*op, &parts, least, indent, &pad),
                    _ => self.joined(*op, &parts, least, column, indent + 4, &pad),
                }
            }
            Expr::Cond { cond, then, els } => {
                let c = self.operand(cond, CONDITIONAL + 1, column, indent);
                if self.one_line {
                    let t = self.operand(then, CONDITIONAL, column, indent);
                    let f = self.operand(els, CONDITIONAL, column, indent);
                    return format!("{c} ? {t} : {f}");
                }
                let pad = " ".repeat(indent + 4);
                let inner = indent + 4;
                // Each branch on its own line, as the operand it is.
                let t = self.operand(then, CONDITIONAL, 6, inner);
                let f = self.operand(els, CONDITIONAL, 6, inner);
                format!("{c}\n{pad}? {t}\n{pad}: {f}")
            }
            Expr::Call(f, args) => {
                let f = self.operand(f, POSTFIX, column, indent);
                self.list(&f, "(", args, ")", column, indent)
            }
            Expr::List {
                constant,
                item,
                items,
            } => {
                let constant = if *constant { "const " } else { "" };
                self.list(
                    &format!("{constant}<{item}>"),
                    "[",
                    items,
                    "]",
                    column,
                    indent,
                )
            }
            Expr::Closure {
                params,
                marker,
                body,
            } => {
                let head = format!("({})", params.join(", "));
                let marker = marker.text();
                match body {
                    Body::Expr(e) => {
                        let at = column + width(&head) + marker.len() + 4;
                        let e = self.expr(e, at, indent);
                        format!("{head} {marker}=> {e}")
                    }
                    Body::Block(stmts) if stmts.is_empty() => format!("{head} {marker}{{}}"),
                    // No text on one line.
                    Body::Block(_) if self.one_line => "\n".into(),
                    Body::Block(stmts) => {
                        let mut inner = self.inner(indent);
                        inner.block(stmts);
                        format!("{head} {marker}{{\n{}{}}}", inner.out, " ".repeat(indent))
                    }
                }
            }
        }
    }

    /// Operands of one operator, `between` after each but the last.
    fn joined(
        &self,
        op: Bin,
        parts: &[&Expr],
        least: u8,
        column: usize,
        indent: usize,
        between: &str,
    ) -> String {
        let mut out = String::new();
        for (i, part) in parts.iter().enumerate() {
            // Left to right: a right operand of the same operator, or a
            // comparison's either, is in parentheses.
            let least = match i {
                0 if !matches!(least, 7 | RELATIONAL) => least,
                _ => least + 1,
            };
            if i > 0 {
                out.push_str(&format!(" {}{between}", op.text()));
            }
            let at = match out.contains('\n') {
                true => 0,
                false => column + width(&out),
            };
            out.push_str(&self.operand(part, least, at, indent));
        }
        out
    }

    /// As [`Self::joined`], but breaking before the operator.
    fn joined_before(
        &self,
        op: Bin,
        parts: &[&Expr],
        least: u8,
        indent: usize,
        before: &str,
    ) -> String {
        let parts: Vec<String> = (parts.iter().enumerate())
            .map(|(i, part)| self.operand(part, least + u8::from(i > 0), 0, indent + 4))
            .collect();
        parts.join(&format!("{before}{} ", op.text()))
    }

    /// `HEAD(a, b)`: on one line where it fits, its last argument's lines
    /// aside where that's a function with a body, else an argument a
    /// line, a comma after each.
    fn list(
        &self,
        head: &str,
        open: &str,
        args: &[Expr],
        close: &str,
        column: usize,
        indent: usize,
    ) -> String {
        let start = column + head.lines().last().map_or(0, width) + open.len();
        // On one line; or but for its last argument's lines, where that's a
        // function with a body, whose first is its parameters'. A name
        // alone isn't worth a line of its own.
        let hugs = match args.split_last() {
            _ if self.one_line => true,
            None | Some((Expr::Name(_), [])) => true,
            // Nor is a short one, as `32`.
            Some((only, [])) if self.flat(only).is_some_and(|t| t.len() <= 4) => true,
            Some((last, rest)) => {
                let before = (rest.iter())
                    .try_fold(start, |at, a| Some(at + self.flat(a)?.chars().count() + 2));
                let first = match last {
                    Expr::Closure {
                        params,
                        marker,
                        body: Body::Block(b),
                    } if !b.is_empty() => {
                        Some(params.join(", ").chars().count() + marker.text().len() + 4)
                    }
                    _ => None,
                };
                matches!((before, first), (Some(at), Some(first))
                    if self.indent + at + first < WIDTH)
            }
        };
        if hugs {
            let mut text = format!("{head}{open}");
            let mut at = start;
            for (i, a) in args.iter().enumerate() {
                if i > 0 {
                    text.push_str(", ");
                    at += 2;
                }
                let arg = self.expr(a, at, indent);
                at += arg.chars().count();
                text.push_str(&arg);
            }
            text.push_str(close);
            return text;
        }
        let pad = " ".repeat(indent);
        let mut out = format!("{head}{open}");
        let inner = self.inner(indent + 2);
        for a in args {
            out.push_str(&format!("\n{pad}  {},", inner.expr(a, 0, indent + 2)));
        }
        out.push_str(&format!("\n{pad}{close}"));
        out
    }

    fn interpolated(&self, holes: &[Hole], indent: usize) -> String {
        let mut out = String::from("'");
        for (i, hole) in holes.iter().enumerate() {
            match hole {
                Hole::Text(s) => escape_into(&mut out, s),
                Hole::Expr(Expr::Name(n)) if plain_name(n) && !continues(holes.get(i + 1)) => {
                    out.push('$');
                    out.push_str(n);
                }
                Hole::Expr(e) => {
                    // Never broken, as a string is one line.
                    let text = match self.flat(e) {
                        Some(text) => text.to_string(),
                        None => self.expr(e, 0, indent),
                    };
                    out.push_str(&format!("${{{text}}}"));
                }
            }
        }
        out.push('\'');
        out
    }
}

/// The operands of a chain of one left-associative operator.
fn chain<'e>(op: Bin, e: &'e Expr, parts: &mut Vec<&'e Expr>) {
    match e {
        Expr::Bin(o, a, b) if *o == op && !matches!(op.precedence(), 7 | RELATIONAL) => {
            chain(op, a, parts);
            parts.push(b);
        }
        Expr::Bin(o, a, b) if *o == op => parts.extend([&**a, &**b]),
        _ => parts.push(e),
    }
}

fn width(text: &str) -> usize {
    text.lines().last().map_or(0, |l| l.chars().count())
}

/// Whether a name can follow a `$` alone in a string.
fn plain_name(name: &str) -> bool {
    !name.is_empty()
        && !name.starts_with(|c: char| c.is_ascii_digit())
        && name.chars().all(|c| c.is_ascii_alphanumeric() || c == '_')
}

/// Whether what follows a name would be read as more of it.
fn continues(next: Option<&Hole>) -> bool {
    matches!(next, Some(Hole::Text(s))
        if s.starts_with(|c: char| c.is_ascii_alphanumeric() || c == '_'))
}

/// A `double`'s literal.
pub fn float(x: f64) -> String {
    if x.is_nan() {
        "double.nan".into()
    } else if x.is_infinite() {
        match x > 0.0 {
            true => "double.infinity".into(),
            false => "double.negativeInfinity".into(),
        }
    } else {
        format!("{x:?}")
    }
}

/// A string's literal, in single quotes.
pub fn string(s: &str) -> String {
    let mut out = String::from("'");
    escape_into(&mut out, s);
    out.push('\'');
    out
}

fn escape_into(out: &mut String, s: &str) {
    for c in s.chars() {
        match c {
            '\\' => out.push_str("\\\\"),
            '\'' => out.push_str("\\'"),
            '$' => out.push_str("\\$"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            // Controls, and what's invisible or changes the order of what
            // follows it.
            c if c.is_control()
                || matches!(c, '\u{ad}' | '\u{61c}' | '\u{200b}'..='\u{200f}'
                    | '\u{2028}'..='\u{202e}' | '\u{2060}'..='\u{206f}' | '\u{feff}') =>
            {
                out.push_str(&format!("\\u{{{:X}}}", c as u32));
            }
            c => out.push(c),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn n(s: &str) -> Expr {
        Expr::name(s)
    }

    #[test]
    fn parentheses() {
        let add = Expr::bin(Bin::Add, n("a"), n("b"));
        let cases = [
            (
                add.clone().method("toSigned", vec![Expr::Int(32)]),
                "(a + b).toSigned(32)",
            ),
            (Expr::bin(Bin::Sub, n("a"), add.clone()), "a - (a + b)"),
            (Expr::bin(Bin::Add, add.clone(), n("c")), "a + b + c"),
            (Expr::bin(Bin::Mul, add.clone(), n("c")), "(a + b) * c"),
            (
                Expr::bin(Bin::Eq, Expr::bin(Bin::Eq, n("a"), n("b")), n("c")),
                "(a == b) == c",
            ),
            (Expr::Int(-5).method("abs", vec![]), "(-5).abs()"),
            (Expr::Float(-0.5).member("sign"), "(-0.5).sign"),
            (Expr::Unary(Unary::Neg, Box::new(Expr::Int(-5))), "-(-5)"),
            (
                Expr::Cast(Box::new(n("x")), "T".into()).member("y"),
                "(x as T).y",
            ),
            (Expr::Await(Box::new(n("p"))).member("y"), "(await p).y"),
            (
                Expr::bin(Bin::Coalesce, n("x"), Expr::Throw(Box::new(n("e")))),
                "x ?? (throw e)",
            ),
            (
                Expr::Is(Box::new(n("x")), "T".into(), true).negated(),
                "x is! T",
            ),
            (add.negated(), "!(a + b)"),
        ];
        for (e, text) in cases {
            assert_eq!(expr_text(&e), text);
        }
    }

    #[test]
    fn strings() {
        assert_eq!(
            string("it's $5\n\u{feff}\u{7}é"),
            "'it\\'s \\$5\\n\\u{FEFF}\\u{7}é'"
        );
        let holes = |next: &str| {
            expr_text(&Expr::Interpolated(vec![
                Hole::Expr(n("x")),
                Hole::Text(next.into()),
            ]))
        };
        assert_eq!(holes(" y"), "'$x y'");
        assert_eq!(holes("y"), "'${x}y'");
        assert_eq!(float(1e21), "1e21");
        assert_eq!(float(3.0), "3.0");
    }

    #[test]
    fn breaks_long_calls() {
        let long = n("function").call(vec![Expr::Str("a".repeat(50)), Expr::Str("b".repeat(50))]);
        let (a, b) = ("a".repeat(50), "b".repeat(50));
        assert_eq!(
            expr_text(&long),
            format!("function(\n  '{a}',\n  '{b}',\n)")
        );
    }
}
