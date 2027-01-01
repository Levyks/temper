//! What Dart knows of locals: that one isn't null, or is of a type, as its
//! flow analysis narrows a local once a condition has checked it. A fact
//! here is one that Dart has too, so code may leave out `!` or a cast;
//! without one, code says it, which Dart then may not need.

use super::Translator;
use crate::ops::{self, Spelling};
use crate::tree::Unary;
use std::collections::HashMap;
use temper_tmpl::analysis::{is_subtype, walk};
use temper_tmpl::{DeclId, Node, NodeId, TypeData, TypeId};

/// Each local known not to be null, with the type it's known to be, if
/// that's narrower than its own.
#[derive(Clone, Debug, Default)]
pub(super) struct Facts(HashMap<DeclId, Option<TypeId>>);

impl Facts {
    pub(super) fn forget(&mut self, local: DeclId) {
        self.0.remove(&local);
    }

    /// Only what's known of locals that `keep` has, as a function literal
    /// has it.
    pub(super) fn kept(&self, keep: impl Fn(DeclId) -> bool) -> Facts {
        let kept = self.0.iter().filter(|(d, _)| keep(**d));
        Facts(kept.map(|(&d, &t)| (d, t)).collect())
    }
}

impl Translator<'_> {
    /// Whether Dart narrows a local: one that no function literal sees
    /// change.
    fn narrows(&self, local: DeclId) -> bool {
        let top = self.is_top(local) && !(self.in_init && self.is_init_local(local));
        !(top
            || self.inlined.contains_key(&local)
            || self.whole.captured.contains(&local) && self.changes(local))
    }

    /// Whether Dart sees a local written after it's declared, so that a
    /// function literal has nothing of what's known of it.
    pub(super) fn changes(&self, local: DeclId) -> bool {
        self.whole.assigned.contains(&local) || self.later.contains(&local)
    }

    /// Takes in what a condition's being true, or false, says.
    pub(super) fn learn(&mut self, cond: NodeId, holds: bool) {
        for (local, ty) in self.says(cond, holds) {
            self.know(local, ty);
        }
    }

    /// [`Self::learn`], but of locals that `within` assigns, whose checks
    /// may no longer hold.
    pub(super) fn learn_but(&mut self, cond: NodeId, holds: bool, within: NodeId) {
        let assigned = self.assigned_in(within);
        for (local, ty) in self.says(cond, holds) {
            if !assigned.contains(&local) {
                self.know(local, ty);
            }
        }
    }

    fn know(&mut self, local: DeclId, ty: Option<TypeId>) {
        let known = self.facts.0.get(&local).copied().flatten();
        let narrower = match (ty, known) {
            // Dart narrows to a subtype of what it has alone.
            (Some(t), known) => {
                let own = self.p.types.non_null(self.p.decls.get(local).ty);
                let from = known.unwrap_or(own);
                match is_subtype(self.p, t, from) || from == TypeId::ANY_VALUE {
                    true => Some(t),
                    false => return,
                }
            }
            (None, known) => known,
        };
        self.facts.0.insert(local, narrower);
    }

    /// The locals a condition's outcome narrows, and to what type, or
    /// only to not null.
    fn says(&self, cond: NodeId, holds: bool) -> Vec<(DeclId, Option<TypeId>)> {
        let p = self.p;
        let local = |id: NodeId| match p.nodes.get(id) {
            Node::Local { local } | Node::GetModuleLet { target: local } if self.narrows(local) => {
                Some(local)
            }
            _ => None,
        };
        match p.nodes.get(cond) {
            Node::And { left, right } if holds => {
                let mut all = self.says(left, true);
                all.extend(self.says(right, true));
                all
            }
            Node::Or { left, right } if !holds => {
                let mut all = self.says(left, false);
                all.extend(self.says(right, false));
                all
            }
            Node::Op { op, args, .. } if ops::spelling(op) == Some(Spelling::Unary(Unary::Not)) => {
                match p.nodes.list(args) {
                    &[arg] => self.says(arg, !holds),
                    _ => Vec::new(),
                }
            }
            Node::IsNull { value } if !holds => {
                local(value).map(|l| (l, None)).into_iter().collect()
            }
            Node::Is { ty, value } if holds && self.string_index(ty).is_none() => {
                local(value).map(|l| (l, Some(ty))).into_iter().collect()
            }
            _ => Vec::new(),
        }
    }

    fn assigned_in(&self, id: NodeId) -> Vec<DeclId> {
        let mut found = Vec::new();
        walk(self.p, id, &mut |n| {
            if let Node::Assign { local, .. } | Node::SetModuleLet { target: local, .. } =
                self.p.nodes.get(n)
            {
                found.push(local);
            }
        });
        found
    }

    /// Drops what's known of the locals that a statement assigns.
    pub(super) fn forget_assigned(&mut self, id: NodeId) {
        for local in self.assigned_in(id) {
            self.facts.forget(local);
        }
    }

    /// Whether Dart knows that a value isn't null.
    pub(super) fn is_known_not_null(&self, value: NodeId) -> bool {
        match self.p.nodes.get(value) {
            Node::GetModuleLet { target } => self.facts.0.contains_key(&target),
            Node::Local { local } => {
                // A parameter set to its default in place.
                let set = self.renamed.contains_key(&local)
                    && !matches!(
                        self.p.types.get(self.p.decls.get(local).ty),
                        TypeData::Nullable(_)
                    );
                set || self.facts.0.contains_key(&local)
            }
            _ => false,
        }
    }

    /// Whether Dart knows that a value is of a type.
    pub(super) fn is_known_to_be(&self, value: NodeId, ty: TypeId) -> bool {
        let p = self.p;
        match p.nodes.get(value) {
            Node::NonNull { value } => self.is_known_to_be(value, ty),
            Node::Local { local } | Node::GetModuleLet { target: local } => {
                match self.facts.0.get(&local) {
                    Some(&Some(known)) => known == ty || is_subtype(p, known, ty),
                    _ => false,
                }
            }
            _ => false,
        }
    }
}
