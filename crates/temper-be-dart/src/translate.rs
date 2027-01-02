//! The translation from tmpl to Dart's output tree.
//!
//! A module is a file, `lib/src/NAME.dart`, whose functions, values,
//! classes, and interfaces are its top level, and a public one,
//! `lib/NAME.dart`, that exports what the module does. Every name of
//! another module's, of the runtime's, or of `dart:math` is reached
//! through a prefixed import (`helpers.twice(n)`), and so is one of
//! `dart:core`'s, or of the file's own, where a name of the program's
//! would hide it.
//!
//! **Top-level code.** Dart runs nothing when a library is imported, and
//! makes a top-level value when it's first read. So a module's values
//! whose making has no effects are just that, `final table = …;`. Where a
//! module has other code, its function `$init` runs it all, once, in
//! order, after that of the modules it imports: a program's `main` calls
//! it, as does each reading of a value it sets (a getter), and each
//! exported function of a module whose code does more than set values, so
//! host code never sees a module that hasn't run ([`module`]).
//!
//! **Classes.** A class is a `final class`; an interface is an
//! `abstract mixin class`, which host code may extend, mix in, or
//! implement, its default members among what it mixes in; and a `sealed`
//! interface is a `sealed class`, so a host's `switch` over it is checked
//! to be exhaustive ([`classes`]). Fields are Dart's own, and private
//! members start with `_`. A `@fun` interface is a `typedef`.
//!
//! **Nullable types** are Dart's, which narrows a local once it's checked,
//! as Temper does; [`facts`] tracks what Dart knows, and elsewhere `e!`
//! or `e as T` says it. **Errors** are exceptions: a handler catches the
//! types its body may fail with, `on NotFound catch (e)`, so a panic, an
//! `Error` in Dart, passes ([`errors`]). **Generators** are `sync*`
//! functions, and an `async` block is an `async` function, whose awaits
//! are Dart's own ([`functions`]).
//!
//! What tmpl has inside an expression that Dart writes as statements (an
//! `orelse`, a block's value) goes before the statement, in a local,
//! where nothing before it in the statement has an effect, as
//! `temper_tmpl::spill` sees to; where it can't, it's a function called
//! where it's made.

mod classes;
mod errors;
mod facts;
mod functions;
mod host;
mod module;

pub(crate) use functions::needs_machines;
pub use host::{NAMES, files as host_files, path as host_path};
pub use module::{Parts, module_file, package_name, package_of, relative};

use crate::NotYet;
use crate::connected::{self, Connection, From};
use crate::ops::{self, Spelling};
use crate::tree::{Bin, Body, Expr, Hole, Marker, Stmt, Unary};
use facts::Facts as Known;
use std::collections::{BTreeMap, HashMap, HashSet};
use temper_tmpl::analysis::{self, home, nominal_decl, walk, walk_own};
use temper_tmpl::declared_errors::{core_error_name, unchecked_args};
use temper_tmpl::naming::NameMap;
use temper_tmpl::qname::{by_connection, is_external, library_of};
use temper_tmpl::{
    DeclId, DeclKind, Facts, Node, NodeId, Program, QNames, Scalar, TypeData, TypeId,
};

type R<T> = Result<T, NotYet>;

fn not_yet<T>(what: impl Into<String>) -> R<T> {
    Err(NotYet { what: what.into() })
}

/// What a file imports, each but `dart:`'s libraries under a prefix.
#[derive(Clone, Debug, PartialEq, Eq, PartialOrd, Ord)]
enum Import {
    /// `package:temper_core/temper_core.dart`.
    Runtime,
    /// `dart:math`.
    Math,
    /// `dart:core`, for a name the program hides.
    Core,
    /// A name of another `dart:` library, shown, or prefixed if hidden.
    Dart(&'static str, &'static str),
    Module(DeclId),
    /// The tests file itself, for a name that a member in it hides.
    OwnTests,
    /// The module's host code.
    Host,
    /// A std module's support code.
    Support,
    /// `package:test/test.dart`.
    Test,
}

/// What every module's translator reads of the whole program.
pub struct Whole {
    qnames: QNames,
    /// Every name the program's declarations take.
    taken: HashSet<String>,
    type_nodes: HashMap<DeclId, NodeId>,
    /// The locals and module `var`s that a block's value or a handler
    /// assigns, which reading before one has an effect for.
    block_writes: HashSet<DeclId>,
    /// Locals that a function literal captures.
    captured: HashSet<DeclId>,
    /// Locals assigned after they're made.
    assigned: HashSet<DeclId>,
    /// Module values that something reads.
    read: HashSet<DeclId>,
    /// How many declarations have each name.
    shared: HashMap<String, usize>,
    /// Names for the default console, which are left out.
    consoles: HashSet<DeclId>,
    /// Interfaces written as `sealed class`es ([`classes::sealed`]).
    sealed: HashSet<DeclId>,
    /// The modules with nothing for `$init` to run.
    quiet: HashSet<DeclId>,
}

impl Whole {
    pub fn of(p: &Program, names: &NameMap) -> Whole {
        let taken = (p.decls.ids())
            .filter(|&d| p.decls.contains(d))
            .map(|d| names.get(d).to_string())
            .filter(|n| !n.is_empty())
            .collect();
        let qnames = QNames::derive(p);
        let mut block_writes = HashSet::new();
        let mut captured = HashSet::new();
        let mut assigned = HashSet::new();
        let mut consoles = HashSet::new();
        let mut read = HashSet::new();
        let mut shared: HashMap<String, usize> = HashMap::new();
        for d in p.decls.ids().filter(|&d| p.decls.contains(d)) {
            *shared.entry(names.get(d).to_string()).or_default() += 1;
        }
        for i in 0..p.nodes.len() {
            let id = NodeId(i as u32);
            match p.nodes.get(id) {
                Node::BlockValue { .. } | Node::OrElse { .. } | Node::Catch { .. } => {
                    walk(p, id, &mut |n| match p.nodes.get(n) {
                        Node::Assign { local: d, .. } | Node::SetModuleLet { target: d, .. } => {
                            block_writes.insert(d);
                        }
                        _ => {}
                    });
                }
                Node::FunctionLiteral { .. } => captured.extend(analysis::captures(p, id)),
                Node::Assign { local, .. } => {
                    assigned.insert(local);
                }
                Node::GetModuleLet { target } => {
                    read.insert(target);
                }
                Node::InitLet {
                    target: d,
                    value: v,
                }
                | Node::Let {
                    local: d,
                    init: Some(v),
                } if is_default_console(p, &qnames, v) => {
                    let facts = p.decls.get(d).facts;
                    if !facts.contains(Facts::VAR) && !facts.contains(Facts::EXPORTED) {
                        consoles.insert(d);
                    }
                }
                _ => {}
            }
        }
        let type_nodes = analysis::type_nodes(p);
        let sealed = classes::sealed(p, &type_nodes);
        let mut whole = Whole {
            qnames,
            taken,
            type_nodes,
            block_writes,
            captured,
            assigned,
            read,
            shared,
            consoles,
            sealed,
            quiet: HashSet::new(),
        };
        whole.quiet = module::quiet_modules(p, &whole);
        whole
    }

    fn qname(&self, decl: DeclId) -> String {
        (self.qnames.get(decl)).map_or_else(String::new, |q| q.to_string())
    }
}

/// Whether a value is `getConsole()`, without a name.
fn is_default_console(p: &Program, qnames: &QNames, value: NodeId) -> bool {
    let Node::CallFunction { callee, args, .. } = p.nodes.get(value) else {
        return false;
    };
    (p.nodes.list(args).iter()).all(|&a| matches!(p.nodes.get(a), Node::Omitted {}))
        && (qnames.get(callee)).is_some_and(|q| q.to_string() == "core.getConsole()")
}

pub struct Translator<'a> {
    p: &'a Program,
    names: &'a NameMap,
    whole: &'a Whole,
    /// The module translated.
    here: DeclId,
    /// Whether translating its test parts, for its tests file.
    in_tests: bool,
    /// What its test parts define.
    test_own: HashSet<DeclId>,
    /// The file's directory, from `lib/src`, or from `test`.
    dir: String,
    /// The file's imports and their prefixes, empty for one shown.
    imports: BTreeMap<Import, String>,
    /// Values that `$init` sets, by the names of the variables that hold
    /// them, which the code of `$init` itself uses.
    storage: HashMap<DeclId, String>,
    /// Locals of the init block that tests use, and so are top-level.
    lifted: HashSet<DeclId>,
    /// Locals declared first and given their value by later statements,
    /// which Dart counts as changing them.
    later: HashSet<DeclId>,
    /// Whether translating `$init`.
    in_init: bool,
    /// The class or interface being translated, and its members' names,
    /// which hide the file's in it.
    in_type: Option<DeclId>,
    member_names: HashSet<String>,
    /// The names of the locals of the function being translated, which
    /// hide members'.
    locals: HashSet<String>,
    /// Names taken beside the program's: temporaries'.
    made: HashSet<String>,
    /// Names that differ from the naming pass's.
    renamed: HashMap<DeclId, String>,
    /// Locals whose value stands for them, in a constructor's
    /// initializers.
    inlined: HashMap<DeclId, NodeId>,
    /// The type arguments a class gives an interface whose member is
    /// written in the class.
    type_args: HashMap<DeclId, TypeId>,
    /// What kind of function's body this is.
    marker: Marker,
    /// The enclosing loops, innermost last, and `DeclId::NONE` for a
    /// `switch`.
    loops: Vec<DeclId>,
    labels: HashMap<DeclId, String>,
    /// The local of the handler whose block this is, which `rethrow`
    /// throws as it is.
    catch_local: Option<DeclId>,
    /// The locals of the handlers whose blocks this is in, each with the
    /// name of its stack trace, once something throws it with that.
    traces: HashMap<DeclId, Option<String>>,
    /// Statements the statement being translated needs first.
    pre: Vec<Stmt>,
    /// The handlers and blocks' values that may run ahead of it.
    hoist: HashSet<NodeId>,
    /// What Dart knows of locals here.
    facts: Known,
    /// The connected call being translated.
    call: NodeId,
    /// Whether the expression being translated is where Dart wants only a
    /// `num`, an arithmetic operator's right side, and would take a generic
    /// call's type argument from that.
    wants_num: bool,
    /// A class's `final` fields that its constructor sets more than once,
    /// each held in a private one behind a getter.
    held_fields: HashMap<DeclId, String>,
    /// The module's constructors written as `const` ones so far.
    constants: HashSet<DeclId>,
}

