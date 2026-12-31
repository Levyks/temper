//! `enum`: a macro that makes `enum C { A, B; rest }` a class, as the
//! language docs (docs/language/builtins.md, "`enum`") have it:
//!
//! ```temper
//! class C {
//!   public static let A: C = new C(0, "A");
//!   public static let B: C = new C(1, "B");
//!   public ordinal: Int;
//!   public name: String;
//!   private constructor(ordinal: Int, name: String) { … }
//!   public @operator("==") eq(other: C): Boolean { ordinal == other.ordinal }
//!   rest
//! }
//! ```
//!
//! The class is written as Temper text with placeholders, `__enum0`, as
//! `@json`'s members are ([`crate::json`]), so that `Int` means core's
//! whatever the user's scope has; the names of the values, and the rest's
//! members, are the user's own nodes. Then it's lowered as any class is
//! ([`Settle::expand_class`]), so typing, the interpreter, and backends see
//! no enums.

use crate::builtins::{Builtin, Macro};
use crate::library::{EnumRule, Level, Library, Message};
use crate::settle::Settle;
use std::fmt::Write;
use temper_syntax::ast::{Builtin as SyntaxBuiltin, Value};
use temper_syntax::tree::{NodeId, NodeKind, Span};

/// What the generated class's placeholders stand for, in order, before
/// the enum's values.
const TYPES: [&str; 3] = ["Int", "String", "Boolean"];

impl Settle {
    /// `enum C { A, B; rest }`, `enum \word ^C header... fn { A, B; rest }`.
    /// Only `extends` may be in its header.
    pub(crate) fn expand_enum(&mut self, call: NodeId, args: &[NodeId]) -> bool {
        let [word, name, header @ .., body] = args else {
            return false;
        };
        let Some(block) = self.block_of(*body) else {
            return false;
        };
        if self.symbol_text(*word) != Some("word")
            || self.lib.tree.kind(*name) != NodeKind::LeftName
        {
            return false;
        }
        let mut supers = header.chunks(2);
        if supers.any(|c| c.len() < 2 || self.symbol_text(c[0]) != Some("super")) {
            self.error(call, Message::Enum(EnumRule::Header));
            return true;
        }
        if self.json_decorated.contains(&call) {
            // Decoded, it would be a value of its own, not one of the
            // enum's.
            self.error(call, Message::Enum(EnumRule::Json));
            return true;
        }
        let Some((first, values, rest)) = self.enum_values(block) else {
            self.error(call, Message::Enum(EnumRule::NoValues));
            return true;
        };
        let mut names: Vec<NodeId> = Vec::new();
        for value in values {
            let rule = match self.lib.name(value) {
                Some(n) if self.lib.tree.kind(value) == NodeKind::RightName => {
                    if names.iter().all(|&v| self.lib.name(v) != Some(n)) {
                        names.push(value);
                        continue;
                    }
                    EnumRule::Duplicate(self.lib.names.get(n).to_string())
                }
                _ => EnumRule::NotAName,
            };
            let span = self.lib.tree.span(value);
            self.lib.report(Level::Error, Message::Enum(rule), span);
        }
        let class = self.lib.name(*name).expect("a name node");
        let has_eq = rest.iter().any(|&m| self.declares(m, "eq"));
        let mut source = "class __enumClass {\n".to_string();
        for i in 0..names.len() {
            let value = TYPES.len() + i;
            writeln!(
                source,
                "public static let __enum{value}: __enumClass = \
                 new __enumClass({i}, __enumText{value});"
            )
            .unwrap();
        }
        source.push_str(
            "public ordinal: __enum0;\npublic name: __enum1;\n\
             private constructor(ordinal: __enum0, name: __enum1) {\n\
             this.ordinal = ordinal;\nthis.name = name;\n}\n",
        );
        if !has_eq {
            source.push_str(
                "@operator(\"==\")\npublic eq(other: __enumClass): __enum2 {\n\
                 this.ordinal == other.ordinal\n}\n",
            );
        }
        source.push_str("}\n");
        // Every node is at the enum's start, but its values' names, which
        // are where they're listed. One position is enough for the
        // constructor's parameters to be visible in its body.
        let at = self.lib.tree.span(call).start;
        let span = Span { start: at, end: at };
        let mut types = Vec::new();
        let mut subst = |lib: &mut Library, kind: NodeKind, text: &str| -> Option<NodeId> {
            if text == "__enumClass" {
                return Some(lib.add_name(kind, class, span, call));
            }
            let (index, as_text) = match text.strip_prefix("__enumText") {
                Some(index) => (index, true),
                None => (text.strip_prefix("__enum")?, false),
            };
            let index: usize = index.parse().ok()?;
            if let Some(ty) = TYPES.get(index) {
                let ty_name = lib.names.intern(ty);
                let node = lib.add_name(kind, ty_name, span, call);
                types.push((node, *ty));
                return Some(node);
            }
            let value = names[index - TYPES.len()];
            let value_name = lib.name(value).expect("a name node");
            let value_span = lib.tree.span(value);
            Some(if as_text {
                let text = lib.names.get(value_name).to_string();
                lib.add_value(Value::String(text), value_span, value)
            } else {
                lib.add_name(kind, value_name, value_span, value)
            })
        };
        let root = match self.lib.add_fragment(&source, span, call, &mut subst) {
            Ok(root) => root,
            Err(why) => unreachable!("generated enum doesn't parse ({why}): {source}"),
        };
        for (node, ty) in types {
            let symbol = self.scopes.hidden(Builtin::named(ty).expect("a builtin"));
            self.scopes.resolve(node, symbol);
        }
        // The generated `class \word ^C fn { members }`, given the enum's
        // own name, header, and other members.
        let generated = self.lib.tree.children(root)[0];
        let parts = self.lib.tree.children(generated).to_vec();
        let class_body = *parts.last().expect("a class's body");
        let class_block = self.block_of(class_body).expect("a class's block");
        let mut members = self.lib.tree.children(class_block).to_vec();
        // Doc comments before the values are the first one's.
        if !names.is_empty()
            && let Some(rems) = self.lib.doc_comments.remove(&first)
        {
            self.lib.doc_comments.insert(members[0], rems);
        }
        members.extend(rest);
        self.set_children(class_block, &members);
        let mut children = vec![parts[0], *word, *name];
        children.extend(header);
        children.push(class_body);
        self.rewrite(call, NodeKind::Call, 0, &children);
        self.expand_class(call, &children[1..], Macro::Class)
    }

