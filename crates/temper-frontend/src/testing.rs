//! Tests: `test("name") { … }` declares a test case, and `assert(c) {
//! "why" }` in one checks something, as Kotlin Temper's `TestMacro` and
//! `AssertMacro` do, over std's `testing` module.
//!
//! - `test(name, block)` is a top-level `let t#test = new Pair(name, fn
//!   (test#: Test): Void { block })`. A block with a parameter, `{ t =>
//!   … }`, keeps it, typed `Test` if untyped, and its result type, `Void`
//!   if it has none. A test may throw any error, which fails it: one
//!   without a result type of its own throws what its body does, their
//!   join ([`Settle::test_fns`]), as no source may write `throws Error`.
//!   The first test in a module also adds `let { Test } =
//!   import("std/testing")` to its file, as Kotlin does, so `Test` is in
//!   scope there.
//!   A body that awaits, not counting functions in it, runs in an `async`
//!   block instead ([`Settle::awaiting_test`]), which the test waits for.
//! - `assert(c, message)` is `t.assert(c, message)`, where `t` is the
//!   nearest enclosing function's parameter named `test` or typed `Test`.
//!   Without a message, it's `"expected c"`, from the source text, or for
//!   `assert(a == b)`, `do { let a# = a; let b# = b; t.assert(a# == b#, fn
//!   { "expected a == (${b#}) not (${a#})" }) }`, or the plain message
//!   where `a` or `b` has no `toString()`, once typing knows.
//! - Each module with tests gets an expression of them, `Test([t#test,
//!   …])`, std's `Test` class and the tests
//!   ([`crate::settle::SettledModule::tests`]), which
//!   [`crate::interp::run_tests`] runs after the program, a test at a
//!   time, each with a `Test` of its own.

use crate::builtins::{Builtin, Function, Macro};
use crate::core::{self, FN_OUT_TYPE, FN_SUPERS_SHIFT, LET_INIT, LET_TYPE, ORELSE_CATCH};
use crate::library::{Message, ModuleId};
use crate::scope::{ScopeId, ScopeKind, SymbolId};
use crate::settle::Settle;
use temper_syntax::ast::Value;
use temper_syntax::names::NameId;
use temper_syntax::tree::{NodeId, NodeKind, Span};

/// The builtins whose block arguments are part of the function around
/// them.
pub(crate) const FLOW: [&str; 7] = ["if", "while", "for", "do", "when", "orelse", "catch"];

/// What [`Settle::own_jumps`] finds.
#[derive(Default)]
struct Jumps {
    first_await: Option<NodeId>,
    /// Each with the node it's in.
    returns: Vec<(NodeId, NodeId)>,
}