/// Where a value given by statements goes ([`Translator::sink`]).
enum Sink {
    Assign(Expr),
    Return,
    Drop,
}

impl<'a> Translator<'a> {
    pub fn new(p: &'a Program, names: &'a NameMap, whole: &'a Whole) -> Translator<'a> {
        Translator {
            p,
            names,
            whole,
            here: DeclId::NONE,
            in_tests: false,
            test_own: HashSet::new(),
            dir: String::new(),
            imports: BTreeMap::new(),
            storage: HashMap::new(),
            lifted: HashSet::new(),
            later: HashSet::new(),
            in_init: false,
            in_type: None,
            member_names: HashSet::new(),
            locals: HashSet::new(),
            made: HashSet::new(),
            renamed: HashMap::new(),
            inlined: HashMap::new(),
            type_args: HashMap::new(),
            marker: Marker::Plain,
            loops: Vec::new(),
            labels: HashMap::new(),
            catch_local: None,
            traces: HashMap::new(),
            pre: Vec::new(),
            hoist: HashSet::new(),
            facts: Known::default(),
            call: NodeId(0),
            wants_num: false,
            held_fields: HashMap::new(),
            constants: HashSet::new(),
        }
    }

    pub(crate) fn node(&self, id: NodeId) -> Node {
        self.p.nodes.get(id)
    }

    pub(crate) fn program(&self) -> &'a Program {
        self.p
    }

    fn has(&self, decl: DeclId, fact: Facts) -> bool {
        self.p.decls.get(decl).facts.contains(fact)
    }

    // Names.

    /// An import's prefix, a name that nothing in the program takes.
    fn prefix(&mut self, import: Import) -> String {
        if let Some(prefix) = self.imports.get(&import) {
            return prefix.clone();
        }
        let base = match &import {
            Import::Runtime => "temper".to_string(),
            Import::Math => "math".into(),
            Import::Core => "core".into(),
            Import::Dart(library, _) => crate::names::prefix(library),
            Import::Module(m) => {
                let file = module_file(self.p, *m);
                crate::names::prefix(file.rsplit('/').next().unwrap_or(&file))
            }
            Import::OwnTests => "tests".into(),
            Import::Host => "connected".into(),
            Import::Support => "support".into(),
            Import::Test => "unit".into(),
        };
        let used = |t: &Self, n: &str| {
            t.is_taken(n) || t.imports.values().any(|v| v == n) || BUILTIN.contains(&n)
        };
        let mut prefix = base.clone();
        let mut n = 2;
        while used(self, &prefix) {
            prefix = format!("{base}{n}");
            n += 1;
        }
        self.imports.insert(import, prefix.clone());
        prefix
    }

    fn from(&mut self, import: Import, name: &str) -> Expr {
        Expr::name(format!("{}.{name}", self.prefix(import)))
    }

    /// A name of the runtime's.
    pub(crate) fn temper(&mut self, name: &str) -> Expr {
        self.from(Import::Runtime, name)
    }

    /// [`Self::temper`], for a caller that adds type arguments to it.
    pub(crate) fn temper_name(&mut self, name: &str) -> Expr {
        self.temper(name)
    }

    pub(crate) fn math(&mut self, name: &str) -> Expr {
        self.from(Import::Math, name)
    }

    /// A name of `dart:core`'s, prefixed where the program has one that
    /// would hide it.
    pub(crate) fn core(&mut self, name: &str) -> Expr {
        match self.is_taken(name) {
            true => self.from(Import::Core, name),
            false => Expr::name(name),
        }
    }

    fn core_name(&mut self, name: &str) -> String {
        match self.core(name) {
            Expr::Name(n) => n,
            _ => name.to_string(),
        }
    }

    fn is_taken(&self, name: &str) -> bool {
        self.whole.taken.contains(name) || self.made.contains(name)
    }

    /// A fresh local's name.
    fn temporary(&mut self, base: &str) -> String {
        let mut n = 1;
        loop {
            let name = format!("{base}{n}");
            if !self.whole.taken.contains(&name)
                && !self.imports.values().any(|v| *v == name)
                && self.made.insert(name.clone())
            {
                return name;
            }
            n += 1;
        }
    }

    /// A declaration's name: a top-level one that starts with `_`, which
    /// in Dart only its own file could see, has it at its end.
    fn name(&self, decl: DeclId) -> String {
        if let Some(name) = self.renamed.get(&decl) {
            return name.clone();
        }
        // The naming pass leaves type parameters' as they are.
        if self.p.decls.get(decl).kind == DeclKind::TypeParam {
            return self.p.name(decl).to_string();
        }
        let name = self.names.get(decl);
        let top = matches!(
            self.p.decls.get(decl).kind,
            DeclKind::Function | DeclKind::ModuleLet | DeclKind::Class | DeclKind::Interface
        );
        match name.strip_prefix('_') {
            Some(_) if top => visible(name),
            _ => name.to_string(),
        }
    }

    /// A member's name: `_` first for a private one, and for another that
    /// Temper names so, last; none is its class's own, nor, but for a
    /// plain `toString()`, one of `Object`'s.
    fn member_name(&self, decl: DeclId) -> String {
        let p = self.p;
        let mut name = self.names.get(decl).to_string();
        if self.has(decl, Facts::PRIVATE) {
            if !name.starts_with('_') {
                name.insert(0, '_');
            }
            return name;
        }
        if name.starts_with('_') {
            name = visible(&name);
        }
        let hides = name == "toString" && !is_to_string(p, decl);
        if hides || name == self.name(p.decls.get(decl).owner) {
            name.push('_');
        }
        name
    }

    /// Whether this module's declaration is in its tests file: what only
    /// tests reach.
    fn holds_tests(&self, decl: DeclId) -> bool {
        self.test_own.contains(&decl)
    }

    /// A top-level declaration's name where the code is: bare in its own
    /// file, unless a member hides it, else through its file's import.
    fn top(&mut self, decl: DeclId, name: String) -> Expr {
        let Some(from) = home(self.p, decl) else {
            return Expr::name(name);
        };
        let own = from == self.here && self.holds_tests(decl) == self.in_tests;
        if own && !self.member_names.contains(&name) {
            return Expr::name(name);
        }
        let import = match own && self.in_tests {
            true => Import::OwnTests,
            false => Import::Module(from),
        };
        self.from(import, &name)
    }

    /// A class or interface where the code names it.
    fn type_name(&mut self, decl: DeclId) -> String {
        let name = self.name(decl);
        // A class that the module's host code defines.
        if home(self.p, decl) == Some(self.here)
            && !self.in_tests
            && host::is_host_class(self.p, decl)
        {
            return format!("{}.{name}", self.prefix(Import::Host));
        }
        match self.top(decl, name.clone()) {
            Expr::Name(n) => n,
            _ => name,
        }
    }

    /// Whether a value is read or set by a top-level name: a module's, or
    /// a local of its init block that its tests use.
    fn is_top(&self, decl: DeclId) -> bool {
        self.p.decls.get(decl).kind == DeclKind::ModuleLet || self.lifted.contains(&decl)
    }

    /// A value's or local's name, where it's read or set.
    fn value_name(&mut self, decl: DeclId) -> Expr {
        if self.in_init
            && let Some(held) = self.storage.get(&decl)
        {
            return Expr::name(held.clone());
        }
        let name = self.name(decl);
        match self.is_top(decl) {
            true => self.top(decl, name),
            false => Expr::name(name),
        }
    }

    // Types.

