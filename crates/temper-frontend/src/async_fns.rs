//! `async let f(x: T): Promise<R> { … }`, and `async m(…)` in a class:
//! functions that `await`, whose callers get a promise at once.
//!
//! The parser reads the word as the decorator `@async`, and here the
//! function's body becomes what one writes by hand without it:
//!
//! ```text
//! let done# = new PromiseBuilder<R>();
//! async fn (): GeneratorResult<Empty> extends GeneratorFn {
//!   do { let value#: R = do { body }; done#.complete(value#) }
//!     orelse done#.breakPromise();
//! }
//! done#.promise
//! ```
//!
//! Each `return v` of the body's own is `done#.complete(v); return;`.
//! So the body starts in a later turn, as an `async` block does, and a
//! bubble that leaves it breaks the promise. The rest of the compiler,
//! and backends, see only the function that's left.

use crate::builtins::{Builtin, Function};
use crate::core::{FN_OUT_TYPE, FN_SUPERS_SHIFT};
use crate::library::{Level, Message};
use crate::macros::Signature;
use crate::settle::Settle;
use temper_syntax::ast::{Builtin as SyntaxBuiltin, Value};
use temper_syntax::names::NameId;
use temper_syntax::tree::{NodeId, NodeKind, Span};

/// The builtins whose block arguments are part of the function around
/// them.
const FLOW: [&str; 6] = ["if", "while", "for", "do", "when", "orelse"];

impl Settle {
    /// An `async` function's body as it runs, given its signature and the
    /// body written, or, reporting why, the body as it is.
    pub(crate) fn async_body(&mut self, sig: &Signature, body: NodeId, like: NodeId) -> NodeId {
        let promised = sig.out_type.and_then(|t| self.promised(t));
        let Some(promised) = promised else {
            let at = sig.out_type.unwrap_or(like);
            let written = sig.out_type.map(|t| {
                let span = self.lib.tree.span(t);
                self.lib.source_text(span).to_string()
            });
            let span = self.lib.tree.span(at);
            let message = Message::AsyncResult(written);
            self.lib.report(Level::Error, message, span);
            return body;
        };
        let span = self.lib.tree.span(like);
        let done = self.lib.names.temporary("done");
        let mut returns = Vec::new();
        self.own_returns(body, body, &mut returns);
        // A body that returns in its own block completes there.
        let ends = returns.iter().any(|&(_, parent)| parent == body);
        for (jump, parent) in returns {
            self.complete_and_return(jump, parent, done);
        }
        let run = match ends {
            true => body,
            // Through a local, as a branch of the value may return instead.
            false => {
                let value = self.lib.names.temporary("value");
                let left = self.lib.add_name(NodeKind::LeftName, value, span, like);
                let ty = self.lib.copy(promised);
                let hold = self.make_let(left, Some(ty), Some(body), 0, span, like);
                let read = self.lib.add_name(NodeKind::RightName, value, span, like);
                let complete = self.done_call(done, "complete", &[read], span, like);
                (self.lib).add(NodeKind::Block, span, 0, &[hold, complete], like)
            }
        };
        let broken = self.done_call(done, "breakPromise", &[], span, like);
        let run = (self.lib).add(NodeKind::Orelse, span, 0, &[run, broken], like);
        let block = self.lib.add(NodeKind::Block, span, 0, &[run], like);
        let start = self.async_block(block, span, like);

        let new = self.builtin_ref(Builtin::Function(Function::New), span, like);
        let angle = self.builtin_ref(Builtin::Function(Function::Angle), span, like);
        let builder = Builtin::named("PromiseBuilder").expect("a builtin type");
        let builder = self.builtin_ref(builder, span, like);
        let promised = self.lib.copy(promised);
        let class = (self.lib).add(NodeKind::Call, span, 0, &[angle, builder, promised], like);
        let made = (self.lib).add(NodeKind::Call, span, 0, &[new, class], like);
        let left = self.lib.add_name(NodeKind::LeftName, done, span, like);
        let make = self.make_let(left, None, Some(made), 0, span, like);
        let promise = self.done_member(done, "promise", span, like);
        let whole = self.lib.tree.span(body);
        (self.lib).add(NodeKind::Block, whole, 0, &[make, start, promise], like)
    }

    /// `R` of the type expression `Promise<R>`.
    fn promised(&self, ty: NodeId) -> Option<NodeId> {
        let tree = &self.lib.tree;
        let &[angle, promise, promised] = tree.children(ty) else {
            return None;
        };
        let is_angle = self.lib.value(angle) == Some(&Value::Builtin(SyntaxBuiltin::Angle));
        let named = (self.lib.name(promise)).is_some_and(|n| self.lib.names.get(n) == "Promise");
        (tree.kind(ty) == NodeKind::Call && is_angle && named).then_some(promised)
    }

