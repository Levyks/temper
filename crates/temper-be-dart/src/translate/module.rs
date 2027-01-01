//! A module as a file, or its tests as another: its top-level values,
//! functions, classes, and interfaces, and its top-level code.
//!
//! Each value that other code uses is top-level. One whose making has no
//! effects, in a module all of whose code is such values, is a variable
//! with that value, which Dart makes when it's first read; so, in any
//! module, is one that nothing changes, as a constant or an enum's case.
//! Another is a private variable that `$init` sets, and a getter that runs
//! `$init` first. What only the top-level code uses is a local of
//! `$init`'s.

use super::{Import, R, Translator, Whole, host, not_yet, reachable};
use crate::connected;
use crate::tree::{Decl, Expr, File, Function, Params, Stmt, Variable};
use std::collections::{HashMap, HashSet};
use temper_tmpl::analysis::{self, module_refs, module_state, walk};
use temper_tmpl::host::uses_host;
use temper_tmpl::qname::{by_connection, connected_type, is_external, library_of};
use temper_tmpl::{DeclId, DeclKind, Facts, Module, Node, NodeId, Program, TypeId};

/// What a generated file turns off: what its code says where Dart's own
/// analysis may not need it, as `e!` of what it knows isn't null; and a
/// value kept as the source has it, though nothing reads it.
const IGNORES: &[&str] = &[
    "dead_code",
    "unnecessary_cast",
    "unnecessary_non_null_assertion",
    "unnecessary_null_comparison",
    "unnecessary_type_check",
    "unused_element",
    "unused_field",
    "unused_local_variable",
];

/// What a module's files are made of.
pub struct Parts {
    pub file: File,
    /// The public file's exports, `show`'s names.
    pub exports: Vec<String>,
    /// Whether it has anything for `$init` to run, its imports' aside.
    pub tests: Option<File>,
}

/// A module's file, without `.dart`, from `lib` or `lib/src`.
pub fn module_file(p: &Program, module: DeclId) -> String {
    let d = p.decls.get(module);
    let (library, path) = match d.kind {
        DeclKind::Library => (p.name(module).to_string(), String::new()),
        _ if !d.owner.is_none() => (p.name(d.owner).to_string(), p.name(module).to_string()),
        _ => {
            let path = (p.modules.iter().find(|m| m.decl == module))
                .map_or_else(String::new, |m| m.path.clone());
            (p.library.name.clone(), path)
        }
    };
    match path.as_str() {
        "" => crate::names::snake(&library),
        path => (path.split('/').map(crate::names::snake))
            .collect::<Vec<_>>()
            .join("/"),
    }
}

/// A library's package: its config's `DartConfig` `name`, or its name in
/// snake case; std's is `temper_std`.
pub fn package_of(p: &Program, library: &str) -> String {
    package_name(library, p.metadata_of(library))
}

/// [`package_of`], given what the library's config says.
pub fn package_name(library: &str, metadata: &temper_tmpl::Metadata) -> String {
    match crate::CONFIG.get(library, metadata, "name") {
        Some(name) => name.into(),
        None => crate::names::snake(library),
    }
}

/// `to`, a path, from directory `dir`.
pub fn relative(dir: &str, to: &str) -> String {
    let dir: Vec<&str> = dir.split('/').filter(|s| !s.is_empty()).collect();
    let to: Vec<&str> = to.split('/').filter(|s| !s.is_empty()).collect();
    let common = dir.iter().zip(&to).take_while(|(a, b)| a == b).count();
    "../".repeat(dir.len() - common) + &to[common..].join("/")
}

/// The modules whose `$init` has nothing to run, nor any that it imports:
/// not another library's, which may, but for std's, whose top-level code
/// only makes values.
pub(super) fn quiet_modules(p: &Program, whole: &Whole) -> HashSet<DeclId> {
    let mut quiet = HashSet::new();
    // Each after those it imports.
    for m in &p.modules {
        let values = Values { p, whole };
        let imports = analysis::module_imports(p, m);
        let others = imports.iter().all(|i| {
            quiet.contains(&i.from)
                || is_external(p, i.from) && matches!(library_of(p, i.from), "core" | "std")
        });
        if others
            && statements(p, Some(m.init))
                .iter()
                .all(|&s| values.is_value(s))
        {
            quiet.insert(m.decl);
        }
    }
    quiet
}