    pub(crate) fn ty(&mut self, ty: TypeId) -> R<String> {
        let p = self.p;
        Ok(match p.types.get(ty) {
            TypeData::Never(_) => self.core_name("Never"),
            TypeData::Result { .. } => return not_yet("a result type as a value's"),
            // A join of errors, as core's `Error`.
            TypeData::Join(_) => self.core_name("Exception"),
            TypeData::Scalar(s) => match s {
                Scalar::Void => "void".to_string(),
                Scalar::Boolean => self.core_name("bool"),
                Scalar::Int32 | Scalar::Int64 => self.core_name("int"),
                Scalar::Float64 => self.core_name("double"),
                Scalar::String => self.core_name("String"),
                Scalar::AnyValue => self.core_name("Object"),
                Scalar::Type => self.core_name("Type"),
            },
            TypeData::Nominal { decl, args } => {
                let qname = self.whole.qname(decl);
                let core = is_external(p, decl) && library_of(p, decl) == "core";
                // Core's `@fun` interfaces are their function types.
                if core && self.has(decl, Facts::FUN) {
                    return self.function_type(ty);
                }
                let mut texts = Vec::new();
                for a in unchecked_args(p, decl, p.types.list(args)) {
                    texts.push(self.ty(a)?);
                }
                let name = match (connected::lookup_type(&qname), core_error_name(p, decl)) {
                    (Some(c), _) => match c.from {
                        From::Runtime => format!("{}.{}", self.prefix(Import::Runtime), c.name),
                        From::Dart("core") => self.core_name(c.name),
                        From::Dart(library) => self.dart(library, c.name),
                    },
                    (None, Some(name)) => {
                        let name = crate::names::error_class(name);
                        format!("{}.{name}", self.prefix(Import::Runtime))
                    }
                    _ if !core => self.type_name(decl),
                    _ => return not_yet(format!("a type for {qname}")),
                };
                match texts.is_empty() {
                    true => name,
                    false => format!("{name}<{}>", texts.join(", ")),
                }
            }
            TypeData::Function { .. } => self.function_type(ty)?,
            TypeData::Nullable(inner) => {
                let inner = self.ty(inner)?;
                match inner.ends_with('?') {
                    true => inner,
                    false => format!("{inner}?"),
                }
            }
            TypeData::TypeParam { decl } => match self.type_args.remove(&decl) {
                // Not again, as `T` given as `List<T>`.
                Some(arg) => {
                    let text = self.ty(arg);
                    self.type_args.insert(decl, arg);
                    text?
                }
                None => self.name(decl),
            },
        })
    }

    /// A name of a `dart:` library other than `dart:core`: shown, or
    /// prefixed where the program hides it.
    fn dart(&mut self, library: &'static str, name: &'static str) -> String {
        let import = Import::Dart(library, name);
        if self.is_taken(name) {
            return format!("{}.{name}", self.prefix(import));
        }
        self.imports.insert(import, String::new());
        name.to_string()
    }

    /// The type of the call being translated.
    pub(crate) fn call_type(&mut self) -> R<String> {
        let ty = self.p.nodes.ty(self.call);
        let ty = self.p.types.non_null(ty);
        self.ty(ty)
    }

    /// Its type arguments, `K, V`.
    pub(crate) fn call_type_args(&mut self) -> R<String> {
        let args = self.p.types.args(self.p.nodes.ty(self.call)).to_vec();
        let texts = (args.into_iter()).map(|a| self.ty(a));
        Ok(texts.collect::<R<Vec<_>>>()?.join(", "))
    }

    /// Whether a value is the default console, which `print` logs to.
    pub(crate) fn is_default_console(&self, id: NodeId) -> bool {
        match self.p.nodes.get(id) {
            Node::Local { local: d } | Node::GetModuleLet { target: d } => {
                self.whole.consoles.contains(&d)
            }
            _ => is_default_console(self.p, &self.whole.qnames, id),
        }
    }

    // Statements.

    /// Starts a function, method, or init block: which loops need labels,
    /// those that a jump from an inner loop or a `switch` leaves or
    /// continues, and its locals' names.
    fn begin(&mut self, scope: NodeId) {
        fn visit(p: &Program, id: NodeId, loops: &mut Vec<DeclId>, jumps: &mut Vec<DeclId>) {
            let inner = match p.nodes.get(id) {
                Node::While { label, .. } | Node::DoWhile { label, .. } => Some(label),
                Node::Switch { .. } => Some(DeclId::NONE),
                Node::Break { label } | Node::Continue { label } => {
                    let brk = matches!(p.nodes.get(id), Node::Break { .. });
                    if innermost(loops, brk) != Some(label) && !jumps.contains(&label) {
                        jumps.push(label);
                    }
                    None
                }
                Node::FunctionLiteral { .. } => {
                    let outer = std::mem::take(loops);
                    for &kid in p.nodes.kids(id) {
                        visit(p, kid, loops, jumps);
                    }
                    *loops = outer;
                    return;
                }
                _ => None,
            };
            loops.extend(inner);
            for &kid in p.nodes.kids(id) {
                visit(p, kid, loops, jumps);
            }
            if inner.is_some() {
                loops.pop();
            }
        }
        let p = self.p;
        let mut jumps = Vec::new();
        visit(p, scope, &mut Vec::new(), &mut jumps);
        self.loops.clear();
        self.labels.clear();
        for label in jumps {
            let made = self.has(label, Facts::COMPILER_MADE) || p.name(label).is_empty();
            let base = if made { "outer" } else { p.name(label) };
            let name = (1..)
                .map(|n| match n {
                    1 => base.to_string(),
                    n => format!("{base}{n}"),
                })
                .find(|n| !self.labels.values().any(|l| l == n))
                .unwrap_or_default();
            self.labels.insert(label, name);
        }
        self.locals.clear();
        let mut locals = Vec::new();
        walk(p, scope, &mut |id| match p.nodes.get(id) {
            Node::Param { decl: d } | Node::Let { local: d, .. } | Node::Catch { local: d, .. } => {
                locals.push(d);
            }
            _ => {}
        });
        self.locals
            .extend(locals.into_iter().map(|d| self.names.get(d).to_string()));
        self.facts = Known::default();
        self.marker = Marker::Plain;
        self.catch_local = None;
    }

    fn block(&mut self, id: NodeId, out: &mut Vec<Stmt>) -> R<()> {
        match self.p.nodes.get(id) {
            Node::Block { stmts } => self.in_order(self.p.nodes.list(stmts), out),
            _ => self.stmt(id, out),
        }
    }

    /// Statements in order, a group of local functions that use each
    /// other declared before any is made.
    fn in_order(&mut self, stmts: &[NodeId], out: &mut Vec<Stmt>) -> R<()> {
        let groups = analysis::function_groups(self.p, stmts);
        for &s in stmts {
            if let Some(g) = groups.iter().find(|g| g.lets.first() == Some(&s))
                && g.members.len() > 1
            {
                for &m in &g.members {
                    let ty = self.ty(self.p.decls.get(m).ty)?;
                    out.push(Stmt::Local {
                        keyword: "late final",
                        ty: Some(ty),
                        name: self.name(m),
                        value: None,
                    });
                }
            }
            if let Some(g) = groups.iter().find(|g| g.lets.contains(&s))
                && g.members.len() > 1
                && let Node::Let {
                    local,
                    init: Some(init),
                } = self.p.nodes.get(s)
            {
                let target = Expr::name(self.name(local));
                let value = self.value_after(init, out)?;
                out.push(Stmt::Assign { target, value });
                continue;
            }
            self.stmt(s, out)?;
        }
        Ok(())
    }

    fn stmts(&mut self, id: NodeId) -> R<Vec<Stmt>> {
        let mut out = Vec::new();
        self.block(id, &mut out)?;
        Ok(reachable(out))
    }

    fn loop_body(&mut self, label: DeclId, body: NodeId) -> R<Vec<Stmt>> {
        self.loops.push(label);
        let body = self.stmts(body);
        self.loops.pop();
        body
    }

    /// A statement, after the statements its expressions need first.
    fn stmt(&mut self, id: NodeId, out: &mut Vec<Stmt>) -> R<()> {
        let saved = std::mem::take(&mut self.pre);
        let hoist = self.hoists(id);
        let saved_hoist = std::mem::replace(&mut self.hoist, hoist);
        let mut mine = Vec::new();
        let done = self.stmt_alone(id, &mut mine);
        out.append(&mut std::mem::replace(&mut self.pre, saved));
        self.hoist = saved_hoist;
        out.append(&mut mine);
        done
    }

    /// The handlers and blocks' values among a statement's own expressions
    /// that may run before it: those that run whenever it does, with
    /// nothing before them in it that has an effect or reads what they
    /// assign. A loop's condition runs each time, so none of its does.
    fn hoists(&self, id: NodeId) -> HashSet<NodeId> {
        let p = self.p;
        let mut found = HashSet::new();
        if matches!(p.nodes.get(id), Node::While { .. } | Node::DoWhile { .. }) {
            return found;
        }
        let mut effect = false;
        for &kid in p.nodes.kids(id) {
            if !p.nodes.ty(kid).is_none() {
                self.hoist_walk(kid, &mut effect, &mut found);
            }
        }
        found
    }