    /// `return v` as `done.complete(v); return`, in the block it's in, so
    /// that block still never completes, or if it's not in one, in one of
    /// its own.
    fn complete_and_return(&mut self, jump: NodeId, parent: NodeId, done: NameId) {
        let span = self.lib.tree.span(jump);
        let data = self.lib.tree.data(jump);
        let (callee, value) = match *self.lib.tree.children(jump) {
            [callee, value] => (callee, value),
            // A bare `return` completes with nothing: an error, as the
            // promise is of something.
            [callee] => (callee, self.lib.add_value(Value::Void, span, jump)),
            // Malformed, which expanding it reports.
            _ => return,
        };
        let complete = self.done_call(done, "complete", &[value], span, jump);
        let leave = (self.lib).add(NodeKind::Call, span, data, &[callee], jump);
        if self.lib.tree.kind(parent) != NodeKind::Block {
            self.rewrite(jump, NodeKind::Block, 0, &[complete, leave]);
            return;
        }
        let mut children = self.lib.tree.children(parent).to_vec();
        let at = (children.iter().position(|&c| c == jump)).expect("a statement of its block");
        children.splice(at..=at, [complete, leave]);
        self.set_children(parent, &children);
    }

    /// Each `return` of a function's body not yet expanded, with the node
    /// it's in, but not those of functions in it: a block argument is one unless control flow
    /// (`if`, `orelse`, …) takes it.
    fn own_returns(&self, node: NodeId, parent: NodeId, found: &mut Vec<(NodeId, NodeId)>) {
        let tree = &self.lib.tree;
        if tree.kind(node) == NodeKind::Fn {
            return;
        }
        let children = tree.children(node);
        let is_call = tree.kind(node) == NodeKind::Call;
        let callee = (children.first().filter(|_| is_call)).and_then(|&c| self.lib.name(c));
        if callee.is_some_and(|n| self.lib.names.get(n) == "return") {
            found.push((node, parent));
        }
        // What joined calls, as `if … else …`, call is a temporary.
        let flow = callee.is_some_and(|n| {
            self.lib.names.is_temporary(n) || FLOW.contains(&self.lib.names.get(n))
        });
        for &child in children {
            if !(is_call && !flow && tree.kind(child) == NodeKind::Fun) {
                self.own_returns(child, node, found);
            }
        }
    }

    /// `async fn (): GeneratorResult<Empty> extends GeneratorFn { body }`.
    fn async_block(&mut self, body: NodeId, span: Span, like: NodeId) -> NodeId {
        let named = |text| Builtin::named(text).expect("a builtin type");
        let angle = self.builtin_ref(Builtin::Function(Function::Angle), span, like);
        let result = self.builtin_ref(named("GeneratorResult"), span, like);
        let empty = self.builtin_ref(named("Empty"), span, like);
        let out = (self.lib).add(NodeKind::Call, span, 0, &[angle, result, empty], like);
        let generator = self.builtin_ref(named("GeneratorFn"), span, like);
        let data = FN_OUT_TYPE | (1 << FN_SUPERS_SHIFT);
        let f = (self.lib).add(NodeKind::Fn, span, data, &[out, generator, body], like);
        let start = self.builtin_ref(Builtin::Function(Function::Async), span, like);
        self.lib.add(NodeKind::Call, span, 0, &[start, f], like)
    }

    /// A builtin's name, whatever is declared where it goes.
    fn builtin_ref(&mut self, builtin: Builtin, span: Span, like: NodeId) -> NodeId {
        let symbol = self.scopes.hidden(builtin);
        self.builtin_name(symbol, span, like)
    }

    /// `done.member`.
    fn done_member(&mut self, done: NameId, member: &str, span: Span, like: NodeId) -> NodeId {
        let dot = self.lib.names.intern(".");
        let dot = self.lib.add_name(NodeKind::BuiltinName, dot, span, like);
        let object = self.lib.add_name(NodeKind::RightName, done, span, like);
        let key = Value::Symbol(self.lib.names.intern(member));
        let key = self.lib.add_value(key, span, like);
        (self.lib).add(NodeKind::Call, span, 0, &[dot, object, key], like)
    }

    /// `done.method(args)`.
    fn done_call(
        &mut self,
        done: NameId,
        method: &str,
        args: &[NodeId],
        span: Span,
        like: NodeId,
    ) -> NodeId {
        let mut children = vec![self.done_member(done, method, span, like)];
        children.extend(args);
        self.lib.add(NodeKind::Call, span, 0, &children, like)
    }
}
