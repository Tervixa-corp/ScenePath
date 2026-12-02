//! Project-local asset collections. Membership uses existing item metadata, so schema-v19
//! readers preserve it without an unversioned Project field. This is not cloud sync, a copy of
//! media, or a cross-project package: deleting an item also removes its memberships.

use std::collections::{BTreeMap, BTreeSet};

use filmcraft_project::{ItemId, Project};
use serde_json::{Value, json};

use crate::commands::{CommandSpec, NamedKeys, always, bad};
use crate::{Result, Session};

pub const MEMBERSHIP_KEY: &str = "ScenePath Local Collections";
const MAX_COLLECTIONS: usize = 64;
const MAX_NAME_BYTES: usize = 128;

fn name(p: &Value, command: &str) -> Result<String> {
    let n = p.get("collection").and_then(Value::as_str).unwrap_or("").trim();
    if n.is_empty() || n.len() > MAX_NAME_BYTES || n.chars().any(char::is_control) {
        return Err(bad(command, "collection must be 1–128 UTF-8 bytes without control characters"));
    }
    Ok(n.into())
}

fn memberships(project: &Project, id: ItemId) -> std::result::Result<BTreeSet<String>, String> {
    let Some(item) = project.item(id) else { return Err("no such project item".into()) };
    let Some(raw) = item.metadata.get(MEMBERSHIP_KEY) else { return Ok(BTreeSet::new()) };
    // JSON escaping can expand one byte to six; bound before allocating parsed strings.
    if raw.len() > MAX_COLLECTIONS * (MAX_NAME_BYTES * 6 + 3) + 2 {
        return Err("local collection metadata exceeds its limit; preserved without overwriting".into());
    }
    let names: BTreeSet<String> = serde_json::from_str(raw).map_err(|_| "invalid local collection metadata; preserved without overwriting")?;
    if names.len() > MAX_COLLECTIONS || names.iter().any(|n| n.is_empty() || n.len() > MAX_NAME_BYTES || n.trim() != n || n.chars().any(char::is_control)) {
        return Err("invalid local collection metadata; preserved without overwriting".into());
    }
    Ok(names)
}

/// Deterministic local catalog for the GUI and automation. Damaged membership is reported, not
/// treated as an empty collection that a later edit would silently replace.
pub fn catalog(project: &Project) -> Value {
    let mut collections: BTreeMap<String, Vec<Value>> = BTreeMap::new();
    let mut errors = Vec::new();
    for item in project.items.values() {
        match memberships(project, item.id) {
            Ok(names) => {
                for n in names {
                    collections.entry(n).or_default().push(json!({"item": item.id.0, "name": item.name}));
                }
            }
            Err(why) => errors.push(json!({"item": item.id.0, "error": why})),
        }
    }
    json!({"scope": "project-local", "collections": collections, "errors": errors, "copiesMedia": false, "cloudSync": false})
}

fn change(s: &mut Session, p: &Value, add: bool) -> Result<Value> {
    let cmd = if add { "library.add" } else { "library.remove" };
    let collection = name(p, cmd)?;
    let ids: BTreeSet<ItemId> = if let Some(v) = p.get("items") {
        let array = v.as_array().ok_or_else(|| bad(cmd, "items must be an array of project item IDs"))?;
        if array.len() > 4096 {
            return Err(bad(cmd, "at most 4096 items per operation"));
        }
        array.iter().map(|v| v.as_u64().map(ItemId).ok_or_else(|| bad(cmd, "invalid item ID"))).collect::<Result<_>>()?
    } else {
        s.state.project_selection.iter().copied().collect()
    };
    if ids.is_empty() || ids.len() > 4096 {
        return Err(bad(cmd, "select between 1 and 4096 project items or pass items"));
    }
    let mut updates = Vec::new();
    // Validate the whole batch before editing, including the size after addition.
    for id in ids {
        let mut names = memberships(&s.project, id).map_err(|e| bad(cmd, e))?;
        let changed = if add { names.insert(collection.clone()) } else { names.remove(&collection) };
        if names.len() > MAX_COLLECTIONS {
            return Err(bad(cmd, "at most 64 collections per item"));
        }
        if changed {
            let value = if names.is_empty() { None } else { Some(serde_json::to_string(&names).map_err(|e| bad(cmd, e.to_string()))?) };
            updates.push((id, value));
        }
    }
    if !updates.is_empty() {
        s.edit(if add { "Add to Local Collection" } else { "Remove from Local Collection" }, |project, _| {
            for (id, value) in updates {
                let item = project.item_mut(id).ok_or_else(|| bad(cmd, "no such project item"))?;
                if let Some(value) = value {
                    item.metadata.insert(MEMBERSHIP_KEY.into(), value);
                } else {
                    item.metadata.remove(MEMBERSHIP_KEY);
                }
            }
            Ok(())
        })?;
    }
    Ok(catalog(&s.project))
}