    fn hoist_walk(&self, id: NodeId, effect: &mut bool, found: &mut HashSet<NodeId>) {
        let p = self.p;
        match p.nodes.get(id) {
            // One hoisted runs before the statement, after those hoisted
            // before it, so it's no effect for the next.
            Node::BlockValue { .. } | Node::OrElse { .. } | Node::Catch { .. } => {
                if !*effect {
                    found.insert(id);
                }
                return;
            }
            Node::FunctionLiteral { .. } => return,
            // Its other parts run only sometimes.
            Node::And { left: first, .. }
            | Node::Or { left: first, .. }
            | Node::IfValue { cond: first, .. }
            | Node::Coalesce { left: first, .. } => {
                self.hoist_walk(first, effect, found);
                *effect = true;
                return;
            }
            _ => {}
        }
        for &kid in p.nodes.kids(id) {
            self.hoist_walk(kid, effect, found);
        }
        let pure = match p.nodes.get(id) {
            Node::Local { local: d } | Node::GetModuleLet { target: d } => {
                !self.has(d, Facts::VAR) || !self.whole.block_writes.contains(&d)
            }
            Node::GetField { field: d, .. } | Node::GetStatic { target: d } => {
                !self.has(d, Facts::VAR)
            }
            Node::CallMethod {
                method,
                may_fail: false,
                ..
            } if is_external(p, method) && library_of(p, method) == "core" => {
                let q = self.whole.qname(method);
                q.ends_with(".toString()")
                    || q.ends_with(".get length()")
                    || q.ends_with(".get isEmpty()")
                    || q == "core.type Mapped.has()"
            }
            _ => changes_nothing(p, id),
        };
        *effect |= !pure;
    }

    /// A value given to a place: assigned, returned, or dropped. A
    /// handler is a `try`, a block's value its statements first, each
    /// part given to the same place.
    fn sink(&mut self, id: NodeId, place: &Sink, out: &mut Vec<Stmt>) -> R<()> {
        let p = self.p;
        match p.nodes.get(id) {
            Node::OrElse { .. } | Node::Catch { .. } => return self.handler(id, place, out),
            Node::Throw { value, cause, .. } => {
                let thrown = self.throw(value, cause)?;
                out.push(thrown);
                return Ok(());
            }
            Node::BlockValue { stmts, value } => {
                self.in_order(p.nodes.list(stmts), out)?;
                return self.sink(value, place, out);
            }
            Node::Panic { .. } | Node::Error { .. } => {
                let e = self.value_after(id, out)?;
                out.push(Stmt::Expr(e));
                return Ok(());
            }
            _ if matches!(place, Sink::Drop) && no_effects(p, id) => return Ok(()),
            Node::NonNull { value } | Node::AsNullable { value } | Node::Upcast { value }
                if matches!(place, Sink::Drop) =>
            {
                return self.sink(value, place, out);
            }
            Node::IfValue { cond, then, els } if self.needs_statements(id) => {
                let written = self.value_after(cond, out)?;
                let known = self.facts.clone();
                self.learn(cond, true);
                let mut then_out = Vec::new();
                self.sink(then, place, &mut then_out)?;
                self.facts = known.clone();
                self.learn(cond, false);
                let mut els_out = Vec::new();
                self.sink(els, place, &mut els_out)?;
                self.facts = known;
                self.forget_assigned(id);
                out.push(Stmt::If {
                    cond: written,
                    then: then_out,
                    els: els_out,
                });
                return Ok(());
            }
            _ => {}
        }
        let void = p.nodes.ty(id) == TypeId::VOID;
        let e = self.value_after(id, out)?;
        match place {
            // What gives nothing is run for its effects alone.
            _ if void => {
                out.push(Stmt::Expr(e));
                if matches!(place, Sink::Return) {
                    out.push(Stmt::Return(None));
                }
            }
            Sink::Assign(target) => out.push(Stmt::Assign {
                target: target.clone(),
                value: e,
            }),
            Sink::Return => out.push(Stmt::Return(Some(e))),
            Sink::Drop => out.push(Stmt::Expr(e)),
        }
        Ok(())
    }

    /// A value as an expression, after the statements of the handlers and
    /// blocks' values in it that may run first.
    fn value_after(&mut self, id: NodeId, out: &mut Vec<Stmt>) -> R<Expr> {
        let saved = std::mem::take(&mut self.pre);
        let mut found = HashSet::new();
        self.hoist_walk(id, &mut false, &mut found);
        let saved_hoist = std::mem::replace(&mut self.hoist, found);
        let e = self.expr(id);
        out.append(&mut std::mem::replace(&mut self.pre, saved));
        self.hoist = saved_hoist;
        e
    }

    /// Whether a value is given to its place by statements.
    fn needs_statements(&self, id: NodeId) -> bool {
        match self.p.nodes.get(id) {
            Node::OrElse { .. }
            | Node::Catch { .. }
            | Node::BlockValue { .. }
            | Node::Throw { .. }
            | Node::Panic { .. }
            | Node::Error { .. } => true,
            Node::IfValue { then, els, .. } => {
                let quick = |n| {
                    matches!(
                        self.p.nodes.get(n),
                        Node::Throw { .. } | Node::Panic { .. } | Node::Error { .. }
                    )
                };
                (!quick(then) && self.needs_statements(then))
                    || (!quick(els) && self.needs_statements(els))
            }
            _ => false,
        }
    }

    /// A local's declaration: its type left out where its value shows it.
    fn local(&mut self, decl: DeclId, value: Option<Expr>) -> R<Stmt> {
        let ty = self.p.decls.get(decl).ty;
        let text = self.ty(ty)?;
        if value.is_none() {
            self.later.insert(decl);
        }
        let changes =
            value.is_none() || self.has(decl, Facts::VAR) || self.whole.assigned.contains(&decl);
        let shown = match &value {
            Some(Expr::Int(_)) => text == "int",
            Some(Expr::Float(_)) => text == "double",
            Some(Expr::Str(_) | Expr::Interpolated(_)) => text == "String",
            Some(Expr::Bool(_)) => text == "bool",
            Some(Expr::Call(f, _)) => matches!(&**f, Expr::Name(n) if *n == text),
            Some(Expr::Name(n)) => n.starts_with('<'),
            _ => false,
        };
        Ok(Stmt::Local {
            keyword: match (changes, shown) {
                (false, _) => "final",
                (true, true) => "var",
                (true, false) => "",
            },
            ty: (!shown).then_some(text),
            name: self.name(decl),
            value,
        })
    }

