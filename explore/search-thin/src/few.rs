//! A short vector without allocation.
use std::ops::{Deref, DerefMut};
#[derive(Clone, Copy)]
pub struct Few<T: Copy, const N: usize> { n: u8, v: [T; N] }
impl<T: Copy, const N: usize> Few<T, N> {
    pub fn new(fill: T) -> Self { Few { n: 0, v: [fill; N] } }
    pub fn push(&mut self, x: T) { assert!((self.n as usize) < N, "too many open things for this build"); self.v[self.n as usize] = x; self.n += 1; }
    pub fn clear(&mut self) { self.n = 0; }
    pub fn remove(&mut self, i: usize) { for j in i..self.n as usize - 1 { self.v[j] = self.v[j + 1]; } self.n -= 1; }
    pub fn retain(&mut self, mut f: impl FnMut(&T) -> bool) { let mut k = 0; for i in 0..self.n as usize { let x = self.v[i]; if f(&x) { self.v[k] = x; k += 1; } } self.n = k as u8; }
}
impl<T: Copy, const N: usize> Deref for Few<T, N> { type Target = [T]; fn deref(&self) -> &[T] { &self.v[..self.n as usize] } }
impl<T: Copy, const N: usize> DerefMut for Few<T, N> { fn deref_mut(&mut self) -> &mut [T] { &mut self.v[..self.n as usize] } }
impl<T: Copy + std::fmt::Debug, const N: usize> std::fmt::Debug for Few<T, N> { fn fmt(&self, f: &mut std::fmt::Formatter) -> std::fmt::Result { self[..].fmt(f) } }