    /// The first statement of an enum's block, the values it lists, and the
    /// block's other statements, any comments among them.
    fn enum_values(&self, block: NodeId) -> Option<(NodeId, Vec<NodeId>, Vec<NodeId>)> {
        let mut rest = self.lib.tree.children(block).to_vec();
        let at = rest.iter().position(|&s| !self.is_comment(s))?;
        let first = rest.remove(at);
        let values = match self.lib.tree.children(first).split_first() {
            Some((&callee, values))
                if self.lib.value(callee) == Some(&Value::Builtin(SyntaxBuiltin::Comma)) =>
            {
                values.to_vec()
            }
            _ if self.lib.value(first) == Some(&Value::Void) => return None,
            _ => vec![first],
        };
        Some((first, values, rest))
    }

    /// Whether a member of a class's block, not lowered yet, declares
    /// `name`, through its decorators.
    fn declares(&self, member: NodeId, name: &str) -> bool {
        let tree = &self.lib.tree;
        let mut stack = vec![member];
        while let Some(node) = stack.pop() {
            // Not in its body or parameters' own.
            match tree.kind(node) {
                NodeKind::Call | NodeKind::Decl => {
                    let kids = tree.children(node);
                    let callee = kids.first().and_then(|&c| self.lib.name(c));
                    if callee.is_some_and(|n| self.lib.names.get(n) == name) {
                        return true;
                    }
                    // A decorator's target is its last argument.
                    if tree.kind(node) == NodeKind::Call {
                        stack.extend(kids.last().filter(|_| kids.len() > 1));
                    }
                }
                _ => {}
            }
        }
        false
    }
}
