//! Classes and interfaces ([`super`]'s doc comment says how each is
//! written).
//!
//! A class mixes in each interface above it that has default members, the
//! farthest first, so that the member Temper would call, the nearest, is
//! the one Dart does; the rest it implements. A `sealed` interface can't
//! be mixed in, so a class extends one that has default members.
//!
//! A constructor's first statements that only set fields are its
//! initializers (`this.x`, or `: x = e`), so the fields can be `final`; a
//! field that later code sets is `late final`.

use super::{R, Translator, not_yet};
use crate::tree::{Class, Decl, Expr, Function, Member, Params, Stmt, Variable};
use std::collections::{HashMap, HashSet};
use temper_tmpl::analysis::{self, ancestors, as_super, members, nominal_decl, walk};
use temper_tmpl::declared_errors::{is_own_error_type, unchecked_args};
use temper_tmpl::{DeclId, DeclKind, Facts, Kids, Node, NodeId, Program};

/// The interfaces that can be Dart's `sealed class`es: those that Temper
/// seals, whose classes and interfaces below are all in one file with it,
/// and, where it has default members, whose classes can each extend it, as
/// no other interface above one could claim that, or has a member of the
/// same name.
pub(super) fn sealed(p: &Program, types: &HashMap<DeclId, NodeId>) -> HashSet<DeclId> {
    let tests: HashSet<DeclId> = (p.modules.iter())
        .flat_map(|m| &m.test_items)
        .filter_map(|&item| match p.nodes.get(item) {
            Node::Class { decl, .. } | Node::Interface { decl, .. } => Some(decl),
            _ => None,
        })
        .collect();
    let place = |d: DeclId| (analysis::home(p, d), tests.contains(&d));
    let mut found: HashSet<DeclId> = (types.keys().copied())
        .filter(|&d| p.decls.get(d).facts.contains(Facts::SEALED))
        .filter(|&d| {
            (types.keys()).all(|&below| {
                let under = (p.decls.supers(below).iter()).any(|&s| nominal_decl(p, s) == Some(d));
                !under || place(below) == place(d)
            })
        })
        .collect();
    loop {
        let bad = (types.keys().copied())
            .filter(|&c| p.decls.get(c).kind == DeclKind::Class)
            .find_map(|c| {
                let up: Vec<DeclId> = above(p, c);
                let sealing = (up.iter().copied())
                    .filter(|u| found.contains(u) && has_defaults(p, types, *u))
                    .collect::<Vec<_>>();
                let &first = sealing.first()?;
                let names = |d: DeclId| -> HashSet<String> {
                    (types
                        .get(&d)
                        .map(|&n| members(p, n))
                        .unwrap_or_default()
                        .iter())
                    .map(|&m| p.name(m).to_string())
                    .collect()
                };
                let own = names(first);
                let clash = (up.iter()).any(|&u| u != first && !names(u).is_disjoint(&own));
                let error = is_own_error_type(p, c);
                (sealing.len() > 1 || clash || error).then_some(first)
            });
        match bad {
            Some(d) => found.remove(&d),
            None => return found,
        };
    }
}

/// The interfaces above a class or interface, nearest first.
fn above(p: &Program, decl: DeclId) -> Vec<DeclId> {
    let mut up = ancestors(p, decl);
    up.retain(|&u| u != decl);
    up
}

/// Whether an interface has a member with a body, as far as is known:
/// another library's may.
fn has_defaults(p: &Program, types: &HashMap<DeclId, NodeId>, decl: DeclId) -> bool {
    let Some(&node) = types.get(&decl) else {
        return true;
    };
    (p.nodes.kids(node).iter()).any(|&m| matches!(p.nodes.get(m), Node::Method { .. }))
}