impl Settle {
    /// `test(name) { … }`, at a module's top level.
    pub(crate) fn expand_test(&mut self, call: NodeId, scope: ScopeId, args: &[NodeId]) -> bool {
        let [name, body] = *args else { return false };
        if self.lib.tree.kind(body) != NodeKind::Fun {
            return false;
        }
        let module = self
            .modules
            .iter()
            .position(|&s| s == scope)
            .map(|m| ModuleId(m as u32));
        let root = self
            .lib
            .files
            .iter()
            .map(|f| f.root)
            .find(|&r| self.lib.tree.children(r).contains(&call));
        let (Some(module), Some(root)) = (module, root) else {
            self.error(
                call,
                Message::Unsupported("tests outside the top level".into()),
            );
            return true;
        };
        if self.repl_scopes.contains(&scope) && !self.repl_tests {
            self.error(call, Message::TestsInRepl);
            return true;
        }
        let span = self.lib.tree.span(call);
        let f = match self.block_of(body) {
            Some(block) => {
                let test = self.lib.names.temporary("test");
                let block = self.awaiting_test(block, test, call);
                let param = self.lib.add_name(NodeKind::LeftName, test, span, call);
                let ty = self.test_type(span, call);
                let param = self.make_let(param, Some(ty), None, 0, span, call);
                let result = self.test_result(span, call);
                let data = 1 | FN_OUT_TYPE;
                let f = (self.lib).add(NodeKind::Fn, span, data, &[param, result, block], call);
                self.test_fns.insert(f);
                f
            }
            None => {
                self.lower_fun(body);
                if self.lib.tree.kind(body) != NodeKind::Fn {
                    return true;
                }
                let params = core::fn_parts(&self.lib.tree, body).0;
                if let Some(&param) = params.first() {
                    let (left, ty, init) = core::let_parts(&self.lib.tree, param);
                    if let Some(test) = self.lib.name(left)
                        && let Some(block) = core::fn_parts(&self.lib.tree, body).2
                    {
                        let awaiting = self.awaiting_test(block, test, call);
                        let mut children = self.lib.tree.children(body).to_vec();
                        *children.last_mut().expect("a body") = awaiting;
                        self.set_children(body, &children);
                    }
                    if ty.is_none() {
                        let ty = self.test_type(span, call);
                        let flags = self.lib.tree.data(param) & !(LET_TYPE | LET_INIT);
                        let (children, data) = Self::let_layout(left, Some(ty), init, flags);
                        self.rewrite(param, NodeKind::Let, data, &children);
                    }
                }
                if core::fn_parts(&self.lib.tree, body).1.is_none() {
                    let result = self.test_result(span, call);
                    let mut children = self.lib.tree.children(body).to_vec();
                    let at = core::type_params(&self.lib.tree, body).len() + params.len();
                    children.insert(at, result);
                    let data = self.lib.tree.data(body) | FN_OUT_TYPE;
                    self.rewrite(body, NodeKind::Fn, data, &children);
                    self.test_fns.insert(body);
                }
                body
            }
        };
        let new = self.scopes.hidden(Builtin::Function(Function::New));
        let new = self.builtin_name(new, span, call);
        let pair = Builtin::named("Pair").unwrap();
        let pair = self.builtin_name(self.scopes.hidden(pair), span, call);
        let case = self
            .lib
            .add(NodeKind::Call, span, 0, &[new, pair, name, f], call);
        let left = self.lib.names.temporary("test");
        let left = self.lib.add_name(NodeKind::LeftName, left, span, call);
        self.rewrite(call, NodeKind::Let, LET_INIT, &[left, case]);
        self.tests.push((module, left));
        if !self.test_runners.iter().any(|&(m, _)| m == module) {
            // In a REPL input, whose top-level `let`s are visible from
            // their end, the import is visible all through it.
            let span = match self.repl_scopes.contains(&scope) {
                true => {
                    let at = self.lib.tree.span(root).start;
                    Span { start: at, end: at }
                }
                false => span,
            };
            let runner = self.import_testing(root, span, call);
            self.test_runners.push((module, runner));
        }
        true
    }

    /// A test's body, `block`, where it awaits, runs in an `async` block,
    /// `test` being its `Test`:
    ///
    /// ```text
    /// let t# = test;
    /// t#.beginAwaiting();
    /// async fn (): GeneratorResult<Empty> extends GeneratorFn {
    ///   do { block; t#.endAwaiting(null) }
    ///     catch (e#) { t#.endAwaiting(e#.message) }
    /// }
    /// ```
    ///
    /// Each `return` in it is `do { t#.endAwaiting(null); return }`. What
    /// fails in the body leaves the test, so it needs its `try` as if
    /// that `catch` weren't there ([`Settle::async_bodies`]). A body that
    /// doesn't await is as it is.
    fn awaiting_test(&mut self, block: NodeId, test: NameId, call: NodeId) -> NodeId {
        let mut jumps = Jumps::default();
        self.own_jumps(block, block, &mut jumps);
        let Some(first) = jumps.first_await else {
            return block;
        };
        let span = self.lib.tree.span(first);
        let held = self.lib.names.temporary("t");
        let left = self.lib.add_name(NodeKind::LeftName, held, span, call);
        let right = self.lib.add_name(NodeKind::RightName, test, span, call);
        let hold = self.make_let(left, None, Some(right), 0, span, call);
        let begin = self.test_call(held, "beginAwaiting", None, span, call);
        for (jump, parent) in jumps.returns {
            let none = self.lib.add_value(Value::Null, span, call);
            let end = self.test_call(held, "endAwaiting", Some(none), span, call);
            let data = self.lib.tree.data(jump);
            let children = self.lib.tree.children(jump).to_vec();
            let jump_span = self.lib.tree.span(jump);
            let again = (self.lib).add(NodeKind::Call, jump_span, data, &children, jump);
            if self.lib.tree.kind(parent) != NodeKind::Block {
                self.rewrite(jump, NodeKind::Block, 0, &[end, again]);
                continue;
            }
            // In the block it's in, which so still never completes.
            let mut children = self.lib.tree.children(parent).to_vec();
            let at = children.iter().position(|&c| c == jump);
            let at = at.expect("a statement of its block");
            children.splice(at..=at, [end, again]);
            self.set_children(parent, &children);
        }
        let none = self.lib.add_value(Value::Null, span, call);
        let end = self.test_call(held, "endAwaiting", Some(none), span, call);
        let run = self.lib.add(NodeKind::Block, span, 0, &[block, end], call);
        let error = self.lib.names.temporary("e");
        let message = self.member_of(error, "message", span, call);
        let failed = self.test_call(held, "endAwaiting", Some(message), span, call);
        let run = self.catch_all(run, error, failed, span, call);
        let body = self.lib.add(NodeKind::Block, span, 0, &[run], call);
        let start = self.async_call(body, span, call);
        let whole = self.lib.tree.span(block);
        (self.lib).add(NodeKind::Block, whole, 0, &[hold, begin, start], call)
    }