    fn stmt_alone(&mut self, id: NodeId, out: &mut Vec<Stmt>) -> R<()> {
        let p = self.p;
        match p.nodes.get(id) {
            // A name for the default console, or a local that `$init`
            // holds for tests.
            Node::Let { local, .. } | Node::InitLet { target: local, .. }
                if self.whole.consoles.contains(&local) => {}
            Node::Let {
                local,
                init: Some(init),
            } if self.lifted.contains(&local) => {
                let target = self.value_name(local);
                self.give(init, target, out)?;
            }
            Node::Let { local, init: None } if self.lifted.contains(&local) => {}
            Node::Let {
                local,
                init: Some(init),
            } if p.decls.get(local).ty == TypeId::VOID => self.sink(init, &Sink::Drop, out)?,
            Node::Let {
                local,
                init: Some(init),
            } if matches!(p.nodes.get(init), Node::FunctionLiteral { decl, .. }
                if !self.has(decl, Facts::GENERATOR))
                && !self.has(local, Facts::VAR)
                && !self.whole.assigned.contains(&local) =>
            {
                let f = self.local_function(local, init)?;
                out.push(Stmt::Function(f));
            }
            Node::Let {
                local,
                init: Some(init),
            } if matches!(p.nodes.get(init), Node::Coalesce { .. }) => {
                self.default(local, init, out)?;
            }
            Node::Let {
                local,
                init: Some(init),
            } if self.needs_statements(init) => {
                let declared = self.local(local, None)?;
                out.push(declared);
                let target = Expr::name(self.name(local));
                self.sink(init, &Sink::Assign(target), out)?;
            }
            Node::Let { local, init } => {
                let value = init.map(|v| self.expr(v)).transpose()?;
                let declared = self.local(local, value)?;
                out.push(declared);
            }
            Node::Assign {
                local: target,
                value,
            }
            | Node::SetModuleLet { target, value }
            | Node::InitLet { target, value } => {
                let to = self.value_name(target);
                self.give(value, to, out)?;
                self.facts.forget(target);
            }
            Node::SetField {
                field,
                object,
                value,
            } => {
                let to = match self.held_fields.get(&field).cloned() {
                    Some(held) => self.on(object, p.decls.get(field).owner, held)?,
                    None => self.field(field, object)?,
                };
                self.give(value, to, out)?;
            }
            Node::InitStatic { target, value } => {
                let Some(held) = self.storage.get(&target).cloned() else {
                    return not_yet("a static field of another module's initialized");
                };
                self.give(value, Expr::name(held), out)?;
            }
            // A block that `temper_tmpl::blocks` left where its locals
            // need its braces.
            Node::Block { .. } => {
                let known = self.facts.clone();
                let body = self.stmts(id)?;
                self.facts = known;
                self.forget_assigned(id);
                out.push(Stmt::Block(body));
            }
            Node::If { cond, then, els } => {
                let written = self.expr(cond)?;
                let known = self.facts.clone();
                self.learn(cond, true);
                let then = self.stmts(then)?;
                self.facts = known.clone();
                self.learn(cond, false);
                let els = match els {
                    Some(els) => self.stmts(els)?,
                    None => Vec::new(),
                };
                let (then_ends, els_ends) = (ends(&then), ends(&els));
                self.facts = known;
                self.forget_assigned(id);
                // After a branch that never ends normally, the other's.
                if then_ends != els_ends {
                    self.learn_but(cond, els_ends, id);
                }
                out.push(Stmt::If {
                    cond: written,
                    then,
                    els,
                });
            }
            Node::Switch { scrutinee, cases } => {
                let scrutinee = self.expr(scrutinee)?;
                let known = self.facts.clone();
                let mut written = Vec::new();
                self.loops.push(DeclId::NONE);
                for &case in p.nodes.list(cases) {
                    let Node::Case { labels, body } = p.nodes.get(case) else {
                        continue;
                    };
                    let labels = (p.nodes.list(labels).iter()).map(|&l| self.expr(l));
                    let labels = labels.collect::<R<Vec<_>>>()?;
                    self.facts = known.clone();
                    written.push((labels, self.stmts(body)?));
                }
                self.loops.pop();
                self.facts = known;
                self.forget_assigned(id);
                out.push(Stmt::Switch {
                    scrutinee,
                    cases: written,
                });
            }
            Node::While { label, cond, body } => {
                self.forget_assigned(id);
                let known = self.facts.clone();
                let written = self.expr(cond)?;
                self.learn(cond, true);
                let body = self.loop_body(label, body)?;
                self.facts = known;
                out.push(Stmt::While {
                    label: self.labels.get(&label).cloned(),
                    cond: written,
                    body,
                });
            }
            Node::DoWhile { label, body, cond } => {
                self.forget_assigned(id);
                let known = self.facts.clone();
                let body = self.loop_body(label, body)?;
                self.facts = known;
                let cond = self.expr(cond)?;
                out.push(Stmt::DoWhile {
                    label: self.labels.get(&label).cloned(),
                    body,
                    cond,
                });
            }
            Node::Break { label } | Node::Continue { label } => {
                let brk = matches!(p.nodes.get(id), Node::Break { .. });
                let plain = innermost(&self.loops, brk) == Some(label);
                let label = match (plain, self.labels.get(&label)) {
                    (true, _) => None,
                    (false, Some(l)) => Some(l.clone()),
                    _ => return not_yet("a jump to a loop that doesn't enclose it"),
                };
                out.push(match brk {
                    true => Stmt::Break(label),
                    false => Stmt::Continue(label),
                });
            }
            // A generator's gives nothing back.
            Node::Return { value } if self.marker != Marker::Plain => {
                if let Some(value) = value {
                    self.sink(value, &Sink::Drop, out)?;
                }
                out.push(Stmt::Return(None));
            }
            Node::Return { value: None } => out.push(Stmt::Return(None)),
            Node::Return { value: Some(value) } => match p.nodes.get(value) {
                Node::VoidLit {} => out.push(Stmt::Return(None)),
                _ => self.sink(value, &Sink::Return, out)?,
            },
            // An `async` block that yields is never stepped again.
            Node::Yield { value } if self.marker == Marker::Async => {
                if let Some(value) = value {
                    self.sink(value, &Sink::Drop, out)?;
                }
                out.push(Stmt::Return(None));
            }
            Node::Yield { value } => {
                let value = match value {
                    Some(value) => self.expr(value)?,
                    None => self.temper("empty"),
                };
                out.push(Stmt::Yield(value));
            }
            Node::ExprStatement { expr } => {
                let expr = unconverted(p, expr);
                // A setter's call is an assignment.
                if let Node::CallMethod {
                    method,
                    receiver,
                    args,
                    ..
                } = p.nodes.get(expr)
                    && p.decls.get(method).kind == DeclKind::Setter
                    && !by_connection(p, method, connected::connects_std)
                {
                    let [value] = p.nodes.list(args)[..] else {
                        return not_yet("a setter's call without one argument");
                    };
                    let target = self.member(receiver, method)?;
                    let value = self.expr(value)?;
                    out.push(Stmt::Assign { target, value });
                    return Ok(());
                }
                self.sink(expr, &Sink::Drop, out)?;
            }
            other => return not_yet(format!("a {} statement", other.kind().name())),
        }
        Ok(())
    }

    /// A value assigned to a place.
    fn give(&mut self, value: NodeId, target: Expr, out: &mut Vec<Stmt>) -> R<()> {
        if self.needs_statements(value) {
            return self.sink(value, &Sink::Assign(target), out);
        }
        let value = self.expr(value)?;
        // `x = x` does nothing.
        if value != target {
            out.push(Stmt::Assign { target, value });
        }
        Ok(())
    }

    /// A parameter's default: `x ??= d;`, which sets the parameter in
    /// place, where Dart then knows it isn't null; or for one that a
    /// closure captures, which Dart forgets that of there, a local of its
    /// own, `final int x2 = x ?? d;`.
    fn default(&mut self, local: DeclId, init: NodeId, out: &mut Vec<Stmt>) -> R<()> {
        let p = self.p;
        let Node::Coalesce { left, right } = p.nodes.get(init) else {
            return not_yet("a default that isn't one");
        };
        let param = match p.nodes.get(left) {
            Node::Local { local } if p.decls.get(local).kind == DeclKind::Param => Some(local),
            _ => None,
        };
        // A type parameter's `T?` is no `T` once set, as `T` may be
        // nullable.
        let bare = matches!(
            p.types.get(p.decls.get(local).ty),
            TypeData::TypeParam { .. }
        );
        let own = |d: &DeclId| {
            !self.whole.captured.contains(d)
                && !self.whole.assigned.contains(d)
                && !self.has(*d, Facts::VAR)
        };
        let in_place = param.filter(|d| own(d) && own(&local) && !bare);
        if let Some(param) = in_place {
            let name = self.name(param);
            self.renamed.insert(local, name.clone());
            if matches!(p.nodes.get(right), Node::Null {}) {
                return Ok(());
            }
            let target = Expr::name(name);
            if has_statements(p, right) {
                let mut then = Vec::new();
                self.sink(right, &Sink::Assign(target.clone()), &mut then)?;
                out.push(Stmt::If {
                    cond: Expr::bin(Bin::Eq, target, Expr::Null),
                    then,
                    els: Vec::new(),
                });
                return Ok(());
            }
            let value = self.expr(right)?;
            out.push(Stmt::Default { target, value });
            return Ok(());
        }
        if !has_statements(p, right) {
            let value = self.expr(init)?;
            let declared = self.local(local, Some(value))?;
            out.push(declared);
            return Ok(());
        }
        // Statements only where it's null.
        let given = self.temporary("given");
        let value = self.expr(left)?;
        out.push(Stmt::Local {
            keyword: "final",
            ty: None,
            name: given.clone(),
            value: Some(value),
        });
        let declared = self.local(local, None)?;
        out.push(declared);
        let target = Expr::name(self.name(local));
        let mut then = Vec::new();
        self.sink(right, &Sink::Assign(target.clone()), &mut then)?;
        out.push(Stmt::If {
            cond: Expr::bin(Bin::Eq, Expr::name(given.clone()), Expr::Null),
            then,
            els: vec![Stmt::Assign {
                target,
                value: Expr::name(given),
            }],
        });
        Ok(())
    }

    // Expressions.

    /// Arguments, those left out at the end dropped, and one left out
    /// before another null.
    pub(crate) fn args(&mut self, args: &[NodeId]) -> R<Vec<Expr>> {
        let p = self.p;
        let given = (args.iter())
            .rposition(|&a| !matches!(p.nodes.get(a), Node::Omitted {}))
            .map_or(0, |i| i + 1);
        args[..given].iter().map(|&a| self.expr(a)).collect()
    }

    /// An object's member by its name: bare for one of `this`'s that its
    /// class declares, where no local hides it.
    fn on(&mut self, object: NodeId, owner: DeclId, name: String) -> R<Expr> {
        if matches!(self.p.nodes.get(object), Node::This {})
            && self.in_type == Some(owner)
            && !self.locals.contains(&name)
        {
            return Ok(Expr::name(name));
        }
        Ok(self.expr(object)?.member(name))
    }

    fn member(&mut self, object: NodeId, member: DeclId) -> R<Expr> {
        let name = self.member_name(member);
        self.on(object, self.p.decls.get(member).owner, name)
    }

    fn field(&mut self, field: DeclId, object: NodeId) -> R<Expr> {
        let p = self.p;
        if by_connection(p, field, connected::connects_std) {
            if connected::lookup(&self.whole.qname(field)).is_some() {
                return self.connected(field, &[object]);
            }
            // A core value's, as a `Pair`'s `key`, by its name.
            return Ok(self.expr(object)?.member(p.name(field)));
        }
        self.member(object, field)
    }

