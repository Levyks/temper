//! Sealed types and `when` (notes/typing.md, "Sealed types and `when`"):
//! an `if` chain without a final `else`, as `when` makes, whose `is`
//! checks of one name cover every subtype of a sealed interface that the
//! name's type is, never reaches its missing `else`, so the chain's value
//! is the join of its branches', and the `else` panics, as Kotlin
//! Temper's `anyExhaustiveSealedType` and `replaceVoidishPanics` make it.
//! A sealed subtype is covered by a check of it or by checks that cover
//! its own subtypes, and a nullable name's null by an `== null`.
//!
//! A `when` with `is` checks of a sealed type that leave a subtype out,
//! and no `else`, is an error naming what's missing (issue #25), a
//! statement too, where a new subtype would otherwise be ignored without
//! a word. An `if` chain that wasn't written as a `when` is left alone.

use super::Settle;
use crate::builtins::{Builtin, Function};
use crate::core::{self, CLASS_SEALED};
use crate::library::{Level, Message};
use crate::scope::SymbolId;
use crate::settle::Fact;
use crate::types::TypeData;
use std::collections::{HashMap, HashSet};
use temper_syntax::ast::Value;
use temper_syntax::tree::{NodeId, NodeKind};

impl Settle {
    /// Whether `block`, the empty block standing for an `if`'s missing
    /// `else`, is never reached, noted in [`super::Typing::unreachable`].
    pub(super) fn unreachable_else(&mut self, block: NodeId, forced: bool) -> Result<bool, Fact> {
        if self.typing.unreachable.contains(&block) {
            return Ok(true);
        }
        let tree = &self.lib.tree;
        let else_of = |tree: &temper_syntax::tree::Tree, parent: NodeId, kid: NodeId| {
            tree.kind(parent) == NodeKind::If && tree.children(parent).get(2) == Some(&kid)
        };
        if tree.kind(block) != NodeKind::Block || !tree.children(block).is_empty() {
            return Ok(false);
        }
        let Some(parent) = self.typing.parent(block) else {
            return Ok(false);
        };
        if !else_of(tree, parent, block) {
            return Ok(false);
        }
        // The chain's first `if`, then each condition in order.
        let mut head = parent;
        while let Some(up) = self.typing.parent(head) {
            if !else_of(tree, up, head) {
                break;
            }
            head = up;
        }
        let mut conditions = Vec::new();
        let mut at = head;
        loop {
            let kids = tree.children(at);
            conditions.push(kids[0]);
            if kids[2] == block {
                break;
            }
            at = kids[2];
        }
        // An arm with several tests, `is A, is B ->`, is `if (is A) { true }
        // else { is B }`, as `||` is.
        let mut tests = Vec::new();
        conditions.reverse();
        while let Some(cond) = conditions.pop() {
            match *tree.children(cond) {
                [first, yes, later]
                    if tree.kind(cond) == NodeKind::If
                        && self.lib.value(yes) == Some(&Value::Bool(true)) =>
                {
                    conditions.extend([later, first]);
                }
                _ => tests.push(cond),
            }
        }
        let mut subject = None;
        let mut checked: HashSet<SymbolId> = HashSet::new();
        let mut checks_null = false;
        for test in tests {
            let tree = &self.lib.tree;
            let &[callee, value, against] = tree.children(test) else {
                continue;
            };
            if tree.kind(test) != NodeKind::Call {
                continue;
            }
            let is_check = match self.scopes.resolved_builtin(callee) {
                Some(Builtin::Function(Function::Is)) => true,
                Some(Builtin::Function(Function::Eq)) if self.is_null(against) => false,
                _ => continue,
            };
            let Some(name) = self.lib.name(value) else {
                continue;
            };
            match subject {
                None => subject = Some((name, value)),
                // Checks of another name end it.
                Some((n, _)) if n != name => break,
                Some(_) => {}
            }
            if !is_check {
                checks_null = true;
                continue;
            }
            // `is T?` checks for null too.
            let t = match self.eval_type(against) {
                t if let TypeData::Nullable(inner) = *self.typing.types.get(t) => {
                    checks_null = true;
                    inner
                }
                t => t,
            };
            if let Some(class) = self.class_symbol_of(t) {
                checked.insert(class);
            }
        }
        let Some((_, first)) = subject.filter(|_| !checked.is_empty()) else {
            return Ok(false);
        };
        // The name's own type must be the sealed type's, or below.
        // A type parameter's is its bound's.
        let declared = self.expr_type(first, forced)?;
        let subject_type = self.typing.types.upper(declared);
        let (subject_type, nullable) = match *self.typing.types.get(subject_type) {
            TypeData::Nullable(inner) => (inner, true),
            _ => (subject_type, false),
        };
        let own = self.class_symbol_of(subject_type);
        let subtypes = self.all_sealed_subtypes().clone();
        let mut covered = false;
        let mut missing: Option<Vec<SymbolId>> = None;
        for &sealed in subtypes.keys() {
            let sealed_type = self.typing.types.intern(TypeData::Class(sealed));
            let below = self.typing.types.supertype_as(subject_type, sealed_type);
            if below.is_none() {
                continue;
            }
            if covers(&subtypes, sealed, &checked, 0) {
                covered = true;
            } else if own == Some(sealed) {
                let mut left = Vec::new();
                uncovered(&subtypes, sealed, &checked, 0, &mut left);
                missing = Some(left).filter(|left| !left.is_empty());
            }
        }
        let lacks_null = nullable && !checks_null;
        if covered && !lacks_null {
            self.typing.unreachable.insert(block);
            return Ok(true);
        }
        let left = match (covered, missing) {
            (true, _) => Vec::new(),
            (false, Some(left)) => left,
            (false, None) => return Ok(false),
        };
        if !self.when_subjects.contains_key(&block) {
            return Ok(false);
        }
        let mut names: Vec<String> = (left.into_iter())
            .map(|s| {
                let t = self.typing.types.intern(TypeData::Class(s));
                self.show(t)
            })
            .collect();
        if lacks_null {
            names.push("null".into());
        }
        // An error, reported once checked: it's no `Void` that a place
        // wanting a value would report too.
        self.typing.uncovered.insert(block, names);
        self.typing.unreachable.insert(block);
        Ok(true)
    }

