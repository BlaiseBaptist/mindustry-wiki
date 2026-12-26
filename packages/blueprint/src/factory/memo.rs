//! Results shared by the searches with and without banks, which try mostly the same layouts.

use std::cell::RefCell;
use std::collections::HashMap;

use crate::hub_anneal::hub_anneal_pack;
use crate::hub_ports::run_nn_packer;
use crate::types::{Fed, HubOpts, Lay, LayoutArgs, Stage};

type Laid = Result<Option<Lay>, String>;

/// Keys are the `Debug` text of every argument, so only an identical call is reused.
#[derive(Default)]
pub(super) struct Memo {
    /// Each result with the signatures its call added to `args.attempted`.
    laid: RefCell<HashMap<String, (Laid, Vec<String>)>>,
    hubs: RefCell<HashMap<String, Option<Lay>>>,
}

impl Memo {
    pub(super) fn layout(&self, order: &[Stage], args: &LayoutArgs) -> Laid {
        let key = format!("{order:?}{args:?}");
        if let Some((laid, added)) = self.laid.borrow().get(&key) {
            if let Some(attempted) = &args.attempted {
                attempted.borrow_mut().extend(added.iter().cloned());
            }
            return laid.clone();
        }
        let tried = |from: usize| -> Vec<String> {
            let attempted = args.attempted.as_ref().map(|a| a.borrow());
            attempted.map_or_else(Vec::new, |a| a.iter().skip(from).cloned().collect())
        };
        let before = args.attempted.as_ref().map_or(0, |a| a.borrow().len());
        let laid = crate::layout::layout(order, args);
        self.laid.borrow_mut().insert(key, (laid.clone(), tried(before)));
        laid
    }

    pub(super) fn hub_anneal_pack(&self, fed: &Fed, opts: &HubOpts) -> Option<Lay> {
        self.hub(format!("anneal{fed:?}{opts:?}"), || hub_anneal_pack(fed, opts))
    }

    pub(super) fn run_nn_packer(&self, fed: &Fed, no_excess: bool, seed: f64) -> Option<Lay> {
        self.hub(format!("nn{fed:?}{no_excess}{seed:?}"), || {
            run_nn_packer(fed, no_excess, seed)
        })
    }

    fn hub(&self, key: String, pack: impl FnOnce() -> Option<Lay>) -> Option<Lay> {
        if let Some(lay) = self.hubs.borrow().get(&key) {
            return lay.clone();
        }
        let lay = pack();
        self.hubs.borrow_mut().insert(key, lay.clone());
        lay
    }
}
