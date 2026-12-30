import Base
import ./LastBoard.bend as K
import ./LastPlace.bend as G
import ./LastTreesA.bend as TA
import ./LastTreesB.bend as TB
import ./LastTreesC.bend as TC

def a_same_beside() -> G.Yes(G.beside_ok(G.seats_of(G.a_same()), G.a_same(), TA.foot())):
  {==}

def a_same_seats() -> G.Yes(G.seats_ok(G.seats_of(G.a_same()), G.a_same(), TA.foot())):
  {==}

def a_same_cells() -> G.Yes(G.numbered(G.cells_of(G.a_same()), G.cells_of(G.a_same()), 0n)):
  {==}

def a_same_ovens() -> G.Yes(G.numbered(G.ovens_of(G.a_same()), G.ovens_of(G.a_same()), 0n)):
  {==}

def b_same_beside() -> G.Yes(G.beside_ok(G.seats_of(G.b_same()), G.b_same(), TB.foot())):
  {==}

def b_same_seats() -> G.Yes(G.seats_ok(G.seats_of(G.b_same()), G.b_same(), TB.foot())):
  {==}

def b_same_cells() -> G.Yes(G.numbered(G.cells_of(G.b_same()), G.cells_of(G.b_same()), 0n)):
  {==}

def b_same_ovens() -> G.Yes(G.numbered(G.ovens_of(G.b_same()), G.ovens_of(G.b_same()), 0n)):
  {==}

def c_same_beside() -> G.Yes(G.beside_ok(G.seats_of(G.c_same()), G.c_same(), TC.foot())):
  {==}

def c_same_seats() -> G.Yes(G.seats_ok(G.seats_of(G.c_same()), G.c_same(), TC.foot())):
  {==}

def c_same_cells() -> G.Yes(G.numbered(G.cells_of(G.c_same()), G.cells_of(G.c_same()), 0n)):
  {==}

def c_same_ovens() -> G.Yes(G.numbered(G.ovens_of(G.c_same()), G.ovens_of(G.c_same()), 0n)):
  {==}

def b_flip_beside() -> G.Yes(G.beside_ok(G.seats_of(G.b_flip()), G.b_flip(), TB.foot())):
  {==}

def b_flip_seats() -> G.Yes(G.seats_ok(G.seats_of(G.b_flip()), G.b_flip(), TB.foot())):
  {==}

def b_flip_cells() -> G.Yes(G.numbered(G.cells_of(G.b_flip()), G.cells_of(G.b_flip()), 0n)):
  {==}

def b_flip_ovens() -> G.Yes(G.numbered(G.ovens_of(G.b_flip()), G.ovens_of(G.b_flip()), 0n)):
  {==}

def a_flip_beside() -> G.Yes(G.beside_ok(G.seats_of(G.a_flip()), G.a_flip(), TA.foot())):
  {==}

def a_flip_seats() -> G.Yes(G.seats_ok(G.seats_of(G.a_flip()), G.a_flip(), TA.foot())):
  {==}

def a_flip_cells() -> G.Yes(G.numbered(G.cells_of(G.a_flip()), G.cells_of(G.a_flip()), 0n)):
  {==}

def a_flip_ovens() -> G.Yes(G.numbered(G.ovens_of(G.a_flip()), G.ovens_of(G.a_flip()), 0n)):
  {==}

def a_swap_beside() -> G.Yes(G.beside_ok(G.seats_of(G.a_swap()), G.a_swap(), TA.foot())):
  {==}

def a_swap_seats() -> G.Yes(G.seats_ok(G.seats_of(G.a_swap()), G.a_swap(), TA.foot())):
  {==}

def a_swap_cells() -> G.Yes(G.numbered(G.cells_of(G.a_swap()), G.cells_of(G.a_swap()), 0n)):
  {==}

def a_swap_ovens() -> G.Yes(G.numbered(G.ovens_of(G.a_swap()), G.ovens_of(G.a_swap()), 0n)):
  {==}

def b_swap_beside() -> G.Yes(G.beside_ok(G.seats_of(G.b_swap()), G.b_swap(), TB.foot())):
  {==}

def b_swap_seats() -> G.Yes(G.seats_ok(G.seats_of(G.b_swap()), G.b_swap(), TB.foot())):
  {==}

def b_swap_cells() -> G.Yes(G.numbered(G.cells_of(G.b_swap()), G.cells_of(G.b_swap()), 0n)):
  {==}

def b_swap_ovens() -> G.Yes(G.numbered(G.ovens_of(G.b_swap()), G.ovens_of(G.b_swap()), 0n)):
  {==}

def c_swap_beside() -> G.Yes(G.beside_ok(G.seats_of(G.c_swap()), G.c_swap(), TC.foot())):
  {==}

def c_swap_seats() -> G.Yes(G.seats_ok(G.seats_of(G.c_swap()), G.c_swap(), TC.foot())):
  {==}

def c_swap_cells() -> G.Yes(G.numbered(G.cells_of(G.c_swap()), G.cells_of(G.c_swap()), 0n)):
  {==}

def c_swap_ovens() -> G.Yes(G.numbered(G.ovens_of(G.c_swap()), G.ovens_of(G.c_swap()), 0n)):
  {==}

def b_spin_beside() -> G.Yes(G.beside_ok(G.seats_of(G.b_spin()), G.b_spin(), TB.foot())):
  {==}

def b_spin_seats() -> G.Yes(G.seats_ok(G.seats_of(G.b_spin()), G.b_spin(), TB.foot())):
  {==}

def b_spin_cells() -> G.Yes(G.numbered(G.cells_of(G.b_spin()), G.cells_of(G.b_spin()), 0n)):
  {==}

def b_spin_ovens() -> G.Yes(G.numbered(G.ovens_of(G.b_spin()), G.ovens_of(G.b_spin()), 0n)):
  {==}

def a_spin_beside() -> G.Yes(G.beside_ok(G.seats_of(G.a_spin()), G.a_spin(), TA.foot())):
  {==}

def a_spin_seats() -> G.Yes(G.seats_ok(G.seats_of(G.a_spin()), G.a_spin(), TA.foot())):
  {==}

def a_spin_cells() -> G.Yes(G.numbered(G.cells_of(G.a_spin()), G.cells_of(G.a_spin()), 0n)):
  {==}

def a_spin_ovens() -> G.Yes(G.numbered(G.ovens_of(G.a_spin()), G.ovens_of(G.a_spin()), 0n)):
  {==}

