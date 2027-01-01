//! A library's own host code ([`temper_tmpl::host`]): its `.dart` files are
//! copied beside the modules' own, each at its place in `lib/src`, and a
//! module's is the `_connected.dart` in its directory. A connected
//! function that takes host code applies its parameters' defaults, then
//! calls that file's function of its name; and a connected class that does
//! is that file's class of its name, which the module exports as its own.
//! Host code imports the module it's beside (`import 'work.dart';`), and
//! has all that it declares, exported or not.

use super::{Import, R, Translator, not_yet};
use crate::OutFile;
use crate::tree::{Expr, Function, Stmt};
use temper_tmpl::analysis::defaults;
use temper_tmpl::{DeclId, Kids, Module, Node, NodeId, Program, host};

/// The names by which a connected declaration's backend list can mean this
/// backend.
pub const NAMES: &[&str] = &["dart"];

/// Where a module's host code is, relative to the library's root.
pub fn path(module: &Module) -> String {
    match module.path.as_str() {
        "" => "_connected.dart".to_string(),
        dir => format!("{dir}/_connected.dart"),
    }
}

/// A host file's path in `lib/src`, its directories named as modules'
/// are.
pub(super) fn placed(path: &str) -> String {
    let mut parts: Vec<String> = path.split('/').map(str::to_string).collect();
    let last = parts.len() - 1;
    for dir in &mut parts[..last] {
        *dir = crate::names::snake(dir);
    }
    parts.join("/")
}

/// The library's host files, as the package has them.
pub fn files(p: &Program) -> Vec<OutFile> {
    (host::files(p, &[".dart"]).into_iter())
        .map(|f| OutFile {
            path: format!("{}/lib/src/{}", p.library.name, placed(&f.path)),
            text: f.text.clone(),
        })
        .collect()
}

/// Whether a class is its module's host code's own.
pub(super) fn is_host_class(p: &Program, decl: DeclId) -> bool {
    host::uses_host(p, decl, NAMES)
}

impl Translator<'_> {
    /// Fails, naming the file, where the module has no host code.
    pub(super) fn need_host(&self, decl: DeclId) -> R<()> {
        let p = self.p;
        let module = p.modules.iter().find(|m| m.decl == self.here);
        let want = module.map_or_else(|| "_connected.dart".into(), path);
        if self.in_tests {
            return not_yet(format!(
                "host code for what only tests reach, {}",
                p.name(decl)
            ));
        }
        match p.host.files.iter().any(|f| f.path == want) {
            true => Ok(()),
            false => not_yet(format!("{}'s host code, with no {want}", p.name(decl))),
        }
    }

    /// A connected function whose host code runs instead of its Temper
    /// body: its parameters' defaults, then `return connected.sum(i, j);`.
    pub(super) fn host_wrapper(
        &mut self,
        item: NodeId,
        decl: DeclId,
        params: Kids,
        body: Option<NodeId>,
    ) -> R<Function> {
        let p = self.p;
        self.need_host(decl)?;
        self.begin(item);
        let written = self.params(params)?;
        let defaults = body.map(|b| defaults(p, b)).unwrap_or_default();
        let mut stmts = Vec::new();
        for d in &defaults {
            self.stmt(d.stmt, &mut stmts)?;
        }
        let args = (p.nodes.list(params).iter())
            .filter_map(|&param| match p.nodes.get(param) {
                Node::Param { decl } => Some(decl),
                _ => None,
            })
            .map(|param| {
                let local = defaults.iter().find(|d| d.param == param);
                Expr::name(self.name(local.map_or(param, |d| d.local)))
            })
            .collect();
        let call = self.from(Import::Host, p.name(decl)).call(args);
        let result = self.result(decl)?;
        stmts.push(match result.as_str() {
            "void" => Stmt::Expr(call),
            _ => Stmt::Return(Some(call)),
        });
        Ok(Function {
            doc: self.doc(decl)?,
            result,
            name: self.name(decl),
            generics: self.type_params(decl)?,
            params: Some(written),
            body: Some(stmts),
            ..Function::default()
        })
    }
}