    /// A call of a connected declaration, by the connection table; `args`
    /// has a method's receiver first.
    fn connected(&mut self, decl: DeclId, args: &[NodeId]) -> R<Expr> {
        let qname = self.whole.qname(decl);
        let Some(connection) = connected::lookup(&qname) else {
            return not_yet(format!("a connection for {qname}"));
        };
        let split = |t: &mut Self| -> R<(Expr, Vec<Expr>)> {
            let Some((&first, rest)) = args.split_first() else {
                return not_yet(format!("{qname} without its receiver"));
            };
            Ok((t.expr(first)?, t.args(rest)?))
        };
        Ok(match connection {
            Connection::Helper(f) if std::mem::take(&mut self.wants_num) => {
                // A list's or map's item, of the types its own type gives.
                let types = match args.first() {
                    Some(&of) => self.p.types.args(self.p.nodes.ty(of)).to_vec(),
                    None => Vec::new(),
                };
                let generic = matches!(
                    f,
                    "listGet"
                        | "listReduce"
                        | "listRemoveLast"
                        | "mapGet"
                        | "mapRemove"
                        | "queueRemoveFirst"
                        | "promiseResult"
                );
                let types = match generic {
                    true => (types.into_iter().map(|t| self.ty(t))).collect::<R<Vec<_>>>()?,
                    false => Vec::new(),
                };
                let args = self.args(args)?;
                let call = self.temper(f);
                match (call, types.is_empty()) {
                    (Expr::Name(f), false) => Expr::name(format!("{f}<{}>", types.join(", "))),
                    (f, _) => f,
                }
                .call(args)
            }
            Connection::Helper(f) => {
                let args = self.args(args)?;
                self.temper(f).call(args)
            }
            // `int + math.min(a, b)` would infer `min<num>`, which isn't an
            // `int`.
            Connection::Math(f @ ("min" | "max")) if qname.contains("type Int") => {
                let args = self.args(args)?;
                self.math(&format!("{f}<int>")).call(args)
            }
            Connection::Math(f) => {
                let args = self.args(args)?;
                self.math(f).call(args)
            }
            Connection::Support(f) => {
                let args = self.args(args)?;
                let from = home(self.p, decl).unwrap_or(self.here);
                let import = match is_external(self.p, decl) {
                    true => Import::Module(from),
                    false => Import::Support,
                };
                self.from(import, f).call(args)
            }
            Connection::Method(m) => {
                let (receiver, rest) = split(self)?;
                receiver.method(m, rest)
            }
            Connection::Getter(m) => split(self)?.0.member(m),
            Connection::Translate(f) => f(self, args)?,
        })
    }

    /// `<A, B>`, a generic call's type arguments, where Dart, which would
    /// take them from the arguments' own types, might not find Temper's:
    /// that's where one is given by no argument, or by one that's a
    /// subtype, null, or a function.
    fn spelled_type_args(
        &mut self,
        callee: DeclId,
        type_args: temper_tmpl::TypeArgs,
        args: &[NodeId],
    ) -> R<String> {
        let p = self.p;
        let converts = |&a: &NodeId| {
            matches!(
                p.nodes.get(a),
                Node::Upcast { .. }
                    | Node::AsNullable { .. }
                    | Node::Null {}
                    | Node::FunctionLiteral { .. }
                    | Node::IfValue { .. }
                    | Node::ListLit { .. }
            )
        };
        // `T?` of a nullable `T` is `T`, from which Dart would take the
        // type without null.
        let nullable = |&t: &TypeId| matches!(p.types.get(t), TypeData::Nullable(_));
        let told = std::mem::take(&mut self.wants_num)
            || args.iter().any(converts)
            || p.types.args_of(type_args).iter().any(nullable);
        if analysis::infers_type_args_at(p, callee, args) && !told {
            return Ok(String::new());
        }
        let mut texts = Vec::new();
        for a in unchecked_args(p, callee, p.types.args_of(type_args)) {
            texts.push(self.ty(a)?);
        }
        Ok(match texts.is_empty() {
            true => String::new(),
            false => format!("<{}>", texts.join(", ")),
        })
    }

