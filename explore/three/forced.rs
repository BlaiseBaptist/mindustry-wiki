//! forced PRINT16.json SECONDS: starts the print in the phases in which A's belt is busiest on paper (drain6.cpp): L ends with H, E just before R, R 14 to
//! 25 ticks before H. Stocks, unloader timers, orders and supply at random; A has 5 finished silicon. Fewest of A's silicon out over 120, 240, 480 ticks.
//! Needs World::force and force_lift (set a smelter's progress and items, an unloader's timer and last item), which are not in sim2.
use sim2::{*, adversary::*, print::Print}; use std::sync::Mutex;
struct Rng(u64);
impl Rng { fn next(&mut self) -> u64 { self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15); let mut z = self.0; z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9); z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB); z ^ (z >> 31) } fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize } }
fn main(){ let a: Vec<String> = std::env::args().skip(1).collect(); let p = Print::parse(&std::fs::read_to_string(&a[0]).unwrap()).unwrap();
 let secs:u64=a[1].parse().unwrap(); let t0=std::time::Instant::now(); let out=Mutex::new((vec![vec![0u64;14];3],0u64,vec![(99i64,String::new());3]));
 std::thread::scope(|s| for th in 0..3u64 { let (p,out)=(&p,&out); s.spawn(move || { let mut rng=Rng(th*771+5); let mut h=vec![vec![0u64;14];3]; let mut n=0u64; let mut best=vec![(99i64,String::new());3];
  while t0.elapsed().as_secs()<secs { let seed=rng.next(); let mut q=Rng(seed);
   let o = Options { feed: FeedCount::Pattern, neighbors: Neighbors::Shuffled(q.next()), counters: Counters::Random(q.next()), exact_clock: true, ..Options::default() };
   let site=p.site(&o).unwrap().0; let mut w=World::new(&site,&o).unwrap();
   let mk=|q:&mut Rng,l:usize| Leg { ticks: 1 + q.below(l) as u32, habits: (0..2).map(|_| match q.below(5) { 0 | 1 => Habit::Late, 2 => Habit::Flood, 3 => Habit::Upto(1 + q.below(4) as u32), _ => Habit::Every(2 + q.below(38) as u32) }).collect() };
   for _ in 0..4 { mk(&mut q,100).run(&mut w); }
   let hp=q.below(40) as i64; let d=14+q.below(12) as i64; let e=q.below(6) as i64; let l=q.below(3) as i64-1; let ap=q.below(40) as i64;
   let ph=[ap,hp+d,hp,hp+l,hp+d+e]; let lo=3+q.below(6); let lv=|q:&mut Rng| (lo+q.below(11-lo)) as u32;
   for b in 0..5 { let it=[lv(&mut q),lv(&mut q),if b==0 {5} else {0}]; w.force(b, ph[b].rem_euclid(40) as u32, it); }
   for b in [6,8] { w.force_lift(b, q.below(60) as u32, q.below(3) as u8); }
   let c0=w.crafts()[0]; let start=w.now; let mut marks=[0i64;3]; let mut fed=0i64; let long=[10,60,500][q.below(3)];
   while w.now-start<480 { let leg=mk(&mut q,long); if w.holds(0)[2]<3 { w.put(0,2,4); fed+=4; }
     leg.each(&mut w, |w| { let t=w.now-start; let n=5+fed+(w.crafts()[0]-c0) as i64-w.holds(0)[2] as i64; for (k,m) in [120,240,480].iter().enumerate() { if t==*m { marks[k]=n; } } }); }
   n+=1; for k in 0..3 { let m=[3,6,12][k]; h[k][((marks[k]*4/m) as usize).min(13)]+=1; if marks[k]<best[k].0 { best[k]=(marks[k],format!("seed {} phases {:?}",seed,ph)); } } }
  let mut g=out.lock().unwrap(); g.1+=n; for k in 0..3 { for j in 0..14 { g.0[k][j]+=h[k][j]; } if best[k].0<g.2[k].0 { g.2[k]=best[k].clone(); } } }); });
 let g=out.into_inner().unwrap(); println!("{} starts; A makes 3, 6, 12 in 120, 240, 480 ticks",g.1); for k in 0..3 { println!("{} ticks: fewest out {:?}; by quarters of what it makes: {:?}",[120,240,480][k],g.2[k],g.0[k]); } }