    /// `async fn (): GeneratorResult<Empty> extends GeneratorFn { body }`.
    pub(crate) fn async_call(&mut self, body: NodeId, span: Span, like: NodeId) -> NodeId {
        let name = |s: &mut Self, b: Builtin| {
            let symbol = s.scopes.hidden(b);
            s.builtin_name(symbol, span, like)
        };
        let named = |text| Builtin::named(text).expect("a builtin type");
        let angle = name(self, Builtin::Function(Function::Angle));
        let result = name(self, named("GeneratorResult"));
        let empty = name(self, named("Empty"));
        let out = [angle, result, empty];
        let out = self.lib.add(NodeKind::Call, span, 0, &out, like);
        let generator = name(self, named("GeneratorFn"));
        let data = FN_OUT_TYPE | (1 << FN_SUPERS_SHIFT);
        let f = (self.lib).add(NodeKind::Fn, span, data, &[out, generator, body], like);
        let start = name(self, Builtin::Function(Function::Async));
        self.lib.add(NodeKind::Call, span, 0, &[start, f], like)
    }

    /// `test.method()`, or `test.method(arg)`.
    fn test_call(
        &mut self,
        test: NameId,
        method: &str,
        arg: Option<NodeId>,
        span: Span,
        like: NodeId,
    ) -> NodeId {
        let mut children = vec![self.member_of(test, method, span, like)];
        children.extend(arg);
        self.lib.add(NodeKind::Call, span, 0, &children, like)
    }

    /// `object.member`, of a local.
    pub(crate) fn member_of(
        &mut self,
        object: NameId,
        member: &str,
        span: Span,
        like: NodeId,
    ) -> NodeId {
        let dot = self.lib.names.intern(".");
        let dot = self.lib.add_name(NodeKind::BuiltinName, dot, span, like);
        let object = self.lib.add_name(NodeKind::RightName, object, span, like);
        let key = Value::Symbol(self.lib.names.intern(member));
        let key = self.lib.add_value(key, span, like);
        (self.lib).add(NodeKind::Call, span, 0, &[dot, object, key], like)
    }

    /// `body catch (error) { handler }` around the whole body of an `async`
    /// function or test, which nobody wrote ([`Settle::async_bodies`]).
    pub(crate) fn catch_all(
        &mut self,
        body: NodeId,
        error: NameId,
        handler: NodeId,
        span: Span,
        like: NodeId,
    ) -> NodeId {
        let caught = self.scopes.hidden(Builtin::Function(Function::Caught));
        let caught = self.builtin_name(caught, span, like);
        let caught = self.lib.add(NodeKind::Call, span, 0, &[caught], like);
        let left = self.lib.add_name(NodeKind::LeftName, error, span, like);
        let bind = (self.lib).add(NodeKind::Let, span, LET_INIT, &[left, caught], like);
        let handler = (self.lib).add(NodeKind::Block, span, 0, &[bind, handler], like);
        let whole = [body, handler];
        let whole = (self.lib).add(NodeKind::Orelse, span, ORELSE_CATCH, &whole, like);
        self.async_bodies.insert(whole);
        whole
    }

