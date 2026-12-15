//! NN-guided Mindustry Serpulo factory floorplan packer.
//! Zero external dependencies; builds for native targets and `wasm32-unknown-unknown`.

pub mod json;
pub mod nn;
pub mod packer;
pub mod router;
pub mod types;
pub mod dock;
pub mod wet;

use crate::json::parse_json;
use crate::nn::PolicyValueNet;
use crate::packer::{pack_factory, PackConfig};
use crate::types::FactoryInput;

/// Pack a factory described by JSON (`{ stages, raw, products, noExcess }`) and return layout JSON.
pub fn pack_factory_json(input_json: &str, seed: u64) -> Result<String, String> {
    let val = parse_json(input_json)?;
    let input = FactoryInput::from_json_val(&val)?;
    let net = PolicyValueNet::default_net();
    let mut cfg = PackConfig::default();
    if seed != 0 {
        cfg.seed = seed;
    }
    let layout = pack_factory(&input, &net, &cfg).ok_or_else(|| "no valid layout found".to_string())?;
    Ok(layout.to_json(None))
}

#[cfg(target_arch = "wasm32")]
mod wasm_ffi {
    use super::pack_factory_json;
    use std::alloc::{alloc as std_alloc, dealloc as std_dealloc, Layout as MemLayout};

    #[no_mangle]
    pub extern "C" fn alloc(len: usize) -> *mut u8 {
        if len == 0 {
            return std::ptr::null_mut();
        }
        let layout = MemLayout::from_size_align(len, 1).unwrap();
        unsafe { std_alloc(layout) }
    }

    #[no_mangle]
    pub extern "C" fn dealloc(ptr: *mut u8, len: usize) {
        if ptr.is_null() || len == 0 {
            return;
        }
        let layout = MemLayout::from_size_align(len, 1).unwrap();
        unsafe { std_dealloc(ptr, layout) }
    }

    static mut LAST_OUT_PTR: *mut u8 = std::ptr::null_mut();
    static mut LAST_OUT_LEN: usize = 0;

    #[no_mangle]
    pub extern "C" fn last_out_ptr() -> *const u8 {
        unsafe { LAST_OUT_PTR }
    }

    #[no_mangle]
    pub extern "C" fn last_out_len() -> usize {
        unsafe { LAST_OUT_LEN }
    }

    /// Pack a factory JSON buffer in WASM memory. Returns 1 on success, 0 on error.
    /// Read result bytes from `[last_out_ptr() .. last_out_ptr() + last_out_len()]`.
    #[no_mangle]
    pub extern "C" fn pack_factory_wasm(ptr: *const u8, len: usize, seed_lo: u32, seed_hi: u32) -> i32 {
        unsafe {
            if !LAST_OUT_PTR.is_null() && LAST_OUT_LEN > 0 {
                dealloc(LAST_OUT_PTR, LAST_OUT_LEN);
                LAST_OUT_PTR = std::ptr::null_mut();
                LAST_OUT_LEN = 0;
            }
        }
        let slice = unsafe { std::slice::from_raw_parts(ptr, len) };
        let input_str = match std::str::from_utf8(slice) {
            Ok(s) => s,
            Err(_) => return 0,
        };
        let seed = ((seed_hi as u64) << 32) | (seed_lo as u64);
        let (ok, out_str) = match pack_factory_json(input_str, seed) {
            Ok(s) => (1, s),
            Err(e) => (0, e),
        };
        let bytes = out_str.into_bytes();
        let out_len = bytes.len();
        let out_ptr = alloc(out_len);
        if !out_ptr.is_null() {
            unsafe {
                std::ptr::copy_nonoverlapping(bytes.as_ptr(), out_ptr, out_len);
                LAST_OUT_PTR = out_ptr;
                LAST_OUT_LEN = out_len;
            }
        }
        ok
    }
}