impl Translator<'_> {
    /// A `@fun` interface, as its function type's `typedef`.
    pub(super) fn typedef(&mut self, decl: DeclId) -> R<Decl> {
        let p = self.p;
        Ok(Decl::Typedef {
            doc: self.doc(decl)?,
            name: self.name(decl),
            generics: self.type_params(decl)?,
            ty: self.function_type(p.decls.get(decl).ty)?,
        })
    }

    /// Interface `up` as a class below it has it, with the type arguments
    /// that the class gives it.
    fn as_above(&mut self, class: DeclId, up: DeclId) -> R<String> {
        let p = self.p;
        let name = self.type_name(up);
        if p.decls.type_params(up).is_empty() {
            return Ok(name);
        }
        let Some(args) = as_super(p, p.decls.get(class).ty, up) else {
            return not_yet("a generic interface without its arguments");
        };
        let args = unchecked_args(p, up, &args);
        let texts = (args.into_iter().map(|a| self.ty(a))).collect::<R<Vec<_>>>()?;
        Ok(match texts.is_empty() {
            true => name,
            false => format!("{name}<{}>", texts.join(", ")),
        })
    }

    /// A class or interface; `value` gives a static field's value where
    /// it's made when first read.
    pub(super) fn class(
        &mut self,
        item: NodeId,
        value: &dyn Fn(DeclId) -> Option<NodeId>,
    ) -> R<Class> {
        let p = self.p;
        let (Node::Class {
            decl,
            members: kids,
        }
        | Node::Interface {
            decl,
            members: kids,
        }) = p.nodes.get(item)
        else {
            return not_yet("a type that isn't a class or interface");
        };
        let kids = p.nodes.list(kids);
        let interface = p.decls.get(decl).kind == DeclKind::Interface;
        let error = is_own_error_type(p, decl);
        self.in_type = Some(decl);
        self.member_names = (members(p, item).into_iter())
            .map(|m| self.member_name(m))
            .collect();
        let made = (|| {
            let (extends, with, implements) = self.supers(decl, interface, error)?;
            Ok(Class {
                doc: self.doc(decl)?,
                kind: match (interface, error) {
                    _ if self.whole.sealed.contains(&decl) => "sealed class",
                    (true, true) => "abstract class",
                    (true, false) => "abstract mixin class",
                    (false, _) => "final class",
                },
                name: self.name(decl),
                generics: self.type_params(decl)?,
                members: self.members(decl, kids, extends.is_none(), value)?,
                extends,
                with,
                implements,
            })
        })();
        self.in_type = None;
        self.member_names.clear();
        made
    }

    /// What a class extends, mixes in, and implements.
    #[allow(clippy::type_complexity)]
    fn supers(
        &mut self,
        decl: DeclId,
        interface: bool,
        error: bool,
    ) -> R<(Option<String>, Vec<String>, Vec<String>)> {
        let p = self.p;
        let root = temper_tmpl::declared_errors::root(p);
        let mut extends = None;
        let mut with = Vec::new();
        let mut implements = Vec::new();
        let mut taken = HashSet::new();
        if error {
            for &s in p.decls.supers(decl) {
                let Some(up) = nominal_decl(p, s) else {
                    continue;
                };
                let base = if Some(up) == root {
                    match self.temper("TemperException") {
                        Expr::Name(n) => n,
                        _ => continue,
                    }
                } else if is_own_error_type(p, up) {
                    self.as_above(decl, up)?
                } else {
                    continue;
                };
                if extends.replace(base).is_some() {
                    return not_yet("an error type with two error types above it");
                }
                taken.insert(up);
            }
        }
        if !interface {
            // The nearest last, as each hides those before it.
            for up in above(p, decl).into_iter().rev() {
                if Some(up) == root
                    || is_own_error_type(p, up)
                    || !has_defaults(p, &self.whole.type_nodes, up)
                    || temper_tmpl::qname::by_connection(p, up, crate::connected::connects_std)
                {
                    continue;
                }
                let text = self.as_above(decl, up)?;
                taken.insert(up);
                match self.whole.sealed.contains(&up) {
                    true => extends = Some(text),
                    false => with.push(text),
                }
            }
        }
        for &s in p.decls.supers(decl) {
            let Some(up) = nominal_decl(p, s) else {
                continue;
            };
            if taken.contains(&up) {
                continue;
            }
            // Core's interfaces that Dart has no type for say nothing
            // there.
            let core = temper_tmpl::qname::is_external(p, up)
                && temper_tmpl::qname::library_of(p, up) == "core";
            if core && crate::connected::lookup_type(&self.whole.qname(up)).is_none() {
                continue;
            }
            implements.push(self.ty(s)?);
        }
        Ok((extends, with, implements))
    }

    /// Whether a member is one that a type above has too.
    fn overrides(&self, owner: DeclId, member: DeclId) -> bool {
        let p = self.p;
        let property =
            |k: DeclKind| matches!(k, DeclKind::Getter | DeclKind::Setter | DeclKind::Field);
        let kind = p.decls.get(member).kind;
        if self.has(member, Facts::PRIVATE) {
            return false;
        }
        if super::is_to_string(p, member) {
            return true;
        }
        let error = temper_tmpl::declared_errors::is_below_root(p, owner);
        if error && kind == DeclKind::Getter && p.name(member) == "message" {
            return true;
        }
        above(p, owner).into_iter().any(|up| {
            (self.whole.type_nodes.get(&up)).is_some_and(|&node| {
                members(p, node).into_iter().any(|m| {
                    let k = p.decls.get(m).kind;
                    p.name(m) == p.name(member) && (k == kind || property(k) && property(kind))
                })
            })
        })
    }

    fn members(
        &mut self,
        decl: DeclId,
        kids: &[NodeId],
        constant: bool,
        value: &dyn Fn(DeclId) -> Option<NodeId>,
    ) -> R<Vec<Member>> {
        let p = self.p;
        let fields: Vec<DeclId> = (kids.iter())
            .filter_map(|&m| match p.nodes.get(m) {
                Node::Field { decl } => Some(decl),
                _ => None,
            })
            .collect();
        let ctor = kids.iter().find_map(|&m| match p.nodes.get(m) {
            Node::Method { decl, params, body }
                if p.decls.get(decl).kind == DeclKind::Constructor =>
            {
                Some((m, decl, params, body))
            }
            _ => None,
        });
        self.held_fields.clear();
        if let Some((.., body)) = ctor {
            for &f in &fields {
                let sets = analysis::most_sets(p, body, f);
                if sets > 1 && !self.has(f, Facts::VAR) {
                    let name = self.member_name(f);
                    let held = self.held_name(&format!("_{}", name.trim_start_matches('_')));
                    self.held_fields.insert(f, held);
                }
            }
        }
        // The constructor first, as it says which fields later code sets.
        let (constructor, set) = match ctor {
            Some((m, c, params, body)) => {
                let (made, set) = self.constructor(decl, &fields, constant, m, c, params, body)?;
                (made, set)
            }
            None => (None, HashSet::new()),
        };
        let mut out = Vec::new();
        for &f in &fields {
            let ty = p.decls.get(f).ty;
            if let Some(held) = self.held_fields.get(&f).cloned() {
                let text = self.ty(ty)?;
                out.push(Member::Field(Variable {
                    doc: Vec::new(),
                    overrides: false,
                    modifier: if set.contains(&f) { "" } else { "late" }.into(),
                    ty: text.clone(),
                    name: held.clone(),
                    value: None,
                }));
                out.push(Member::Method(Function {
                    doc: self.doc(f)?,
                    overrides: self.overrides(decl, f),
                    result: format!("{text} get"),
                    name: self.member_name(f),
                    body: Some(vec![Stmt::Return(Some(Expr::name(held)))]),
                    ..Function::default()
                }));
                continue;
            }
            let var = self.has(f, Facts::VAR);
            let late = !set.contains(&f) && !(var && p.types.is_nullable(ty));
            out.push(Member::Field(Variable {
                doc: self.doc(f)?,
                overrides: self.overrides(decl, f),
                modifier: match (late, var) {
                    (true, true) => "late",
                    (true, false) => "late final",
                    (false, true) => "",
                    (false, false) => "final",
                }
                .into(),
                ty: self.ty(ty)?,
                name: self.member_name(f),
                value: None,
            }));
        }
        out.extend(constructor);
        for &m in kids {
            // A std member this backend connects isn't declared.
            if temper_tmpl::qname::connected_member_node(p, m, crate::connected::connects_std) {
                continue;
            }
            let (d, params, body, fixed) = match p.nodes.get(m) {
                Node::StaticField { decl: f } => {
                    let made = self.static_field(m, f, value(f))?;
                    out.push(made);
                    continue;
                }
                Node::Method { decl: d, .. } if p.decls.get(d).kind == DeclKind::Constructor => {
                    continue;
                }
                Node::Method { decl, params, body } => (decl, params, Some(body), false),
                Node::AbstractMethod { decl, params } => (decl, params, None, false),
                Node::Function { decl, params, body } => (decl, params, Some(body), true),
                _ => continue,
            };
            let kind = p.decls.get(d).kind;
            let result = match kind {
                DeclKind::Getter => format!("{} get", self.result(d)?),
                DeclKind::Setter => "set".into(),
                _ => self.result(d)?,
            };
            let params = match kind {
                DeclKind::Getter => None,
                _ => Some(self.params(params)?),
            };
            out.push(Member::Method(Function {
                doc: self.doc(d)?,
                overrides: !fixed && self.overrides(decl, d),
                modifier: if fixed { "static " } else { "" },
                result,
                name: self.member_name(d),
                generics: self.type_params(d)?,
                params,
                body: body.map(|b| self.body(m, b)).transpose()?,
            }));
        }
        Ok(out)
    }

    /// A static field: `static final T x = value;`, or a getter of what
    /// `$init` sets.
    fn static_field(&mut self, item: NodeId, field: DeclId, value: Option<NodeId>) -> R<Member> {
        let ty = self.ty(self.p.decls.get(field).ty)?;
        let name = self.member_name(field);
        let doc = self.doc(field)?;
        if let Some(value) = value {
            self.begin(item);
            let value_node = value;
            let value = self.expr(value)?;
            let constant = (value.is_literal() && !matches!(value, Expr::List { .. }))
                || self.is_constant_object(value_node, &value);
            return Ok(Member::Field(Variable {
                doc,
                overrides: false,
                modifier: match constant {
                    true => "static const",
                    false => "static final",
                }
                .into(),
                ty,
                name,
                value: Some(value),
            }));
        }
        let Some(held) = self.storage.get(&field).cloned() else {
            return not_yet("a static field that nothing sets");
        };
        Ok(Member::Method(Function {
            doc,
            modifier: "static ",
            result: format!("{ty} get"),
            name,
            body: Some(vec![
                Stmt::Expr(Expr::name("$init").call(Vec::new())),
                Stmt::Return(Some(Expr::name(held))),
            ]),
            ..Function::default()
        }))
    }

    /// A constructor, if it says anything, and the fields that it sets
    /// before its body.
    #[allow(clippy::too_many_arguments, clippy::type_complexity)]
    fn constructor(
        &mut self,
        class: DeclId,
        fields: &[DeclId],
        constant: bool,
        item: NodeId,
        ctor: DeclId,
        params: Kids,
        body: NodeId,
    ) -> R<(Option<Member>, HashSet<DeclId>)> {
        let p = self.p;
        self.begin(item);
        let stmts = match p.nodes.get(body) {
            Node::Block { stmts } => p.nodes.list(stmts).to_vec(),
            _ => vec![body],
        };
        let uses = |d: DeclId| {
            let mut n = 0;
            walk(p, body, &mut |id| {
                n += usize::from(matches!(p.nodes.get(id),
                    Node::Local { local } | Node::Assign { local, .. } if local == d));
            });
            n
        };
        // Parameters' defaults, `let y = x ?? d`, that an initializer alone
        // uses, and the fields set first.
        let mut defaults: Vec<(DeclId, NodeId, NodeId)> = Vec::new();
        let mut sets: Vec<(DeclId, NodeId)> = Vec::new();
        let mut rest = Vec::new();
        let mut stmts = stmts.into_iter();
        for s in stmts.by_ref() {
            match p.nodes.get(s) {
                Node::Let {
                    local,
                    init: Some(init),
                } if self.is_simple_default(init) && uses(local) == 1 => {
                    defaults.push((local, init, s));
                }
                Node::SetField {
                    field,
                    object,
                    value,
                } if matches!(p.nodes.get(object), Node::This {})
                    && !sets.iter().any(|(f, _)| *f == field)
                    && self.is_initializer(value, &defaults) =>
                {
                    sets.push((field, value));
                }
                _ => {
                    rest.push(s);
                    break;
                }
            }
        }
        rest.extend(stmts);
        // Those that the body uses stay there.
        let mut kept = Vec::new();
        for (local, init, s) in defaults {
            let mut used = false;
            for &(_, value) in &sets {
                walk(p, value, &mut |n| {
                    used |= matches!(p.nodes.get(n), Node::Local { local: l } if l == local);
                });
            }
            match used {
                true => {
                    self.inlined.insert(local, init);
                }
                false => kept.push(s),
            }
        }
        kept.extend(rest);
        let mut written = self.params(params)?;
        let mut inits = Vec::new();
        for &(field, value) in &sets {
            let name = match self.held_fields.get(&field) {
                Some(held) => held.clone(),
                None => self.member_name(field),
            };
            // `this.x`, where a parameter alone gives it.
            let param = self.given(value).filter(|&d| {
                let once = uses(d) == 1;
                let same = p.decls.get(d).ty == p.decls.get(field).ty;
                once && same && self.name(d) == name && !self.has(field, Facts::PRIVATE)
            });
            if let Some(d) = param {
                let text = format!("{} {name}", self.ty(p.decls.get(d).ty)?);
                let all = written.required.iter_mut().chain(&mut written.optional);
                if let Some(at) = all.into_iter().find(|t| **t == text) {
                    *at = format!("this.{name}");
                    continue;
                }
            }
            inits.push((name, self.expr(value)?));
        }
        let mut body = Vec::new();
        self.in_order(&kept, &mut body)?;
        let mut body = super::reachable(body);
        if body.last() == Some(&Stmt::Return(None)) {
            body.pop();
        }
        self.inlined.clear();
        let set: HashSet<DeclId> = sets.iter().map(|&(f, _)| f).collect();
        let fixed = (fields.iter()).all(|f| {
            set.contains(f) && !self.has(*f, Facts::VAR) && !self.held_fields.contains_key(f)
        });
        let constant = constant
            && body.is_empty()
            && fixed
            && !fields.is_empty()
            && inits.iter().all(|(_, e)| is_constant(e));
        if constant {
            self.constants.insert(ctor);
        }
        let private = self.has(ctor, Facts::PRIVATE);
        // Dart makes one without parameters by itself.
        let nothing =
            !private && written == Params::default() && inits.is_empty() && body.is_empty();
        if nothing {
            return Ok((None, set));
        }
        let name = self.name(class);
        let made = Member::Constructor {
            doc: self.doc(ctor)?,
            constant,
            name: if private { format!("{name}._") } else { name },
            params: written,
            inits,
            body,
        };
        Ok((Some(made), set))
    }

    /// Whether a value is an object of literals by a constructor already
    /// written as a `const` one, as an enum's case is, which a host's
    /// `switch` can then name.
    fn is_constant_object(&self, value: NodeId, written: &Expr) -> bool {
        matches!(self.p.nodes.get(value), Node::New { ctor, .. } if self.constants.contains(&ctor))
            && matches!(written, Expr::Call(_, args) if args.iter().all(Expr::is_literal))
    }

    /// Whether a value is a parameter's, or else a default that does
    /// nothing else.
    fn is_simple_default(&self, init: NodeId) -> bool {
        let p = self.p;
        let Node::Coalesce { left, right } = p.nodes.get(init) else {
            return false;
        };
        matches!(p.nodes.get(left), Node::Local { local }
            if p.decls.get(local).kind == DeclKind::Param)
            && super::no_effects(p, right)
            && !super::has_statements(p, right)
            && self.is_initializer(right, &[])
    }

    /// Whether a value can be an initializer's, which can't name the
    /// object, nor have statements.
    fn is_initializer(&self, value: NodeId, defaults: &[(DeclId, NodeId, NodeId)]) -> bool {
        let p = self.p;
        let mut fits = !super::has_statements(p, value);
        walk(p, value, &mut |n| match p.nodes.get(n) {
            Node::This {} => fits = false,
            // A default's local, which goes in its place, not in a
            // function that runs later.
            Node::Local { local } => {
                fits &= p.decls.get(local).kind == DeclKind::Param
                    || defaults.iter().any(|(d, ..)| *d == local);
            }
            Node::FunctionLiteral { .. } => fits = false,
            _ => {}
        });
        fits
    }

    /// The parameter whose value, as it is, a field takes.
    fn given(&self, value: NodeId) -> Option<DeclId> {
        let p = self.p;
        let Node::Local { local } = p.nodes.get(value) else {
            return None;
        };
        match self.inlined.get(&local) {
            None => Some(local),
            Some(&init) => match p.nodes.get(init) {
                Node::Coalesce { left, right } if matches!(p.nodes.get(right), Node::Null {}) => {
                    match p.nodes.get(left) {
                        Node::Local { local } => Some(local),
                        _ => None,
                    }
                }
                _ => None,
            },
        }
    }
}

/// Whether an initializer's value is a constant where its parameters are.
fn is_constant(e: &Expr) -> bool {
    match e {
        Expr::Name(n) => n.chars().all(|c| c.is_ascii_alphanumeric() || c == '_'),
        Expr::Bin(crate::tree::Bin::Coalesce, a, b) => is_constant(a) && is_constant(b),
        e => e.is_literal(),
    }
}