fn statements(p: &Program, init: Option<NodeId>) -> Vec<NodeId> {
    match init.map(|i| (i, p.nodes.get(i))) {
        Some((_, Node::Block { stmts })) => p.nodes.list(stmts).to_vec(),
        Some((i, _)) => vec![i],
        None => Vec::new(),
    }
}

/// Which values making has no effects, so that it may wait.
struct Values<'a> {
    p: &'a Program,
    whole: &'a Whole,
}

impl Values<'_> {
    /// Whether a statement of top-level code only makes a value, without
    /// effects.
    fn is_value(&self, s: NodeId) -> bool {
        match self.p.nodes.get(s) {
            Node::InitLet { value, .. } | Node::InitStatic { value, .. } => {
                self.quiet(value, &mut Vec::new())
            }
            Node::Let {
                init: Some(_),
                local,
            } => self.whole.consoles.contains(&local),
            _ => false,
        }
    }

    /// Whether a value is made without effects, and without failing.
    fn quiet(&self, id: NodeId, making: &mut Vec<DeclId>) -> bool {
        let p = self.p;
        let here = match p.nodes.get(id) {
            // Its body runs only when it's called.
            Node::FunctionLiteral { .. } => {
                // But not one that holds a local of the top-level code.
                return analysis::captures(p, id).is_empty();
            }
            Node::BytesLit { .. } | Node::ListLit { .. } | Node::Coalesce { .. } => true,
            Node::GetModuleLet { target } => {
                !p.decls.get(target).facts.contains(Facts::VAR)
                    || self.whole.consoles.contains(&target)
            }
            Node::GetStatic { .. } => true,
            Node::New { ctor, .. } => self.quiet_constructor(ctor, making),
            Node::CallFunction {
                callee,
                may_fail: false,
                ..
            } => is_external(p, callee) && self.whole.qname(callee) == "core.getConsole()",
            Node::CallMethod {
                method,
                may_fail: false,
                ..
            } => {
                is_external(p, method)
                    && analysis::PURE_CORE.contains(&self.whole.qname(method).as_str())
            }
            _ => super::changes_nothing(p, id),
        };
        here && p.nodes.kids(id).iter().all(|&k| self.quiet(k, making))
    }

    /// Whether a constructor only sets its object's fields, to values made
    /// without effects.
    fn quiet_constructor(&self, ctor: DeclId, making: &mut Vec<DeclId>) -> bool {
        let p = self.p;
        let owner = p.decls.get(ctor).owner;
        if by_connection(p, ctor, connected::connects_std) {
            return matches!(
                self.whole.qname(ctor).as_str(),
                "core.type ListBuilder.constructor()"
                    | "core.type MapBuilder.constructor()"
                    | "core.type Map.constructor()"
                    | "core.type Pair.constructor()"
                    | "core.type StringBuilder.constructor()"
                    | "core.type BytesBuilder.constructor()"
            );
        }
        let Some(&class) = self.whole.type_nodes.get(&owner) else {
            return false;
        };
        if making.contains(&ctor) {
            return false;
        }
        let Some(&item) = (p.nodes.kids(class).iter())
            .find(|&&m| matches!(p.nodes.get(m), Node::Method { decl, .. } if decl == ctor))
        else {
            return false;
        };
        let Node::Method { body, .. } = p.nodes.get(item) else {
            return false;
        };
        making.push(ctor);
        let all = statements(p, Some(body)).iter().all(|&s| {
            let value = match p.nodes.get(s) {
                Node::SetField { object, value, .. }
                    if matches!(p.nodes.get(object), Node::This {}) =>
                {
                    value
                }
                Node::Let {
                    init: Some(value), ..
                } => value,
                _ => return false,
            };
            self.quiet_in(value, making)
        });
        making.pop();
        all
    }

    /// [`Self::quiet`], in a constructor, whose locals hold such values.
    fn quiet_in(&self, id: NodeId, making: &mut Vec<DeclId>) -> bool {
        match self.p.nodes.get(id) {
            Node::Local { .. } => true,
            Node::FunctionLiteral { .. } => true,
            _ if self.p.nodes.kids(id).is_empty() => self.quiet(id, making),
            Node::New { ctor, .. } => {
                self.quiet_constructor(ctor, making) && self.kids_quiet_in(id, making)
            }
            Node::ListLit { .. } | Node::Coalesce { .. } => self.kids_quiet_in(id, making),
            _ => super::changes_nothing(self.p, id) && self.kids_quiet_in(id, making),
        }
    }

    fn kids_quiet_in(&self, id: NodeId, making: &mut Vec<DeclId>) -> bool {
        (self.p.nodes.kids(id).iter()).all(|&k| self.quiet_in(k, making))
    }

    /// Whether nothing can change a value, so that it's the same whenever
    /// it's made: a literal, a function, or an object or list of these.
    fn frozen(&self, id: NodeId) -> bool {
        let p = self.p;
        let fixed = match p.nodes.get(id) {
            Node::FunctionLiteral { .. } => return self.quiet(id, &mut Vec::new()),
            Node::GetModuleLet { .. } | Node::BytesLit { .. } => false,
            Node::GetStatic { target } => !p.decls.get(target).facts.contains(Facts::VAR),
            Node::New { ctor, .. } => {
                let owner = p.decls.get(ctor).owner;
                self.whole.type_nodes.get(&owner).is_some_and(|&class| {
                    let fields = p.nodes.kids(class).iter();
                    let plain = |&&m: &&NodeId| match p.nodes.get(m) {
                        Node::Field { decl } => !p.decls.get(decl).facts.contains(Facts::VAR),
                        _ => true,
                    };
                    fields.filter(|m| !plain(m)).count() == 0
                }) && self.makes_frozen(ctor)
            }
            _ => true,
        };
        fixed && p.nodes.kids(id).iter().all(|&k| self.frozen(k)) && self.quiet(id, &mut Vec::new())
    }

    /// Whether a constructor sets fields only to its parameters and frozen
    /// values.
    fn makes_frozen(&self, ctor: DeclId) -> bool {
        let p = self.p;
        let Some(&class) = self.whole.type_nodes.get(&p.decls.get(ctor).owner) else {
            return false;
        };
        let mut frozen = true;
        for &m in p.nodes.kids(class) {
            if let Node::Method { decl, body, .. } = p.nodes.get(m)
                && decl == ctor
            {
                walk(p, body, &mut |n| {
                    frozen &= !matches!(
                        p.nodes.get(n),
                        Node::New { .. } | Node::CallFunction { .. } | Node::CallMethod { .. }
                    );
                });
            }
        }
        frozen
    }
}