    /// The first `await`, and each `return`, of a function's body not yet
    /// expanded, but not those of functions in it: a block argument is one
    /// unless control flow (`if`, `orelse`, …) takes it.
    fn own_jumps(&self, node: NodeId, parent: NodeId, found: &mut Jumps) {
        let tree = &self.lib.tree;
        let children = tree.children(node);
        let callee = match tree.kind(node) {
            NodeKind::Call => children.first().and_then(|&c| self.lib.name(c)),
            NodeKind::Fn => return,
            _ => None,
        };
        // What joined calls, as `if … else …`, call is a temporary.
        let flow = callee.is_some_and(|n| {
            self.lib.names.is_temporary(n) || FLOW.contains(&self.lib.names.get(n))
        });
        match callee.map(|n| self.lib.names.get(n)) {
            Some("await") => found.first_await = found.first_await.or(Some(node)),
            Some("return") => found.returns.push((node, parent)),
            _ => {}
        }
        let is_call = tree.kind(node) == NodeKind::Call;
        for &child in children {
            if is_call && !flow && tree.kind(child) == NodeKind::Fun {
                continue;
            }
            self.own_jumps(child, node, found);
        }
    }

    /// `Void`, a test function's result type, whose errors are its
    /// body's ([`Settle::test_fns`]).
    fn test_result(&mut self, span: Span, like: NodeId) -> NodeId {
        let symbol = self.scopes.hidden(Builtin::named("Void").unwrap());
        self.builtin_name(symbol, span, like)
    }

    fn test_type(&mut self, span: Span, like: NodeId) -> NodeId {
        let name = self.lib.names.intern("Test");
        self.lib.add_name(NodeKind::RightName, name, span, like)
    }

    /// Adds `let { Test } = import("std/testing")` to the end of a file's
    /// block, returning `Test`'s name node.
    fn import_testing(&mut self, root: NodeId, span: Span, like: NodeId) -> NodeId {
        let lib = &mut self.lib;
        let mut name = |text: &str, kind| {
            let name = lib.names.intern(text);
            lib.add_name(kind, name, span, like)
        };
        let curlies = name("{}", NodeKind::BuiltinName);
        let test = name("Test", NodeKind::LeftName);
        let import = name("import", NodeKind::RightName);
        let init_key = Value::Symbol(lib.names.intern("init"));
        let init_key = lib.add_value(init_key, span, like);
        let targets = lib.add(NodeKind::Call, span, 0, &[curlies, test], like);
        let path = lib.add_value(Value::String("std/testing".into()), span, like);
        let init = lib.add(NodeKind::Call, span, 0, &[import, path], like);
        let decl = lib.add(NodeKind::Decl, span, 0, &[targets, init_key, init], like);
        let mut children = self.lib.tree.children(root).to_vec();
        children.push(decl);
        self.set_children(root, &children);
        test
    }