    pub(crate) fn expr(&mut self, id: NodeId) -> R<Expr> {
        let p = self.p;
        // Kept for a call, and for what gives one's value as it is.
        let keeps = matches!(
            p.nodes.get(id),
            Node::CallFunction { .. }
                | Node::CallMethod { .. }
                | Node::NonNull { .. }
                | Node::Coalesce { .. }
                | Node::IfValue { .. }
                | Node::Await { .. }
        );
        let wants_num = std::mem::take(&mut self.wants_num) && keeps;
        self.wants_num = wants_num;
        Ok(match p.nodes.get(id) {
            Node::BoolLit { value } => Expr::Bool(value),
            Node::Int32Lit { value } => Expr::Int(value.into()),
            Node::Int64Lit { value } => self.int64(value),
            Node::Float64Lit { value } => match value.is_finite() {
                true => Expr::Float(value),
                // Through `dart:core`'s name for the type.
                false => {
                    let text = crate::tree::float(value);
                    let member = text.rsplit('.').next().unwrap_or_default();
                    self.core("double").member(member)
                }
            },
            Node::StringLit { value } => Expr::Str(p.strings.get(value).to_string()),
            Node::BytesLit { hex } => {
                let hex = Expr::Str(p.strings.get(hex).to_string());
                self.temper("bytesFromHex").call(vec![hex])
            }
            Node::VoidLit {} | Node::Null {} | Node::Omitted {} => Expr::Null,
            // `void` isn't an expression in Dart.
            Node::TypeValue { of } => {
                let ty = self.ty(of)?;
                let Expr::Name(f) = self.temper("typeOf") else {
                    return not_yet("a type as a value");
                };
                Expr::name(format!("{f}<{ty}>")).call(Vec::new())
            }
            Node::Local { local: d } | Node::GetModuleLet { target: d } => {
                if self.whole.consoles.contains(&d) {
                    return Ok(self.temper("Console").call(Vec::new()));
                }
                if let Some(&value) = self.inlined.get(&d) {
                    return self.expr(value);
                }
                // One of type `Void` has no value.
                if p.nodes.ty(id) == TypeId::VOID {
                    return Ok(Expr::Null);
                }
                self.value_name(d)
            }
            Node::CallFunction {
                callee,
                type_args,
                args,
                ..
            } => {
                let args = p.nodes.list(args);
                if by_connection(p, callee, connected::connects_std) {
                    self.call = id;
                    return self.connected(callee, args);
                }
                let spelled = self.spelled_type_args(callee, type_args, args)?;
                let f = self.function_ref(callee)?;
                let f = match (f, spelled.is_empty()) {
                    (Expr::Name(f), false) => Expr::name(format!("{f}{spelled}")),
                    (Expr::Member(of, f), false) => Expr::Member(of, format!("{f}{spelled}")),
                    (f, _) => f,
                };
                f.call(self.args(args)?)
            }
            Node::CallMethod {
                method,
                type_args,
                receiver,
                args,
                ..
            } => {
                let args = p.nodes.list(args);
                if by_connection(p, method, connected::connects_std) {
                    let mut all = vec![receiver];
                    all.extend_from_slice(args);
                    self.call = id;
                    return self.connected(method, &all);
                }
                self.wants_num = false;
                let member = self.member(receiver, method)?;
                self.wants_num = wants_num;
                match p.decls.get(method).kind {
                    DeclKind::Getter => member,
                    DeclKind::Setter => return not_yet("a setter's call inside an expression"),
                    _ => {
                        let spelled = self.spelled_type_args(method, type_args, args)?;
                        let member = match member {
                            Expr::Name(n) => Expr::name(format!("{n}{spelled}")),
                            Expr::Member(of, n) => Expr::Member(of, format!("{n}{spelled}")),
                            other => other,
                        };
                        member.call(self.args(args)?)
                    }
                }
            }
            Node::Op { op, args, .. } => return self.op(id, op, p.nodes.list(args)),
            Node::And { left, right } | Node::Or { left, right } => {
                let and = matches!(p.nodes.get(id), Node::And { .. });
                let l = self.expr(left)?;
                let known = self.facts.clone();
                self.learn(left, and);
                let r = self.expr(right);
                self.facts = known;
                Expr::bin(if and { Bin::And } else { Bin::Or }, l, r?)
            }
            Node::IfValue { cond, then, els } => {
                self.wants_num = false;
                let c = self.expr(cond)?;
                let known = self.facts.clone();
                self.learn(cond, true);
                self.wants_num = wants_num;
                let t = self.expr(then);
                self.facts = known.clone();
                self.learn(cond, false);
                self.wants_num = wants_num;
                let f = self.expr(els);
                self.facts = known;
                Expr::Cond {
                    cond: Box::new(c),
                    then: Box::new(t?),
                    els: Box::new(f?),
                }
            }
            // Code with an error panics where it runs.
            Node::Error { .. } => self.temper("panic").call(Vec::new()),
            Node::Panic { .. } => {
                let (message, cause) = p.nodes.panic_parts(id);
                let mut args = match message {
                    Some(m) => vec![self.expr(m)?],
                    None => Vec::new(),
                };
                if let Some(cause) = cause {
                    if args.is_empty() {
                        args.push(Expr::Str("panic".into()));
                    }
                    args.push(self.expr(cause)?);
                }
                self.temper("panic").call(args)
            }
            Node::Throw { value, cause, .. } => self.throw_value(value, cause)?,
            Node::This {} => Expr::name("this"),
            Node::GetField { field, object } => self.field(field, object)?,
            Node::GetStatic { target } if by_connection(p, target, connected::connects_std) => {
                self.call = id;
                self.connected(target, &[])?
            }
            Node::GetStatic { target } => {
                if self.in_init
                    && let Some(held) = self.storage.get(&target)
                {
                    return Ok(Expr::name(held.clone()));
                }
                let name = self.member_name(target);
                let owner = self.type_name(p.decls.get(target).owner);
                Expr::name(owner).member(name)
            }
            Node::New { ctor, args, .. } => {
                let args = p.nodes.list(args);
                let own_error = core_error_name(p, p.decls.get(ctor).owner).is_some();
                if !own_error && by_connection(p, ctor, connected::connects_std) {
                    self.call = id;
                    return self.connected(ctor, args);
                }
                let mut ty = self.ty(p.nodes.ty(id))?;
                if self.has(ctor, Facts::PRIVATE) {
                    ty.push_str("._");
                }
                Expr::name(ty).call(self.args(args)?)
            }
            Node::ListLit { items } => {
                let ty = p.nodes.ty(id);
                let Some(&item) = p.types.args(ty).first() else {
                    return not_yet("a list literal without an item type");
                };
                let item = self.ty(item)?;
                let items = (p.nodes.list(items).iter()).map(|&i| self.expr(i));
                let items = items.collect::<R<Vec<_>>>()?;
                // A constant's type can't name a type parameter.
                if items.iter().all(Expr::is_literal) && !names_type_param(p, ty) {
                    // `const` once, for all in it.
                    let inner = |e: Expr| match e {
                        Expr::List { item, items, .. } => Expr::List {
                            constant: false,
                            item,
                            items,
                        },
                        e => e,
                    };
                    return Ok(Expr::List {
                        constant: true,
                        item,
                        items: items.into_iter().map(inner).collect(),
                    });
                }
                let list = Expr::List {
                    constant: false,
                    item,
                    items,
                };
                self.temper("listOf").call(vec![list])
            }
            Node::Upcast { value } | Node::AsNullable { value } => self.expr(value)?,
            Node::ToFun { value } | Node::FromFun { value } => self.expr(value)?,
            Node::NonNull { value } => {
                let e = self.expr(value)?;
                match self.is_known_not_null(value) {
                    true => e,
                    false => Expr::NotNull(Box::new(e)),
                }
            }
            // A string index is an int, 0 or more.
            Node::Downcast { value } if self.string_index(p.nodes.ty(id)).is_some() => {
                self.expr(value)?
            }
            Node::As { value, .. } if self.string_index(p.nodes.ty(id)).is_some() => {
                let check = match self.string_index(p.nodes.ty(id)) {
                    Some(Bin::Ge) => "requireStringIndex",
                    _ => "requireNoStringIndex",
                };
                let e = self.expr(value)?;
                self.temper(check).call(vec![e])
            }
            Node::Is { ty, value } if self.string_index(ty).is_some() => {
                let check = self.string_index(ty).unwrap_or(Bin::Ge);
                Expr::bin(check, self.expr(value)?, Expr::Int(0))
            }
            Node::Downcast { value } if self.is_known_to_be(value, p.nodes.ty(id)) => {
                self.expr(value)?
            }
            Node::Downcast { value } => {
                let e = self.expr(value)?;
                Expr::Cast(Box::new(e), self.ty(p.nodes.ty(id))?)
            }
            Node::As { value } => {
                let e = self.expr(value)?;
                let ty = self.ty(p.nodes.ty(id))?;
                let Expr::Name(f) = self.temper("cast") else {
                    return not_yet("a cast");
                };
                Expr::name(format!("{f}<{ty}>")).call(vec![e])
            }
            Node::Is { ty, value } => {
                let e = self.expr(value)?;
                Expr::Is(Box::new(e), self.ty(ty)?, true)
            }
            Node::Identical { left, right } => {
                let args = vec![self.expr(left)?, self.expr(right)?];
                self.core("identical").call(args)
            }
            Node::IsNull { value } => {
                let value = match p.nodes.get(value) {
                    Node::AsNullable { value } => value,
                    _ => value,
                };
                Expr::bin(Bin::Eq, self.expr(value)?, Expr::Null)
            }
            Node::EqNullable { op, left, right } => {
                let (a, b) = (self.expr(left)?, self.expr(right)?);
                let Some(spelling) = ops::spelling(op) else {
                    return not_yet("an operator without a spelling");
                };
                if spelling == Spelling::Bin(Bin::Eq) {
                    return Ok(Expr::bin(Bin::Eq, a, b));
                }
                let sides = vec![Expr::name("a"), Expr::name("b")];
                let eq = ops::apply(spelling, sides, |f| self.temper(f));
                let same = Expr::Closure {
                    params: vec!["a".into(), "b".into()],
                    marker: Marker::Plain,
                    body: Body::Expr(Box::new(eq)),
                };
                self.temper("equalOrNull").call(vec![a, b, same])
            }
            Node::Coalesce { left, right } if matches!(p.nodes.get(right), Node::Null {}) => {
                self.expr(left)?
            }
            Node::Coalesce { left, right } => {
                let l = self.expr(left)?;
                self.wants_num = wants_num;
                Expr::bin(Bin::Coalesce, l, self.expr(right)?)
            }
            Node::OrElse { .. } | Node::Catch { .. } | Node::BlockValue { .. } => {
                match self.hoist.contains(&id) {
                    true => self.hoisted(id)?,
                    false => self.in_place(id)?,
                }
            }
            Node::FunctionLiteral { .. } => self.literal(id)?,
            Node::FunctionRef { target } => self.function_ref(target)?,
            Node::CallValue { callee, args, .. } => {
                let f = self.expr(callee)?;
                f.call(self.args(p.nodes.list(args))?)
            }
            Node::Await { promise, .. } => {
                if self.marker != Marker::Async {
                    return not_yet("an await outside an async block");
                }
                self.wants_num = false;
                let promise = self.expr(promise)?;
                let mut settled = self.temper("settled");
                if let (true, Expr::Name(f)) = (wants_num, &settled) {
                    settled = Expr::name(format!("{f}<{}>", self.ty(p.nodes.ty(id))?));
                }
                Expr::Await(Box::new(settled.call(vec![promise])))
            }
            other => return not_yet(format!("a {} expression", other.kind().name())),
        })
    }

    /// An `Int64`'s literal, or where JavaScript's numbers, which Dart may
    /// be compiled to, can't hold it, as its halves: Dart rejects such a
    /// literal there.
    fn int64(&mut self, n: i64) -> Expr {
        if n.unsigned_abs() <= 1 << 53 {
            return Expr::Int(n);
        }
        let halves = vec![Expr::Int(n >> 32), Expr::Int(n & 0xFFFF_FFFF)];
        self.temper("int64").call(halves)
    }

    fn op(&mut self, id: NodeId, op: temper_tmpl::ops::Op, args: &[NodeId]) -> R<Expr> {
        let p = self.p;
        let Some(spelling) = ops::spelling(op) else {
            return not_yet("an operator without a spelling");
        };
        if spelling == Spelling::Cat {
            return self.cat(id);
        }
        // A negated literal is a literal, wrapped as its type wraps.
        if let (Spelling::Unary(Unary::Neg) | Spelling::WrappedUnary(Unary::Neg), &[arg]) =
            (spelling, args)
        {
            match p.nodes.get(arg) {
                Node::Int32Lit { value } => return Ok(Expr::Int(value.wrapping_neg().into())),
                Node::Int64Lit { value } => return Ok(self.int64(value.wrapping_neg())),
                Node::Float64Lit { value } if value.is_finite() => return Ok(Expr::Float(-value)),
                _ => {}
            }
        }
        let arithmetic = matches!(
            spelling,
            Spelling::Wrapped(Bin::Add | Bin::Sub)
                | Spelling::Bin(Bin::Add | Bin::Sub | Bin::Mul)
                | Spelling::Method("remainder")
        );
        let mut written = Vec::new();
        for (i, &a) in args.iter().enumerate() {
            self.wants_num = arithmetic && i == 1;
            written.push(self.expr(a)?);
        }
        self.wants_num = false;
        Ok(ops::apply(spelling, written, |f| self.temper(f)))
    }

    /// For core's `StringIndex` or `NoStringIndex`, how an int is checked
    /// to be one.
    fn string_index(&self, ty: TypeId) -> Option<Bin> {
        let decl = nominal_decl(self.p, ty)?;
        match self.whole.qname(decl).as_str() {
            "core.type StringIndex" => Some(Bin::Ge),
            "core.type NoStringIndex" => Some(Bin::Lt),
            _ => None,
        }
    }