    /// Reports a `when` of a sealed type whose cases don't cover it, at
    /// its subject, given the empty block standing for its missing `else`.
    pub(super) fn check_when_covers(&mut self, block: NodeId) {
        let Some(&subject) = self.when_subjects.get(&block) else {
            return;
        };
        let _ = self.unreachable_else(block, false);
        if let Some(names) = self.typing.uncovered.get(&block) {
            let message = Message::WhenNotExhaustive(names.clone());
            let span = self.lib.tree.span(subject);
            self.lib.report(Level::Error, message, span);
        }
    }

    /// The class of a generic type given arguments, by its base.
    fn class_symbol_of(&self, t: crate::types::TypeId) -> Option<SymbolId> {
        match *self.typing.types.get(self.typing.types.base(t)) {
            TypeData::Class(s) => Some(s),
            _ => None,
        }
    }

    /// Each sealed interface of the library, by its symbol, with the
    /// classes and interfaces that extend it directly, worked out once.
    fn all_sealed_subtypes(&mut self) -> &HashMap<SymbolId, Vec<SymbolId>> {
        if self.typing.sealed_subtypes.is_none() {
            let mut classes = Vec::new();
            for i in 0..self.lib.tree.len() as u32 {
                let node = NodeId(i);
                if self.lib.tree.kind(node) == NodeKind::Class {
                    classes.push(node);
                }
            }
            let mut out: HashMap<SymbolId, Vec<SymbolId>> = HashMap::new();
            for &c in &classes {
                if self.lib.tree.data(c) & CLASS_SEALED != 0
                    && let Some(s) = self.scopes.resolved(core::class_parts(&self.lib.tree, c).0)
                {
                    out.entry(s).or_default();
                }
            }
            for &c in &classes {
                let Some(own) = self.scopes.resolved(core::class_parts(&self.lib.tree, c).0) else {
                    continue;
                };
                let supers = core::class_parts(&self.lib.tree, c).1.to_vec();
                for s in supers {
                    let t = self.eval_type(s);
                    if let Some(sup) = self.class_symbol_of(t)
                        && let Some(subs) = out.get_mut(&sup)
                    {
                        subs.push(own);
                    }
                }
            }
            self.typing.sealed_subtypes = Some(out);
        }
        self.typing.sealed_subtypes.as_ref().expect("just made")
    }
}

/// Each sealed interface's direct subtypes.
type Subtypes = HashMap<SymbolId, Vec<SymbolId>>;

/// How deep sealed interfaces may nest, against ones that, in error,
/// extend each other.
const MAX_DEPTH: u32 = 64;

/// Whether checks for `checked` cover every value of `class`: one is of it,
/// or it's sealed and they cover each of its subtypes.
fn covers(subtypes: &Subtypes, class: SymbolId, checked: &HashSet<SymbolId>, depth: u32) -> bool {
    checked.contains(&class)
        || depth < MAX_DEPTH
            && (subtypes.get(&class)).is_some_and(|subs| {
                !subs.is_empty() && (subs.iter()).all(|&s| covers(subtypes, s, checked, depth + 1))
            })
}

/// The subtypes of a sealed interface that checks for `checked` leave
/// out: one that's itself sealed is given by its own subtypes only where
/// some of them are checked.
fn uncovered(
    subtypes: &Subtypes,
    sealed: SymbolId,
    checked: &HashSet<SymbolId>,
    depth: u32,
    out: &mut Vec<SymbolId>,
) {
    for &sub in subtypes.get(&sealed).into_iter().flatten() {
        if covers(subtypes, sub, checked, depth) || out.contains(&sub) {
            continue;
        }
        if depth < MAX_DEPTH && some_checked(subtypes, sub, checked, depth) {
            uncovered(subtypes, sub, checked, depth + 1, out);
        } else {
            out.push(sub);
        }
    }
}

/// Whether some check is for a type below a sealed interface.
fn some_checked(
    subtypes: &Subtypes,
    sealed: SymbolId,
    checked: &HashSet<SymbolId>,
    depth: u32,
) -> bool {
    depth < MAX_DEPTH
        && (subtypes.get(&sealed).into_iter().flatten())
            .any(|&s| checked.contains(&s) || some_checked(subtypes, s, checked, depth + 1))
}