    /// `assert(c)` or `assert(c, message)`, in a test function.
    pub(crate) fn expand_assert(&mut self, call: NodeId, scope: ScopeId, args: &[NodeId]) -> bool {
        let (condition, message) = match *args {
            [c] => (c, None),
            [c, m] => (c, Some(m)),
            _ => return false,
        };
        let Some(test) = self.test_param(scope) else {
            self.error(call, Message::InvalidBlockContent);
            return true;
        };
        let span = self.lib.tree.span(call);
        let dot = self.lib.names.intern(".");
        let dot = self.lib.add_name(NodeKind::BuiltinName, dot, span, call);
        let object = self.builtin_name(test, span, call);
        let key = Value::Symbol(self.lib.names.intern("assert"));
        let key = self.lib.add_value(key, span, call);
        let method = self
            .lib
            .add(NodeKind::Call, span, 0, &[dot, object, key], call);
        if let Some(message) = message {
            self.rewrite(call, NodeKind::Call, 0, &[method, condition, message]);
            return true;
        }
        let text = |s: &Self, node: NodeId| s.lib.source_text(s.lib.tree.span(node)).to_string();
        let cat = self.scopes.hidden(Builtin::Function(Function::Cat));
        let cat = self.builtin_name(cat, span, call);
        let Some([actual, expected]) = self.equality(condition) else {
            let text = Value::String(format!("expected {}", text(self, condition)));
            let text = self.lib.add_value(text, span, call);
            let message = self.constant_fn(text, span, call);
            self.rewrite(call, NodeKind::Call, 0, &[method, condition, message]);
            return true;
        };
        // Kotlin's message names the left side and shows both values;
        // where one can't be shown, it's the plain one instead
        // ([`Settle::settle_assert_messages`]).
        let plain = Value::String(format!("expected {}", text(self, condition)));
        let plain = self.lib.add_value(plain, span, call);
        // `try a == b` names `a`, as `a == b` does.
        let named = self.tried_operand(actual).unwrap_or(actual);
        let before = Value::String(format!("expected {} == (", text(self, named)));
        let mut statements = Vec::new();
        let mut temporary = |s: &mut Self, value: NodeId, hint: &str| {
            let t = s.lib.names.temporary(hint);
            let left = s.lib.add_name(NodeKind::LeftName, t, span, call);
            statements.push(s.make_let(left, None, Some(value), 0, span, call));
            move |s: &mut Self| s.lib.add_name(NodeKind::RightName, t, span, call)
        };
        let actual = temporary(self, actual, "actual");
        // `null` expected, as `assert(x == null)`, is itself, with no
        // temporary that has no type of its own, and shows as `null`.
        let null = self.lib.value(expected) == Some(&Value::Null)
            || (self.lib.tree.kind(expected) == NodeKind::RightName
                && (self.lib.name(expected)).is_some_and(|n| self.lib.names.get(n) == "null"));
        let expected = (!null).then(|| temporary(self, expected, "expected"));
        let expected_value = |s: &mut Self, check: bool| match &expected {
            Some(read) => read(s),
            None if check => s.lib.add_value(Value::Null, span, call),
            None => s.lib.add_value(Value::String("null".into()), span, call),
        };
        let eq = self.scopes.hidden(Builtin::Function(Function::Eq));
        let eq = self.builtin_name(eq, span, call);
        let (a, e) = (actual(self), expected_value(self, true));
        let check = self.lib.add(NodeKind::Call, span, 0, &[eq, a, e], call);
        let shown = expected_value(self, false);
        let mut parts = vec![cat, self.lib.add_value(before, span, call), shown];
        parts.push(
            self.lib
                .add_value(Value::String(") not (".into()), span, call),
        );
        parts.push(actual(self));
        parts.push(self.lib.add_value(Value::String(")".into()), span, call));
        let text = self.lib.add(NodeKind::Call, span, 0, &parts, call);
        self.assert_messages.push((text, plain));
        let message = self.constant_fn(text, span, call);
        statements.push(
            self.lib
                .add(NodeKind::Call, span, 0, &[method, check, message], call),
        );
        self.rewrite(call, NodeKind::Block, 0, &statements);
        true
    }

    /// Once typing is done, each `assert(a == b)` message made this round
    /// that shows a value without a `toString()`, as a class's without
    /// one, or a list, becomes the plain one, `"expected a == b"`, so it
    /// translates and runs, where Kotlin Temper reports "No member
    /// toString" at the `assert`.
    pub(crate) fn settle_assert_messages(&mut self) {
        for (text, plain) in std::mem::take(&mut self.assert_messages) {
            let parts = self.lib.tree.children(text)[1..].to_vec();
            let hidden = parts.into_iter().any(|part| {
                self.lib.tree.kind(part) != NodeKind::Value
                    && (self.typing.expr(part)).is_some_and(|t| !self.has_to_string(t))
            });
            if hidden {
                let data = self.lib.tree.data(plain);
                self.rewrite(text, NodeKind::Value, data, &[]);
            }
        }
    }

    /// `fn { value }`.
    fn constant_fn(&mut self, value: NodeId, span: Span, like: NodeId) -> NodeId {
        let block = self.lib.add(NodeKind::Block, span, 0, &[value], like);
        self.lib.add(NodeKind::Fn, span, 0, &[block], like)
    }

    /// `try x`'s operand, before it's expanded, as [`Self::equality`]
    /// finds `==`'s.
    pub(crate) fn tried_operand(&self, node: NodeId) -> Option<NodeId> {
        let tree = &self.lib.tree;
        let (op, x) = match *tree.children(node) {
            [op, x] => (op, x),
            [f, op, x]
                if matches!(
                    self.lib.value(f),
                    Some(Value::Builtin(
                        temper_syntax::ast::Builtin::DesugarOperation
                    ))
                ) =>
            {
                (op, x)
            }
            _ => return None,
        };
        let is_try = tree.kind(node) == NodeKind::Call
            && tree.kind(op) == NodeKind::RightName
            && (self.lib.name(op))
                .is_some_and(|n| self.lib.names.get(n) == Builtin::Macro(Macro::Try).name());
        is_try.then_some(x)
    }