pub(crate) fn commands() -> Vec<CommandSpec> {
    vec![
        CommandSpec {
            id: "library.list",
            label: "List Local Collections",
            menu: &[],
            shortcut: None,
            params: "{}",
            enabled: always,
            run: |s, _| Ok(catalog(&s.project)),
            journal: false,
            named: NamedKeys::NONE,
        },
        CommandSpec {
            id: "library.add",
            label: "Add to Local Collection",
            menu: &[],
            shortcut: None,
            params: r#"{"collection":str,"items":[itemId]?}"#,
            enabled: always,
            run: |s, p| change(s, p, true),
            journal: true,
            named: NamedKeys::NONE,
        },
        CommandSpec {
            id: "library.remove",
            label: "Remove from Local Collection",
            menu: &[],
            shortcut: None,
            params: r#"{"collection":str,"items":[itemId]?}"#,
            enabled: always,
            run: |s, p| change(s, p, false),
            journal: true,
            named: NamedKeys::NONE,
        },
    ]
}

#[cfg(test)]
mod tests {
    use super::*;

    fn demo() -> (Session, Vec<u64>) {
        let mut s = Session::default();
        s.execute("file.openDemoProject", json!({})).unwrap();
        let ids = s.project.items.keys().map(|id| id.0).take(2).collect();
        (s, ids)
    }

    #[test]
    fn collection_membership_survives_real_project_encoding_and_undo() {
        let (mut s, ids) = demo();
        let before = s.project.clone();
        s.execute("library.add", json!({"collection": "Shots", "items": ids})).unwrap();
        let expected = catalog(&s.project);
        assert_eq!(expected["collections"]["Shots"].as_array().unwrap().len(), ids.len());
        let loaded = filmcraft_format::decode(&filmcraft_format::encode(&s.project, false)).unwrap();
        assert_eq!(catalog(&loaded.project), expected);
        s.execute("edit.undo", json!({})).unwrap();
        assert_eq!(*s.project, *before);
        s.execute("edit.redo", json!({})).unwrap();
        assert_eq!(catalog(&s.project), expected);
        s.execute("library.remove", json!({"collection": "Shots", "items": ids})).unwrap();
        assert_eq!(*s.project, *before, "membership removal must not delete the assets");
    }

    #[test]
    fn invalid_batches_and_damaged_metadata_are_not_partially_overwritten() {
        let (mut s, ids) = demo();
        for p in [
            json!({"collection":"", "items":ids}),
            json!({"collection":"Shots", "items":[ids[0],u64::MAX]}),
            json!({"collection":"Shots", "items":[ids[0],"bad"]}),
        ] {
            let before = s.project.clone();
            assert!(s.execute("library.add", p).is_err());
            assert_eq!(*s.project, *before);
        }
        std::sync::Arc::make_mut(&mut s.project).item_mut(ItemId(ids[1])).unwrap().metadata.insert(MEMBERSHIP_KEY.into(), "not JSON".into());
        let before = s.project.clone();
        assert!(s.execute("library.add", json!({"collection":"Shots", "items":ids})).is_err());
        assert_eq!(*s.project, *before);
        assert!(!catalog(&s.project)["errors"].as_array().unwrap().is_empty());
    }

    #[test]
    fn hostile_collection_parameters_never_mutate_project_or_history() {
        let (mut s, ids) = demo();
        for p in [
            Value::Null,
            json!([]),
            json!({"collection":true}),
            json!({"collection":"\u{0000}"}),
            json!({"collection":"x".repeat(129)}),
            json!({"collection":"Shots","items":null}),
            json!({"collection":"Shots","items":[ids[0],-1]}),
            json!({"collection":"Shots","items":[ids[0],1.5]}),
            json!({"collection":"Shots","items":vec![ids[0];4097]}),
        ] {
            let before = s.project.clone();
            let undo = s.history.undo.len();
            assert!(s.execute("library.add", p.clone()).is_err(), "{p}");
            assert!(s.execute("library.remove", p).is_err());
            assert_eq!(*s.project, *before);
            assert_eq!(s.history.undo.len(), undo);
        }
        std::sync::Arc::make_mut(&mut s.project).item_mut(ItemId(ids[0])).unwrap().metadata.insert(MEMBERSHIP_KEY.into(), " ".repeat(100_000));
        let before = s.project.clone();
        assert!(s.execute("library.add", json!({"collection":"Shots","items":ids})).is_err());
        assert_eq!(*s.project, *before);
    }

    #[test]
    fn generic_metadata_edits_cannot_replace_collection_bookkeeping() {
        let (mut s, ids) = demo();
        s.execute("library.add", json!({"collection":"Shots", "items":ids})).unwrap();
        let before = s.project.clone();
        assert!(s.execute("metadata.set", json!({"item":ids[0],"fields":{"Description":"partial edit",MEMBERSHIP_KEY:"[]"}})).is_err());
        assert_eq!(*s.project, *before);
    }

    #[test]
    fn selection_is_used_and_repeated_add_does_not_make_an_undo_step() {
        let (mut s, ids) = demo();
        s.state.project_selection = ids.iter().copied().map(ItemId).collect();
        s.execute("library.add", json!({"collection":"References"})).unwrap();
        let count = s.history.undo.len();
        s.execute("library.add", json!({"collection":"References"})).unwrap();
        assert_eq!(s.history.undo.len(), count);
        assert_eq!(catalog(&s.project)["collections"]["References"].as_array().unwrap().len(), ids.len());
    }
}
