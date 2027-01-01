//! Functions: their signatures, and function values. A `@fun` interface is
//! a `typedef` of its function type, so a value of one is any Dart
//! function of its shape, and a conversion between two writes nothing. A
//! literal is Dart's own, `(int x) => x + 1`, or with statements,
//! `(int x) { … }`; one that a local holds is a local function.
//!
//! An `async` block is an `async` function that the runtime's `launch`
//! starts, and its awaits are Dart's own. Any other generator literal is a
//! factory of the runtime's `Generator`s, each over a `sync*` function. A
//! program that awaits in a generator it makes some other way, which
//! Dart's own forms can't, has all its generators as state machines
//! instead ([`needs_machines`]).

use super::{R, Translator, not_yet, reachable};
use crate::tree::{Body, Expr, Function, Marker, Params, Stmt};
use temper_tmpl::analysis::{self, walk_own};
use temper_tmpl::declared_errors::{converted, unchecked_type_params};
use temper_tmpl::{DeclId, DeclKind, Facts, Kids, Node, NodeId, Program, QNames, TypeId};

/// Whether a program's generators can't all be Dart's own: one that
/// awaits isn't an `async` block's literal, or an `async` block's isn't a
/// literal.
pub(crate) fn needs_machines(p: &Program) -> bool {
    let qnames = QNames::derive(p);
    let mut blocks = Vec::new();
    for i in 0..p.nodes.len() {
        let Node::CallFunction { callee, args, .. } = p.nodes.get(NodeId(i as u32)) else {
            continue;
        };
        if qnames
            .get(callee)
            .is_some_and(|q| q.to_string() == "core.async()")
        {
            match p.nodes.list(args) {
                &[arg] if generator(p, converted(p, arg)).is_some() => {
                    blocks.push(converted(p, arg));
                }
                _ => return true,
            }
        }
    }
    (0..p.nodes.len()).map(|i| NodeId(i as u32)).any(|id| {
        let Some(body) = generator(p, id) else {
            return false;
        };
        let mut awaits = false;
        walk_own(p, body, &mut |n| {
            awaits |= matches!(p.nodes.get(n), Node::Await { .. })
        });
        awaits && !blocks.contains(&id)
    })
}

/// A generator literal's body.
fn generator(p: &Program, id: NodeId) -> Option<NodeId> {
    match p.nodes.get(id) {
        Node::FunctionLiteral { decl, body, .. }
            if p.decls.get(decl).facts.contains(Facts::GENERATOR) =>
        {
            Some(body)
        }
        _ => None,
    }
}