/// How a top-level value is written.
enum Held {
    /// A variable with its value.
    Value(NodeId),
    /// A private variable, which `$init` sets, behind a getter.
    Stored,
}

impl Translator<'_> {
    /// A module's file and its tests', if it has tests.
    pub fn module(&mut self, module: &Module) -> R<Parts> {
        let p = self.p;
        self.here = module.decl;
        let parts = analysis::test_parts(p, module);
        self.test_own = parts.own.clone();
        // The init block's locals that tests use, or a test init's that
        // its tests do.
        let mut inside = HashSet::new();
        for s in
            (statements(p, Some(module.init)).into_iter()).chain(statements(p, module.test_init))
        {
            if let Node::Let { local, .. } = p.nodes.get(s) {
                inside.insert(local);
            }
        }
        self.lifted.clear();
        let mut uses = |root: NodeId| {
            walk(p, root, &mut |n| {
                if let Node::Local { local } | Node::Assign { local, .. } = p.nodes.get(n)
                    && inside.contains(&local)
                {
                    self.lifted.insert(local);
                }
            });
        };
        module.tests.iter().for_each(|&t| uses(t));
        module.test_items.iter().for_each(|&t| uses(t));
        let lifted = parts.used.iter().filter(|d| inside.contains(d));
        self.lifted.extend(lifted);

        let file = module_file(p, module.decl);
        self.in_tests = false;
        self.dir = file.rsplit_once('/').map_or("", |(d, _)| d).to_string();
        self.imports.clear();
        let used: HashSet<DeclId> = parts.used.iter().copied().collect();
        let mut decls = Vec::new();
        self.declarations(module, &module.items, Some(module.init), &used, &mut decls)?;
        let mut directives = self.directives();
        // A connected class that host code defines is the module's own to
        // others.
        let mut exports = vec!["$init".to_string()];
        let mut hosted = Vec::new();
        for &item in &module.items {
            let decl = match p.nodes.get(item) {
                Node::Function { decl, .. }
                | Node::BodilessFunction { decl, .. }
                | Node::ModuleLet { decl }
                | Node::Class { decl, .. }
                | Node::Interface { decl, .. } => decl,
                _ => continue,
            };
            if p.decls.get(decl).kind == DeclKind::Class && host::is_host_class(p, decl) {
                self.need_host(decl)?;
                hosted.push(self.name(decl));
            }
            let declared = !connected_type(p, decl, connected::connects_std);
            if self.has(decl, Facts::EXPORTED) && declared {
                exports.push(self.name(decl));
            }
        }
        if !hosted.is_empty() {
            let host = relative(&self.dir, &host::placed(&host::path(module)));
            directives.push(format!("export '{host}' show {};", hosted.join(", ")));
        }
        exports.sort();
        let tests = match module.tests.is_empty() {
            true => None,
            false => Some(self.tests(module)?),
        };
        Ok(Parts {
            file: File {
                doc: Vec::new(),
                ignores: IGNORES,
                directives,
                decls,
            },
            exports,
            tests,
        })
    }

    /// A file's imports.
    fn directives(&mut self) -> Vec<String> {
        let p = self.p;
        let mut out = Vec::new();
        for (import, prefix) in std::mem::take(&mut self.imports) {
            let uri = match import {
                Import::Runtime => "package:temper_core/temper_core.dart".to_string(),
                Import::Math => "dart:math".into(),
                Import::Core => {
                    // Naming it hides the import Dart makes by itself.
                    out.push("import 'dart:core';".into());
                    "dart:core".into()
                }
                Import::Dart(library, name) => {
                    if prefix.is_empty() {
                        out.push(format!("import 'dart:{library}' show {name};"));
                        continue;
                    }
                    format!("dart:{library}")
                }
                Import::Module(m) if is_external(p, m) => {
                    let library = library_of(p, m);
                    format!(
                        "package:{}/{}.dart",
                        package_of(p, library),
                        module_file(p, m)
                    )
                }
                Import::OwnTests => format!("{}_test.dart", leaf(&module_file(p, self.here))),
                Import::Module(m) if self.in_tests => {
                    let package = package_of(p, &p.library.name);
                    format!("package:{package}/src/{}.dart", module_file(p, m))
                }
                Import::Module(m) => {
                    format!("{}.dart", relative(&self.dir, &module_file(p, m)))
                }
                Import::Host => {
                    let module = p.modules.iter().find(|m| m.decl == self.here);
                    let path = module.map(host::path).unwrap_or_default();
                    relative(&self.dir, &host::placed(&path))
                }
                Import::Support => format!("{}_support.dart", leaf(&module_file(p, self.here))),
                Import::Test => "package:test/test.dart".into(),
            };
            out.push(format!("import '{uri}' as {prefix};"));
        }
        // Names of one library, in one import.
        let mut merged: Vec<String> = Vec::new();
        for d in out {
            if let Some((head, name)) = d.split_once(" show ")
                && let Some(last) = merged.last_mut()
                && last.starts_with(&format!("{head} show "))
            {
                last.truncate(last.len() - 1);
                last.push_str(&format!(", {name}"));
                continue;
            }
            merged.push(d);
        }
        merged
    }

    /// A part of a module, its library's or its tests': its declarations
    /// in source order, then `$init`.
    fn declarations(
        &mut self,
        module: &Module,
        items: &[NodeId],
        init: Option<NodeId>,
        outside: &HashSet<DeclId>,
        out: &mut Vec<Decl>,
    ) -> R<()> {
        let p = self.p;
        let state = module_state(p, module);
        let stmts = statements(p, init);
        // Values that classes use too.
        let mut used = state.used_by_functions.clone();
        for item in module.roots() {
            if matches!(
                p.nodes.get(item),
                Node::Class { .. } | Node::Interface { .. } | Node::Test { .. }
            ) {
                used.extend(module_refs(p, item));
            }
        }
        let values = Values {
            p,
            whole: self.whole,
        };
        let plain = stmts.iter().all(|&s| values.is_value(s));
        let set: HashMap<DeclId, NodeId> = (stmts.iter().rev())
            .filter_map(|&s| match p.nodes.get(s) {
                Node::InitLet { target, value } | Node::InitStatic { target, value } => {
                    Some((target, value))
                }
                _ => None,
            })
            .collect();
        let acts = stmts.iter().any(|&s| {
            !matches!(
                p.nodes.get(s),
                Node::InitLet { .. } | Node::InitStatic { .. } | Node::Let { .. }
            )
        });
        let holds = |target: DeclId| {
            let value = set.get(&target).copied();
            let var = p.decls.get(target).facts.contains(Facts::VAR);
            match value {
                Some(v) if plain || (!var && values.frozen(v)) => Held::Value(v),
                _ => Held::Stored,
            }
        };
        // What a variable made where it's declared reads is declared there
        // too, rather than in `$init`.
        let mut reach: Vec<DeclId> = (set.keys().copied())
            .filter(|&d| {
                p.decls.get(d).kind != DeclKind::ModuleLet
                    || self.has(d, Facts::EXPORTED)
                    || used.contains(&d)
                    || outside.contains(&d)
            })
            .collect();
        while let Some(decl) = reach.pop() {
            if let Held::Value(value) = holds(decl) {
                let reads = module_refs(p, value).into_iter();
                reach.extend(reads.filter(|&d| used.insert(d)));
            }
        }
        self.storage.clear();
        let mut made: HashSet<DeclId> = HashSet::new();
        let mut declared = Vec::new();
        for &item in items {
            let from = out.len();
            match p.nodes.get(item) {
                Node::ModuleLet { decl } if self.whole.consoles.contains(&decl) => {}
                Node::ModuleLet { decl } => {
                    let top = self.has(decl, Facts::EXPORTED)
                        || used.contains(&decl)
                        || outside.contains(&decl);
                    if !top {
                        // Set only in `$init`'s own code.
                        self.locals_of_init(decl);
                        if !state.initialized_at_top.contains(&decl) {
                            declared.push(decl);
                        }
                        continue;
                    }
                    match holds(decl) {
                        Held::Value(value) => {
                            made.insert(decl);
                            self.begin(item);
                            let v = self.variable(decl, value)?;
                            out.push(Decl::Variable(v));
                        }
                        Held::Stored => {
                            let once = state.initialized_at_top.contains(&decl);
                            self.stored(decl, once, out)?;
                        }
                    }
                }
                Node::Class { decl, members } | Node::Interface { decl, members } => {
                    // Its static fields' values.
                    for &m in p.nodes.list(members) {
                        if let Node::StaticField { decl: f } = p.nodes.get(m) {
                            match holds(f) {
                                Held::Value(_) => {
                                    made.insert(f);
                                }
                                Held::Stored => {
                                    let v = self.static_storage(decl, f)?;
                                    out.push(Decl::Variable(v));
                                }
                            }
                        }
                    }
                    if self.has(decl, Facts::FUN) {
                        let d = self.typedef(decl)?;
                        out.push(d);
                    } else if !(connected_type(p, decl, connected::connects_std)
                        || host::is_host_class(p, decl))
                    {
                        let value = |f: DeclId| match holds(f) {
                            Held::Value(v) => Some(v),
                            Held::Stored => None,
                        };
                        let c = self.class(item, &value)?;
                        out.push(Decl::Class(c));
                    }
                }
                Node::Function { decl, params, body } if uses_host(p, decl, host::NAMES) => {
                    let f = self.host_wrapper(item, decl, params, Some(body))?;
                    out.push(Decl::Function(f));
                }
                Node::Function { .. } => {
                    let f = self.function(item)?;
                    out.push(Decl::Function(f));
                }
                // std's, which the connection table has (`sendRequest`).
                Node::BodilessFunction { decl, .. }
                    if by_connection(p, decl, connected::connects_std) => {}
                Node::BodilessFunction { decl, params } => {
                    let f = self.host_wrapper(item, decl, params, None)?;
                    out.push(Decl::Function(f));
                }
                _ => {}
            }
            // An exported function of a module that does more than set
            // values runs that first.
            if let (true, Some(Decl::Function(f)), false) =
                (out.len() > from, out.last_mut(), self.in_tests)
                && acts
                && matches!(p.nodes.get(item), Node::Function { decl, .. }
                    | Node::BodilessFunction { decl, .. } if p.decls.get(decl).facts.contains(Facts::EXPORTED))
                && let Some(body) = &mut f.body
            {
                body.insert(0, Stmt::Expr(Expr::name("$init").call(Vec::new())));
            }
        }
        // The init block's locals that tests use.
        for &s in &stmts {
            if let Node::Let { local, .. } = p.nodes.get(s)
                && self.lifted.contains(&local)
            {
                self.stored(local, false, out)?;
            }
        }
        self.init(module, init, &stmts, &made, &declared, out)
    }

    /// Makes a module's value a local of `$init`'s, by its own name.
    fn locals_of_init(&mut self, decl: DeclId) {
        let name = self.name(decl);
        self.storage.insert(decl, name);
    }

    /// `final T x = value;`, or `const` for a literal.
    fn variable(&mut self, decl: DeclId, value: NodeId) -> R<Variable> {
        let var = self.has(decl, Facts::VAR);
        let value = self.expr(value)?;
        let constant = value.is_literal() && !matches!(value, Expr::List { .. });
        Ok(Variable {
            doc: self.doc(decl)?,
            overrides: false,
            modifier: match (var, constant) {
                (true, _) => "",
                (false, true) => "const",
                (false, false) => "final",
            }
            .into(),
            ty: self.ty(self.p.decls.get(decl).ty)?,
            name: self.name(decl),
            value: Some(value),
        })
    }

    /// A private variable that `$init` sets, and a getter, and for a `var`
    /// a setter, that run it first.
    fn stored(&mut self, decl: DeclId, once: bool, out: &mut Vec<Decl>) -> R<()> {
        let name = self.name(decl);
        let held = self.held_name(&format!("_{}", name.trim_start_matches('_')));
        let ty = self.ty(self.p.decls.get(decl).ty)?;
        let changes = self.has(decl, Facts::VAR) || self.whole.assigned.contains(&decl);
        out.push(Decl::Variable(Variable {
            doc: Vec::new(),
            overrides: false,
            modifier: match once && !changes {
                true => "late final",
                false => "late",
            }
            .into(),
            ty: ty.clone(),
            name: held.clone(),
            value: None,
        }));
        let run = Stmt::Expr(Expr::name("$init").call(Vec::new()));
        out.push(Decl::Function(Function {
            doc: self.doc(decl)?,
            result: format!("{ty} get"),
            name: name.clone(),
            body: Some(vec![
                run.clone(),
                Stmt::Return(Some(Expr::name(held.clone()))),
            ]),
            ..Function::default()
        }));
        if changes {
            out.push(Decl::Function(Function {
                result: "set".into(),
                name,
                params: Some(Params {
                    required: vec![format!("{ty} value")],
                    optional: Vec::new(),
                }),
                body: Some(vec![
                    run,
                    Stmt::Assign {
                        target: Expr::name(held.clone()),
                        value: Expr::name("value"),
                    },
                ]),
                ..Function::default()
            }));
        }
        self.storage.insert(decl, held);
        Ok(())
    }

    /// A name of a file's own, as near `base` as is free.
    pub(super) fn held_name(&mut self, base: &str) -> String {
        let name = (1..)
            .map(|n| match n {
                1 => base.to_string(),
                n => format!("{base}{n}"),
            })
            .find(|n| !self.is_taken(n))
            .unwrap_or_default();
        self.made.insert(name.clone());
        name
    }

    /// The variable that holds a class's static field until `$init` sets it.
    fn static_storage(&mut self, class: DeclId, field: DeclId) -> R<Variable> {
        let of = self.name(class);
        let mut chars = of.chars();
        let first: String = (chars.next().into_iter())
            .flat_map(char::to_lowercase)
            .collect();
        let member = self.member_name(field);
        let base = format!("_{first}{}_{}", chars.as_str(), member.trim_matches('_'));
        let held = self.held_name(&base);
        self.storage.insert(field, held.clone());
        Ok(Variable {
            doc: Vec::new(),
            overrides: false,
            modifier: "late final".into(),
            ty: self.ty(self.p.decls.get(field).ty)?,
            name: held,
            value: None,
        })
    }

    /// `$init`, which runs the module's top-level code once, after that of
    /// the modules it imports, and what says whether it has.
    fn init(
        &mut self,
        module: &Module,
        init: Option<NodeId>,
        stmts: &[NodeId],
        made: &HashSet<DeclId>,
        declared: &[DeclId],
        out: &mut Vec<Decl>,
    ) -> R<()> {
        let p = self.p;
        let mut body = Vec::new();
        let imports = match self.in_tests {
            true => {
                let mut own = vec![module.decl];
                own.extend(analysis::test_imports(p, module).iter().map(|i| i.from));
                own.dedup();
                own
            }
            false => (analysis::module_imports(p, module).iter().map(|i| i.from)).collect(),
        };
        // In the order that modules run, another library's first.
        let order = |m: DeclId| p.modules.iter().position(|x| x.decl == m);
        let mut imports: Vec<DeclId> = (imports.into_iter())
            .filter(|&m| !self.whole.quiet.contains(&m))
            .filter(|&m| !(is_external(p, m) && matches!(library_of(p, m), "core" | "std")))
            .collect();
        imports.sort_by_key(|&m| (order(m).is_some(), order(m), m));
        imports.dedup();
        for m in imports {
            let run = self.from(Import::Module(m), "$init");
            body.push(Stmt::Expr(run.call(Vec::new())));
        }
        if let Some(init) = init {
            self.begin(init);
            self.in_init = true;
            for &d in declared {
                let ty = self.ty(p.decls.get(d).ty)?;
                body.push(Stmt::Local {
                    keyword: "",
                    ty: Some(ty),
                    name: self.name(d),
                    value: None,
                });
            }
            let done = self.init_statements(stmts, made, &mut body);
            self.in_init = false;
            done?;
        }
        let body = reachable(body);
        if body.is_empty() && self.in_tests {
            return Ok(());
        }
        let mut doc = vec![
            "Runs this module's top-level code, once, after that of the modules".to_string(),
            "it imports.".into(),
        ];
        let body = match body.is_empty() {
            true => {
                doc = vec!["Does nothing: this module's top-level code only makes values.".into()];
                Vec::new()
            }
            false => {
                let started = self.held_name("_started");
                out.push(Decl::Variable(Variable {
                    doc: Vec::new(),
                    overrides: false,
                    modifier: String::new(),
                    ty: self.core_name("bool"),
                    name: started.clone(),
                    value: Some(Expr::Bool(false)),
                }));
                let mut all = vec![
                    Stmt::If {
                        cond: Expr::name(started.clone()),
                        then: vec![Stmt::Return(None)],
                        els: Vec::new(),
                    },
                    Stmt::Assign {
                        target: Expr::name(started),
                        value: Expr::Bool(true),
                    },
                ];
                all.extend(body);
                all
            }
        };
        out.push(Decl::Function(Function {
            doc,
            result: "void".into(),
            name: "$init".into(),
            params: Some(Params::default()),
            body: Some(body),
            ..Function::default()
        }));
        Ok(())
    }

    fn init_statements(
        &mut self,
        stmts: &[NodeId],
        made: &HashSet<DeclId>,
        out: &mut Vec<Stmt>,
    ) -> R<()> {
        let p = self.p;
        let values = Values {
            p,
            whole: self.whole,
        };
        for &s in stmts {
            match p.nodes.get(s) {
                Node::InitLet { target, .. } | Node::InitStatic { target, .. }
                    if made.contains(&target) || self.whole.consoles.contains(&target) => {}
                // A local of `$init`'s, but not one that nothing reads and
                // whose making does nothing.
                Node::InitLet { target, value } if self.is_init_local(target) => {
                    if !self.is_read(target) && values.quiet(value, &mut Vec::new()) {
                        continue;
                    }
                    self.init_local(s, target, value, out)?;
                }
                _ => self.in_order(&[s], out)?,
            }
        }
        Ok(())
    }

    pub(super) fn is_init_local(&self, decl: DeclId) -> bool {
        (self.storage.get(&decl)).is_some_and(|held| *held == self.name(decl))
    }

    fn is_read(&self, decl: DeclId) -> bool {
        self.whole.read.contains(&decl)
    }

    /// `final T x = value;`, in `$init`.
    fn init_local(&mut self, s: NodeId, decl: DeclId, value: NodeId, out: &mut Vec<Stmt>) -> R<()> {
        let hoist = self.hoists(s);
        let saved = std::mem::replace(&mut self.hoist, hoist);
        let done = (|| {
            if self.p.decls.get(decl).ty == TypeId::VOID {
                return self.sink(value, &super::Sink::Drop, out);
            }
            if self.needs_statements(value) {
                let declared = self.local(decl, None)?;
                out.push(declared);
                let target = Expr::name(self.name(decl));
                return self.sink(value, &super::Sink::Assign(target), out);
            }
            let value = self.value_after(value, out)?;
            let declared = self.local(decl, Some(value))?;
            out.push(declared);
            Ok(())
        })();
        self.hoist = saved;
        done
    }

    /// A module's tests: what only they reach, as the module's own
    /// declarations are, and a `main` that hands each to `package:test`.
    /// Each makes std's `Test`, runs its body, finishes the async work it
    /// started, and fails for its failures (the runtime's `runTest`).
    fn tests(&mut self, module: &Module) -> R<File> {
        let p = self.p;
        self.in_tests = true;
        let file = module_file(p, module.decl);
        self.dir = file.rsplit_once('/').map_or("", |(d, _)| d).to_string();
        self.imports.clear();
        let mut decls = Vec::new();
        let none = HashSet::new();
        let mut used: HashSet<DeclId> = none;
        for &t in &module.tests {
            used.extend(module_refs(p, t));
        }
        self.declarations(
            module,
            &module.test_items,
            module.test_init,
            &used,
            &mut decls,
        )?;
        let starts = (decls.iter()).any(|d| matches!(d, Decl::Function(f) if f.name == "$init"));
        let mut calls = Vec::new();
        for &test in &module.tests {
            let Node::Test {
                name, params, body, ..
            } = p.nodes.get(test)
            else {
                continue;
            };
            let &[param] = p.nodes.list(params) else {
                return not_yet("a test without one parameter");
            };
            let Node::Param { decl: param } = p.nodes.get(param) else {
                return not_yet("a test's parameter");
            };
            let class = self.ty(p.decls.get(param).ty)?;
            let stmts = self.body(test, body)?;
            let var = self.name(param);
            let mut all = Vec::new();
            if starts {
                all.push(Stmt::Expr(Expr::name("$init").call(Vec::new())));
            }
            all.push(Stmt::Local {
                keyword: "final",
                ty: None,
                name: var.clone(),
                value: Some(Expr::name(class).call(Vec::new())),
            });
            let run = Expr::Closure {
                params: Vec::new(),
                marker: Default::default(),
                body: crate::tree::Body::Block(stmts),
            };
            let soft = Expr::name(var).member("softFailToHard");
            let run = self.temper("runTest").call(vec![soft, run]);
            all.push(Stmt::Return(Some(run)));
            let case = Expr::Closure {
                params: Vec::new(),
                marker: Default::default(),
                body: crate::tree::Body::Block(all),
            };
            let title = Expr::Str(p.strings.get(name).to_string());
            let test = self.from(Import::Test, "test");
            calls.push(Stmt::Expr(test.call(vec![title, case])));
        }
        decls.push(Decl::Function(Function {
            result: "void".into(),
            name: "main".into(),
            params: Some(Params::default()),
            body: Some(calls),
            ..Function::default()
        }));
        Ok(File {
            doc: Vec::new(),
            ignores: IGNORES,
            directives: self.directives(),
            decls,
        })
    }
}

fn leaf(path: &str) -> &str {
    path.rsplit('/').next().unwrap_or(path)
}
