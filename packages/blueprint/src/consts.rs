//! Top-level constants of gen/blueprint.js, with the JS comments that justify them.
//! Rates are `f64` because the JS mixes them into float arithmetic; grid sizes are `i32`.

/// BridgeCheck measured 11.06 items/s through a saturated bridge-conveyor chain.
pub const BUS_MAX: f64 = 11.0;
/// TransportCheck measured 15 items/s for ducts, armored ducts, duct bridges,
/// duct routers and underflow ducts.
pub const DUCT_MAX: f64 = 15.0;
/// Vars.maxSchematicSize (tile selection).
pub const SCHEM_MAX: i32 = 64;
/// Schematics.read, for verified banked imports only.
pub const SCHEM_IMPORT_MAX: i32 = 128;
/// A 400 units/s shared liquid circuit (production and merges).
pub const PIPE_MAX: f64 = 400.0;
/// 600-675 units/s on one external inlet feeding a manifold.
pub const PIPE_MAX_EXTERNAL: f64 = 600.0;

/// Directions: index into [`DIRS`] / [`SIDES`]. `3` (down/south) has no name in the JS.
pub const R: i32 = 0;
pub const U: i32 = 1;
pub const L: i32 = 2;
/// `dirs`: unit steps for rot 0..3 (east, north, west, south).
pub const DIRS: [[i32; 2]; 4] = [[1, 0], [0, 1], [-1, 0], [0, -1]];
/// `sides`: names for rot 0..3.
pub const SIDES: [&str; 4] = ["east", "north", "west", "south"];

pub const SERPULO_PIPE: &str = "pulse-conduit";
pub const SERPULO_BRIDGE: &str = "bridge-conveyor";
pub const PHASE: &str = "phase-conveyor";

/// Power node laser range (tiles).
pub const RANGE: i32 = 6;
/// Power node link limit.
pub const MAX_LINKS: usize = 10;
/// BridgeCheck measured 30 items/s through a phase conveyor chain.
pub const BUS_MAX_PHASE: f64 = 30.0;
/// TransportCheck measured 5 items/s for copper and 11.25 for titanium.
/// Titanium belts cover the bridge bus cap.
pub const BELT_MAX: f64 = 4.0;

/// Neural floorplan scorer weights used by hubAnnealPack (`NN_FLOORPLAN`): 12 features, 16 hidden tanh units.
pub struct NnFloorplan {
    pub w1: [f64; 192],
    pub b1: [f64; 16],
    pub w2: [f64; 16],
    pub b2: f64,
}
pub const NN_FLOORPLAN: NnFloorplan = NnFloorplan {
    w1: [
        -0.178, -0.777, 0.085, 0.496, 0.317, -0.1, -0.218, -0.098, -0.068, 0.206, -0.31, -0.089, 0.548, -0.219, 0.178,
        0.155, -0.174, 0.263, -0.396, 0.741, 0.604, 0.576, -0.313, 0.244, 0.062, -0.047, 0.521, -0.501, -0.388, 0.09,
        -0.207, -0.458, -0.147, 0.173, 0.071, 0.288, -0.126, 0.675, -0.079, -0.406, 0.433, 0.431, -0.177, 0.463, 0.344,
        -0.167, 0.49, 0.656, 0.0, 0.15, -0.269, 0.151, -0.005, 0.594, -0.033, 0.06, -0.139, 0.293, -0.156, 0.385, 0.25,
        0.167, 0.241, -0.021, 0.155, -0.247, 0.108, 0.062, 0.139, -0.028, -0.199, -0.371, 0.242, 0.394, 0.051, -0.063,
        -0.418, 0.264, 0.542, -0.046, 0.337, 0.001, -0.034, 0.272, -0.317, 0.38, 0.033, 0.142, 0.128, -0.303, -0.05,
        -0.255, -0.451, -0.155, 0.534, -0.275, -0.331, 0.1, 0.135, 0.101, -0.304, -0.397, 0.705, 0.25, 0.509, 0.558,
        -0.32, 0.04, 0.355, -0.029, -0.304, 0.466, 0.165, 0.025, 0.089, 0.492, 0.421, -0.517, 0.03, 0.051, -0.426,
        -0.557, 0.228, 0.516, 0.599, 0.011, -0.457, 0.355, 0.482, -0.528, 0.134, 0.315, -0.303, -0.078, 0.652, 0.297,
        0.455, 0.183, -0.027, -0.064, 0.207, -0.008, 0.168, 0.089, -0.511, 0.178, 0.316, 0.16, 0.083, -0.268, -0.556,
        0.39, -0.022, 0.038, 0.094, 0.264, -0.154, 0.219, 0.363, -0.218, -0.313, 0.104, -0.238, -0.217, -0.406, 0.358,
        -0.155, 0.684, -0.087, -0.495, 0.006, -0.509, -0.351, -0.038, -0.029, -0.387, -0.267, -0.102, -0.04, -0.259,
        -0.12, 0.023, -0.088, -0.249, 0.356, -0.433, 0.026, -0.591, 0.076, 0.455, 0.039, -0.203,
    ],
    b1: [
        0.066, 0.136, 0.2, 0.111, -0.005, -0.001, 0.089, -0.227, 0.232, 0.444, 0.384, -0.272, -0.245, -0.248, 0.242,
        0.362,
    ],
    w2: [
        -0.245, 0.143, 0.145, 0.548, -0.082, -0.289, 0.075, -0.046, -0.216, 0.046, 0.259, 0.136, -0.196, -0.132, 0.103,
        -0.346,
    ],
    b2: 0.0,
};