impl Translator<'_> {
    /// A function type, `int Function(int, [int?])`, of a function type's or
    /// a `@fun` interface's signature.
    pub(super) fn function_type(&mut self, ty: TypeId) -> R<String> {
        let p = self.p;
        let sig = analysis::fun_signature(p, ty).and_then(|s| p.types.signature(s));
        let Some(sig) = sig else {
            return not_yet("a function type without a signature");
        };
        let (params, optional, result) = (sig.params.to_vec(), sig.optional.to_vec(), sig.pass);
        let names = match analysis::nominal_decl(p, ty).and_then(|d| analysis::fun_apply(p, d)) {
            Some(apply) => analysis::param_names(p, apply),
            None => Vec::new(),
        };
        let mut texts = Params::default();
        for (i, t) in params.into_iter().enumerate() {
            let mut text = self.ty(t)?;
            if let Some(name) = names.get(i).filter(|n| !n.is_empty()) {
                text = format!("{text} {}", safe(name));
            }
            match optional.get(i) {
                Some(true) => texts.optional.push(text),
                _ => texts.required.push(text),
            }
        }
        let mut all = texts.required;
        if !texts.optional.is_empty() {
            all.push(format!("[{}]", texts.optional.join(", ")));
        }
        let function = self.core_name("Function");
        Ok(format!(
            "{} {function}({})",
            self.ty(result)?,
            all.join(", ")
        ))
    }

    /// A generic declaration's type parameters, `<T extends Named>`, but not
    /// its error parameters, as exceptions are unchecked.
    pub(super) fn type_params(&mut self, decl: DeclId) -> R<String> {
        let p = self.p;
        let mut texts = Vec::new();
        for t in unchecked_type_params(p, decl) {
            let mut bounds = Vec::new();
            for &b in p.decls.supers(t) {
                // Any value but null can be a map's key.
                let key = analysis::nominal_decl(p, b)
                    .is_some_and(|d| self.whole.qname(d) == "core.type MapKey");
                let bound = if key {
                    self.core_name("Object")
                } else {
                    self.ty(b)?
                };
                if !bounds.contains(&bound) {
                    bounds.push(bound);
                }
            }
            if bounds.len() > 1 {
                let object = self.core_name("Object");
                bounds.retain(|b| *b != object);
            }
            let name = self.name(t);
            texts.push(match bounds.as_slice() {
                [] => name,
                [one] => format!("{name} extends {one}"),
                _ => {
                    return not_yet(format!(
                        "a type parameter of several bounds, {name}, as Dart's take one"
                    ));
                }
            });
        }
        Ok(match texts.is_empty() {
            true => String::new(),
            false => format!("<{}>", texts.join(", ")),
        })
    }

    /// Parameters, `T x`, those that callers may leave out last, in `[…]`:
    /// one before a required one is nullable, as its type says, but must
    /// be given.
    pub(super) fn params(&mut self, params: Kids) -> R<Params> {
        let p = self.p;
        let decls: Vec<DeclId> = (p.nodes.list(params).iter())
            .filter_map(|&n| match p.nodes.get(n) {
                Node::Param { decl } => Some(decl),
                _ => None,
            })
            .collect();
        let optional = (decls.iter().rev())
            .take_while(|&&d| self.has(d, Facts::OPTIONAL))
            .count();
        let mut out = Params::default();
        for (i, &d) in decls.iter().enumerate() {
            let text = format!("{} {}", self.ty(p.decls.get(d).ty)?, self.name(d));
            match i + optional >= decls.len() {
                true => out.optional.push(text),
                false => out.required.push(text),
            }
        }
        Ok(out)
    }

    /// A declaration's result type.
    pub(super) fn result(&mut self, decl: DeclId) -> R<String> {
        match self.p.signature(decl).map(|s| s.pass) {
            Some(pass) => self.ty(pass),
            None => Ok("void".into()),
        }
    }

    /// A declaration's Temper doc comment, its lines, and the error type
    /// that it says it throws.
    pub(super) fn doc(&mut self, decl: DeclId) -> R<Vec<String>> {
        let p = self.p;
        let doc = p.decls.get(decl).doc;
        let mut out: Vec<String> = match doc == temper_tmpl::StrId::NONE {
            true => Vec::new(),
            false => (p.strings.get(doc).trim().lines())
                .map(|l| l.trim_end().to_string())
                .collect(),
        };
        if let Some(fail) = temper_tmpl::declared_errors::declared(p, decl) {
            if !out.is_empty() {
                out.push(String::new());
            }
            out.push(format!("Throws a [{}].", self.ty(fail)?));
        }
        Ok(out)
    }

    /// A function's, method's, getter's, or setter's body, from its item.
    pub(super) fn body(&mut self, item: NodeId, body: NodeId) -> R<Vec<Stmt>> {
        self.begin(item);
        let mut stmts = self.stmts(body)?;
        // A `return` without a value that ends a function says nothing.
        if stmts.last() == Some(&Stmt::Return(None)) {
            stmts.pop();
        }
        Ok(stmts)
    }

    pub(super) fn function(&mut self, item: NodeId) -> R<Function> {
        let Node::Function { decl, params, body } = self.p.nodes.get(item) else {
            return not_yet("a function that isn't one");
        };
        Ok(Function {
            doc: self.doc(decl)?,
            result: self.result(decl)?,
            name: self.name(decl),
            generics: self.type_params(decl)?,
            params: Some(self.params(params)?),
            body: Some(self.body(item, body)?),
            ..Function::default()
        })
    }

    /// A function literal's parameters and body, as it's inside the
    /// function around it.
    fn inner(&mut self, params: Kids, body: NodeId, marker: Marker) -> R<(Params, Vec<Stmt>)> {
        let keep = self
            .facts
            .kept(|d| !self.changes(d) && !self.renamed.contains_key(&d));
        let facts = std::mem::replace(&mut self.facts, keep);
        let saved = (
            std::mem::take(&mut self.loops),
            std::mem::replace(&mut self.marker, marker),
            self.catch_local.take(),
            std::mem::take(&mut self.pre),
            std::mem::take(&mut self.hoist),
        );
        let made = (|| {
            let params = self.params(params)?;
            let mut stmts = self.stmts(body)?;
            if stmts.last() == Some(&Stmt::Return(None)) {
                stmts.pop();
            }
            Ok((params, stmts))
        })();
        self.facts = facts;
        (
            self.loops,
            self.marker,
            self.catch_local,
            self.pre,
            self.hoist,
        ) = saved;
        made
    }

    /// A literal that a local holds, as a local function.
    pub(super) fn local_function(&mut self, local: DeclId, literal: NodeId) -> R<Function> {
        let Node::FunctionLiteral { decl, params, body } = self.p.nodes.get(literal) else {
            return not_yet("a local function that isn't one");
        };
        let (params, stmts) = self.inner(params, body, Marker::Plain)?;
        Ok(Function {
            result: self.result(decl)?,
            name: self.name(local),
            params: Some(params),
            body: Some(reachable(stmts)),
            ..Function::default()
        })
    }

    pub(super) fn literal(&mut self, id: NodeId) -> R<Expr> {
        let p = self.p;
        let Node::FunctionLiteral { decl, params, body } = p.nodes.get(id) else {
            return not_yet("a function literal that isn't one");
        };
        if !self.has(decl, Facts::GENERATOR) {
            let (params, stmts) = self.inner(params, body, Marker::Plain)?;
            return Ok(closure(params, Marker::Plain, stmts));
        }
        let (params, stmts) = self.inner(params, body, Marker::SyncStar)?;
        let steps = match stmts.is_empty() {
            // Without a `yield`, still a generator, of nothing.
            true => Body::Block(Vec::new()),
            false => Body::Block(stmts),
        };
        let made = self.result(decl)?;
        let steps = Expr::Closure {
            params: Vec::new(),
            marker: Marker::SyncStar,
            body: steps,
        };
        let made = Stmt::Return(Some(Expr::name(made).call(vec![steps])));
        Ok(closure(params, Marker::Plain, vec![made]))
    }

    /// An `async` block's literal as an `async` function; `None` for
    /// another value.
    pub(crate) fn async_literal(&mut self, block: NodeId) -> R<Option<Expr>> {
        let p = self.p;
        let Node::FunctionLiteral { decl, params, body } = p.nodes.get(converted(p, block)) else {
            return Ok(None);
        };
        if !self.has(decl, Facts::GENERATOR) {
            return Ok(None);
        }
        let (params, stmts) = self.inner(params, body, Marker::Async)?;
        let mut all = params.required;
        all.extend(params.optional);
        Ok(Some(Expr::Closure {
            params: all,
            marker: Marker::Async,
            body: Body::Block(stmts),
        }))
    }

    /// A function, or a class's static one, as the code names it, to call
    /// or as a value.
    pub(super) fn function_ref(&mut self, target: DeclId) -> R<Expr> {
        let p = self.p;
        let owner = p.decls.get(target).owner;
        let of_type = p.decls.contains(owner)
            && matches!(
                p.decls.get(owner).kind,
                DeclKind::Class | DeclKind::Interface
            );
        if of_type {
            let name = self.member_name(target);
            return Ok(Expr::name(self.type_name(owner)).member(name));
        }
        let name = self.name(target);
        Ok(self.top(target, name))
    }
}

/// A function literal: `=> e` where its body is one value's `return`, or
/// one expression.
fn closure(params: Params, marker: Marker, mut stmts: Vec<Stmt>) -> Expr {
    let mut all = params.required;
    if !params.optional.is_empty() {
        all.push(format!("[{}]", params.optional.join(", ")));
    }
    let one = match stmts.as_slice() {
        [Stmt::Return(Some(_))] => true,
        [Stmt::Expr(e)] => !matches!(e, Expr::Throw(_)),
        _ => false,
    };
    let body = match (one, stmts.pop()) {
        (true, Some(Stmt::Return(Some(e)) | Stmt::Expr(e))) => Body::Expr(Box::new(e)),
        (_, last) => {
            stmts.extend(last);
            Body::Block(stmts)
        }
    };
    Expr::Closure {
        params: all,
        marker,
        body,
    }
}

/// A parameter's name in a function type, which no one names.
fn safe(name: &str) -> String {
    match crate::names::KEYWORDS.contains(&name) {
        true => format!("{name}_"),
        false => name.to_string(),
    }
}
