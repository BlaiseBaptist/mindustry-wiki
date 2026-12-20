//! The functions ported so far pass every recorded call (skipped when the fixtures, which live
//! outside git, are not present). Add a function here once its port is complete.

use blueprint::fixtures::{check, fixtures_dir};

fn assert_passes(name: &str) {
    if !fixtures_dir().exists() {
        eprintln!("skipping {name}: no fixtures at {}", fixtures_dir().display());
        return;
    }
    let report = check(name, None).unwrap();
    assert!(report.total > 0, "{name}: no recorded calls");
    if let Some((row, diffs)) = report.failed.first() {
        panic!(
            "{name}: {}/{} fail; first: {} #{}: {} expected {} actual {}",
            report.failed.len(),
            report.total,
            row.case,
            row.n,
            diffs[0].path,
            diffs[0].expected,
            diffs[0].actual
        );
    }
}

#[test]
fn direct_ports() {
    assert_passes("directPorts");
}

#[test]
fn inlets_packed() {
    assert_passes("inletsPacked");
}

#[test]
fn pack_inlets() {
    assert_passes("packInlets");
}

#[test]
fn plan() {
    assert_passes("plan");
}

#[test]
fn minimize_phases() {
    assert_passes("minimizePhases");
}

#[test]
fn feed() {
    assert_passes("feed");
}

#[test]
fn unit_tree_pack() {
    assert_passes("unitTreePack");
}

#[test]
fn hub_anneal_pack() {
    assert_passes("hubAnnealPack");
}

#[test]
fn consolidate_hub_ports() {
    assert_passes("consolidateHubPorts");
}

#[test]
fn run_nn_packer() {
    assert_passes("runNnPacker");
}

#[test]
fn layout() {
    assert_passes("layout");
}

#[test]
fn tile_copies() {
    assert_passes("tileCopies");
}
