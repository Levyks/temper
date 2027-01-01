//! Declared errors (RFC 164; notes/tmpl/nodes.md, "Declared errors") as
//! Dart exceptions: handlers, and `throw`.
//!
//! A handler catches exactly what its body may fail with: `on NotFound
//! catch (e)`, or for several libraries' errors, `on Exception catch (e)`,
//! which throws again what isn't one of theirs. A panic is an `Error` in
//! Dart, so even a handler of core's `Error`, any `Exception`, leaves it.

use super::{R, Sink, Translator, not_yet};
use crate::tree::{Bin, Catch, Expr, Stmt};
use temper_tmpl::analysis::walk;
use temper_tmpl::{Node, NodeId};

impl Translator<'_> {
    /// An `orelse` or `catch`, each part given to the same place.
    pub(super) fn handler(&mut self, id: NodeId, place: &Sink, out: &mut Vec<Stmt>) -> R<()> {
        let p = self.p;
        let (body, fallback, local) = match p.nodes.get(id) {
            Node::OrElse { body, fallback } => (body, fallback, None),
            Node::Catch {
                local,
                body,
                fallback,
            } => (body, fallback, Some(local)),
            _ => return not_yet("a handler that isn't one"),
        };
        let types = temper_tmpl::declared_errors::handled(p, body);
        let types = (types.into_iter().map(|t| self.ty(t))).collect::<R<Vec<_>>>()?;
        let known = self.facts.clone();
        let mut tried = Vec::new();
        self.sink(body, place, &mut tried)?;
        // What the body assigned may or may not hold in the handler.
        self.facts = known.clone();
        self.forget_assigned(body);
        // Named where its block reads it, other than to throw it again.
        let mut var = local
            .filter(|&l| reads_besides_rethrow(p, fallback, l))
            .map(|l| self.name(l));
        let mut caught = Vec::new();
        let ty = match types.as_slice() {
            [one] => one.clone(),
            _ => {
                let e = match &var {
                    Some(var) => var.clone(),
                    None => self.temporary("e"),
                };
                let others = (types.iter())
                    .map(|t| Expr::Is(Box::new(Expr::name(e.clone())), t.clone(), false))
                    .reduce(|a, b| Expr::bin(Bin::And, a, b));
                if let Some(cond) = others {
                    caught.push(Stmt::If {
                        cond,
                        then: vec![Stmt::Rethrow],
                        els: Vec::new(),
                    });
                }
                var = Some(e);
                self.core_name("Exception")
            }
        };
        let outer = std::mem::replace(&mut self.catch_local, local);
        self.traces.extend(local.map(|l| (l, None)));
        let sunk = self.sink(fallback, place, &mut caught);
        self.catch_local = outer;
        let trace = local.and_then(|l| self.traces.remove(&l)).flatten();
        sunk?;
        self.facts = known;
        self.forget_assigned(id);
        out.push(Stmt::Try {
            body: super::reachable(tried),
            catch: Catch {
                ty,
                var,
                trace,
                body: super::reachable(caught),
            },
        });
        Ok(())
    }

    /// `throw e;`, or `rethrow;` for the error of the handler whose block
    /// this is, which keeps its stack trace.
    pub(super) fn throw(&mut self, value: NodeId, cause: Option<NodeId>) -> R<Stmt> {
        if let Node::Local { local } = self.p.nodes.get(value)
            && self.catch_local == Some(local)
        {
            return Ok(Stmt::Rethrow);
        }
        Ok(Stmt::Expr(self.throw_value(value, cause)?))
    }

    /// `throw e`; or for an error that a handler further out caught, which
    /// `rethrow` can't name, a throw with the stack trace it had there.
    pub(super) fn throw_value(&mut self, value: NodeId, cause: Option<NodeId>) -> R<Expr> {
        let thrown = self.thrown(value, cause)?;
        if let Node::Local { local } = self.p.nodes.get(value)
            && let Some(trace) = self.traces.get(&local).cloned()
        {
            let trace = trace.unwrap_or_else(|| self.temporary("trace"));
            self.traces.insert(local, Some(trace.clone()));
            let throws = self.core("Error").member("throwWithStackTrace");
            return Ok(throws.call(vec![thrown, Expr::name(trace)]));
        }
        Ok(Expr::Throw(Box::new(thrown)))
    }

    /// What's thrown, caused by the error that a handler is handling where
    /// it's made there.
    pub(super) fn thrown(&mut self, value: NodeId, cause: Option<NodeId>) -> R<Expr> {
        let e = self.expr(value)?;
        let Some(cause) = cause else {
            return Ok(e);
        };
        let cause = self.expr(cause)?;
        Ok(self.temper("withCause").call(vec![e, cause]))
    }
}

/// Whether a handler's block reads its local other than to throw it again
/// directly there.
fn reads_besides_rethrow(p: &temper_tmpl::Program, id: NodeId, local: temper_tmpl::DeclId) -> bool {
    let is_local = |n: NodeId| matches!(p.nodes.get(n), Node::Local { local: l } if l == local);
    let reads = |id: NodeId| {
        let mut found = false;
        walk(p, id, &mut |n| found |= is_local(n));
        found
    };
    match p.nodes.get(id) {
        Node::Throw { value, .. } if is_local(value) => false,
        // In a function or another handler's block, a read is one.
        Node::FunctionLiteral { .. } => reads(id),
        Node::OrElse { body, fallback } | Node::Catch { body, fallback, .. } => {
            reads_besides_rethrow(p, body, local) || reads(fallback)
        }
        _ => is_local(id) || (p.nodes.kids(id).iter()).any(|&k| reads_besides_rethrow(p, k, local)),
    }
}