    /// A handler or a block's value that runs before its statement: a
    /// block's statements go first and its value stays in place; a handler
    /// is a `try` that sets a fresh local, which takes its place.
    fn hoisted(&mut self, id: NodeId) -> R<Expr> {
        let p = self.p;
        if let Node::BlockValue { stmts, value } = p.nodes.get(id) {
            for &s in p.nodes.list(stmts) {
                // Two blocks' locals may share a name, apart, but not side
                // by side.
                if let Node::Let { local, .. } = p.nodes.get(s) {
                    let name = self.name(local);
                    if self.whole.shared.get(&name).is_some_and(|&n| n > 1) {
                        let fresh = self.temporary(&name);
                        self.renamed.insert(local, fresh);
                    }
                }
            }
            let mut pre = Vec::new();
            self.in_order(p.nodes.list(stmts), &mut pre)?;
            let e = match p.nodes.get(value) {
                Node::OrElse { .. } | Node::Catch { .. } | Node::BlockValue { .. } => {
                    self.pre.append(&mut pre);
                    return self.hoisted(value);
                }
                _ => self.value_after(value, &mut pre)?,
            };
            self.pre.append(&mut pre);
            return Ok(e);
        }
        let ty = p.nodes.ty(id);
        let mut pre = Vec::new();
        if ty == TypeId::VOID {
            self.sink(id, &Sink::Drop, &mut pre)?;
            self.pre.append(&mut pre);
            return Ok(Expr::Null);
        }
        let name = self.temporary("t");
        pre.push(Stmt::Local {
            keyword: "",
            ty: Some(self.ty(ty)?),
            name: name.clone(),
            value: None,
        });
        self.sink(id, &Sink::Assign(Expr::name(name.clone())), &mut pre)?;
        self.pre.append(&mut pre);
        Ok(Expr::name(name))
    }

    /// One that can't run first, as a function called where it's made.
    fn in_place(&mut self, id: NodeId) -> R<Expr> {
        let p = self.p;
        let mut awaits = false;
        let mut jumps = temper_tmpl::declared_errors::jumps_out(p, id);
        walk_own(p, id, &mut |n| match p.nodes.get(n) {
            Node::Await { .. } => awaits = true,
            Node::Return { .. } | Node::Yield { .. } => jumps = true,
            _ => {}
        });
        if jumps {
            return not_yet("a jump from inside an expression that can't run first");
        }
        let mut body = Vec::new();
        let outer = std::mem::take(&mut self.loops);
        let sunk = self.sink(id, &Sink::Return, &mut body);
        self.loops = outer;
        sunk?;
        let run = Expr::Closure {
            params: Vec::new(),
            marker: if awaits { Marker::Async } else { Marker::Plain },
            body: Body::Block(body),
        }
        .call(Vec::new());
        Ok(match awaits {
            true => Expr::Await(Box::new(run)),
            false => run,
        })
    }

    /// A chain of `String.cat` as one interpolated string, literals
    /// joined.
    fn cat(&mut self, id: NodeId) -> R<Expr> {
        fn flatten(p: &Program, id: NodeId, parts: &mut Vec<NodeId>) {
            match p.nodes.get(id) {
                Node::Op { op, args, .. } if ops::spelling(op) == Some(Spelling::Cat) => {
                    for &a in p.nodes.list(args) {
                        flatten(p, a, parts);
                    }
                }
                _ => parts.push(id),
            }
        }
        let mut parts = Vec::new();
        flatten(self.p, id, &mut parts);
        let mut holes: Vec<Hole> = Vec::new();
        let add = |holes: &mut Vec<Hole>, hole: Hole| match (holes.last_mut(), hole) {
            (Some(Hole::Text(last)), Hole::Text(more)) => last.push_str(&more),
            (_, hole) => holes.push(hole),
        };
        for part in parts {
            match self.expr(part)? {
                Expr::Str(s) => add(&mut holes, Hole::Text(s)),
                // `'$n'`, a number's text, as itself.
                Expr::Interpolated(inner) => {
                    for hole in inner {
                        add(&mut holes, hole);
                    }
                }
                e => add(&mut holes, Hole::Expr(e)),
            }
        }
        holes.retain(|h| !matches!(h, Hole::Text(s) if s.is_empty()));
        Ok(match holes.as_slice() {
            [] => Expr::Str(String::new()),
            [Hole::Text(s)] => Expr::Str(s.clone()),
            _ => Expr::Interpolated(holes),
        })
    }
}

/// Whether a method is Dart's `toString()`, which shows an object: one of
/// an interface's too, as a class's own then is what it asks for.
fn is_to_string(p: &Program, method: DeclId) -> bool {
    p.decls.get(method).kind == DeclKind::Method
        && p.name(method) == "toString"
        && p.signature(method)
            .is_some_and(|s| s.params.is_empty() && s.pass == TypeId::STRING)
}

/// Whether a type names a type parameter anywhere.
fn names_type_param(p: &Program, ty: TypeId) -> bool {
    match p.types.get(ty) {
        TypeData::TypeParam { .. } => true,
        TypeData::Nullable(inner) | TypeData::Never(inner) => names_type_param(p, inner),
        TypeData::Nominal { args, .. } => {
            (p.types.list(args).iter()).any(|&a| names_type_param(p, a))
        }
        TypeData::Function { params, result } => {
            names_type_param(p, result)
                || (p.types.list(params).iter()).any(|&a| names_type_param(p, a))
        }
        TypeData::Result { pass, .. } => names_type_param(p, pass),
        _ => false,
    }
}

/// Names a prefix never takes, as the translator prints them.
const BUILTIN: &[&str] = &["a", "b", "print", "identical", "main"];

/// A name that starts with `_`, which Dart would keep to its file, with it
/// last.
fn visible(name: &str) -> String {
    let bare = name.trim_start_matches('_');
    let lead = name.len() - bare.len();
    let first = if bare.is_empty() || bare.starts_with(|c: char| c.is_ascii_digit()) {
        "x"
    } else {
        ""
    };
    format!("{first}{bare}{}", "_".repeat(lead))
}

/// Statements up to the first that never ends normally.
fn reachable(mut stmts: Vec<Stmt>) -> Vec<Stmt> {
    if let Some(i) = stmts.iter().position(stops) {
        stmts.truncate(i + 1);
    }
    stmts
}

/// Whether statements never end normally, by what Dart sees.
fn ends(stmts: &[Stmt]) -> bool {
    stmts.iter().any(stops)
}

fn stops(s: &Stmt) -> bool {
    match s {
        Stmt::Break(_) | Stmt::Continue(_) | Stmt::Return(_) | Stmt::Rethrow => true,
        Stmt::Expr(Expr::Throw(_)) => true,
        // The runtime's `panic`, and Dart's own, whose results are `Never`.
        Stmt::Expr(Expr::Call(f, _)) => match &**f {
            Expr::Name(n) => n.starts_with("temper") && n.ends_with(".panic"),
            Expr::Member(_, n) => n == "throwWithStackTrace",
            _ => false,
        },
        Stmt::Block(body) => ends(body),
        Stmt::If { then, els, .. } => ends(then) && ends(els),
        Stmt::Try { body, catch } => ends(body) && ends(&catch.body),
        _ => false,
    }
}

/// The loop a jump without a label would leave or continue: for a
/// `break`, maybe a `switch` (`DeclId::NONE`).
fn innermost(loops: &[DeclId], brk: bool) -> Option<DeclId> {
    match brk {
        true => loops.last().copied(),
        false => loops.iter().rev().copied().find(|l| !l.is_none()),
    }
}

/// Whether a value has a handler or a block's value in it, outside
/// function literals.
fn has_statements(p: &Program, id: NodeId) -> bool {
    match p.nodes.get(id) {
        Node::OrElse { .. } | Node::Catch { .. } | Node::BlockValue { .. } => true,
        Node::FunctionLiteral { .. } => false,
        _ => p.nodes.kids(id).iter().any(|&k| has_statements(p, k)),
    }
}

/// Whether a node itself, its parts aside, changes nothing and can't fail.
fn changes_nothing(p: &Program, id: NodeId) -> bool {
    match p.nodes.get(id) {
        Node::Op { op, .. } => op.pure(),
        Node::BoolLit { .. }
        | Node::Int32Lit { .. }
        | Node::Int64Lit { .. }
        | Node::Float64Lit { .. }
        | Node::StringLit { .. }
        | Node::VoidLit {}
        | Node::TypeValue { .. }
        | Node::This {}
        | Node::Null {}
        | Node::Omitted {}
        | Node::IsNull { .. }
        | Node::NonNull { .. }
        | Node::AsNullable { .. }
        | Node::Upcast { .. }
        | Node::Downcast { .. }
        | Node::ToFun { .. }
        | Node::FromFun { .. }
        | Node::EqNullable { .. }
        | Node::Is { .. }
        | Node::Identical { .. }
        | Node::FunctionRef { .. }
        | Node::FunctionLiteral { .. } => true,
        _ => false,
    }
}

/// Whether a value, dropped, needn't be written.
fn no_effects(p: &Program, id: NodeId) -> bool {
    match p.nodes.get(id) {
        Node::FunctionLiteral { .. } => return true,
        Node::Local { .. }
        | Node::GetModuleLet { .. }
        | Node::GetField { .. }
        | Node::And { .. }
        | Node::Or { .. }
        | Node::IfValue { .. } => {}
        _ if !changes_nothing(p, id) => return false,
        _ => {}
    }
    p.nodes.kids(id).iter().all(|&k| no_effects(p, k))
}

/// A dropped value without the conversions around it, which check
/// nothing.
fn unconverted(p: &Program, mut id: NodeId) -> NodeId {
    while let Node::NonNull { value } | Node::AsNullable { value } | Node::Upcast { value } =
        p.nodes.get(id)
    {
        id = value;
    }
    id
}
