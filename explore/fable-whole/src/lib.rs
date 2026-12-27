//! Tick simulator for silicon prints (smelter, conveyor, titanium conveyor, power node).
//! The tick rules are a transcription of model/Machine.bend (itself a transcription of the
//! v160.9 game). Two port conventions:
//!   * legacy: the trial's single coal inlet, sand inlet, outlet and node (for the recorded traces)
//!   * port rules P1-P7: any number of inlets/outlets on the tight box edge, several nodes.
pub mod layout;
pub mod sim;
pub mod power;
pub mod gen;
pub mod score;
pub mod sat;