    /// `a == b`'s sides, before it's expanded.
    fn equality(&self, node: NodeId) -> Option<[NodeId; 2]> {
        let tree = &self.lib.tree;
        let (op, a, b) = match *tree.children(node) {
            [op, a, b] => (op, a, b),
            [f, op, a, b]
                if matches!(
                    self.lib.value(f),
                    Some(Value::Builtin(
                        temper_syntax::ast::Builtin::DesugarOperation
                    ))
                ) =>
            {
                (op, a, b)
            }
            _ => return None,
        };
        let is_eq = tree.kind(node) == NodeKind::Call && tree.kind(op) == NodeKind::RightName;
        (is_eq
            && self
                .lib
                .name(op)
                .is_some_and(|n| self.lib.names.get(n) == "=="))
        .then_some([a, b])
    }

    /// The nearest enclosing function's parameter named `test` (a
    /// test's own, if unnamed, has that hint) or typed `Test`.
    fn test_param(&self, scope: ScopeId) -> Option<SymbolId> {
        let tree = &self.lib.tree;
        let mut at = Some(scope);
        while let Some(s) = at {
            let scope = self.scopes.get(s);
            at = scope.parent;
            if !matches!(scope.kind, ScopeKind::Fn | ScopeKind::LoopBody) {
                continue;
            }
            for param in core::fn_parts(tree, scope.node).0 {
                let (name, ty, _) = core::let_parts(tree, param);
                let named = |n: NodeId| self.lib.name(n).map(|n| self.lib.names.get(n));
                let typed = ty.is_some_and(|t| {
                    tree.kind(t) == NodeKind::RightName && named(t) == Some("Test")
                });
                if named(name) == Some("test") || typed {
                    return self.scopes.resolved(name);
                }
            }
        }
        None
    }

    /// A module's tests, as the names of the `let`s that hold them (each
    /// a `Pair` of the test's name and function), of those declared from
    /// the `from`th test on (as a REPL round's own), in source order: by
    /// position, files' in the order the module has them, not the order
    /// they expanded in, which depends on what settled before.
    fn module_tests(&self, module: ModuleId, from: usize) -> Vec<NodeId> {
        let mut tests: Vec<NodeId> = (self.tests[from..].iter())
            .filter(|&&(m, _)| m == module)
            .map(|&(_, t)| t)
            .collect();
        tests.sort_by_key(|&t| self.lib.tree.span(t).start);
        tests
    }

    /// A module's tests' `let`s, in source order, of those declared
    /// from the `from`th test on ([`Settle::module_tests`]).
    pub(crate) fn test_cases(&self, module: ModuleId, from: usize) -> Vec<NodeId> {
        (self.module_tests(module, from).into_iter())
            .filter_map(|t| self.scopes.symbol(self.scopes.resolved(t)?).decl)
            .collect()
    }

    /// For a module with tests, `Test([t#test, …])`, std's `Test`, which
    /// each test takes one of, and the tests: of those declared from the
    /// `from`th test on, in source order.
    pub(crate) fn test_run(&mut self, module: ModuleId, from: usize) -> Option<NodeId> {
        let &(_, runner) = self.test_runners.iter().find(|&&(m, _)| m == module)?;
        let runner = self.scopes.resolved(runner)?;
        let tests = self.module_tests(module, from);
        let span = self.lib.tree.span(*tests.first()?);
        let list = self.scopes.hidden(Builtin::Function(Function::List));
        let mut items = vec![self.builtin_name(list, span, tests[0])];
        for test in tests {
            let symbol = self.scopes.resolved(test)?;
            items.push(self.builtin_name(symbol, span, test));
        }
        let list = self.lib.add(NodeKind::Call, span, 0, &items, items[0]);
        let runner = self.builtin_name(runner, span, list);
        Some(self.lib.add(NodeKind::Call, span, 0, &[runner, list], list))
    }
}
