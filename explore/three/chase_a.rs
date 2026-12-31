//! chase_a PRINT16.json SECONDS: like forced.rs, then a beam search over the supply from each start that did worst; how A's backlog goes on. Starts the print in the phases in which A's belt is busiest on paper (drain6.cpp): L ends with H, E just before R, R 14 to
//! 25 ticks before H. Stocks, unloader timers, orders and supply at random; A has 5 finished silicon. Fewest of A's silicon out over 120, 240, 480 ticks.
//! Needs World::force and force_lift (set a smelter's progress and items, an unloader's timer and last item), which are not in sim2.
use sim2::{*, adversary::*, print::Print}; use std::sync::Mutex;
struct Rng(u64);
impl Rng { fn next(&mut self) -> u64 { self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15); let mut z = self.0; z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9); z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB); z ^ (z >> 31) } fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize } }

#[derive(Clone)] struct V { w: World, legs: Vec<Leg> }
fn start(p: &Print, seed: u64) -> (World, Vec<i64>) { let mut q=Rng(seed);
   let o = Options { feed: FeedCount::Pattern, neighbors: Neighbors::Shuffled(q.next()), counters: Counters::Random(q.next()), exact_clock: true, ..Options::default() };
   let site=p.site(&o).unwrap().0; let mut w=World::new(&site,&o).unwrap();
   for _ in 0..4 { mk(&mut q,100).run(&mut w); }
   let hp=q.below(40) as i64; let d=14+q.below(12) as i64; let e=q.below(6) as i64; let l=q.below(3) as i64-1; let ap=q.below(40) as i64;
   let ph=vec![ap,hp+d,hp,hp+l,hp+d+e]; let lo=3+q.below(6);
   for b in 0..5 { let c=(lo+q.below(11-lo)) as u32; let s=(lo+q.below(11-lo)) as u32; w.force(b, ph[b].rem_euclid(40) as u32, [c,s,if b==0 {2} else {0}]); }
   for b in [6,8] { w.force_lift(b, q.below(60) as u32, q.below(3) as u8); } (w,ph) }
fn mk(q:&mut Rng,l:usize)->Leg { Leg { ticks: 1 + q.below(l) as u32, habits: (0..2).map(|_| match q.below(5) { 0 | 1 => Habit::Late, 2 => Habit::Flood, 3 => Habit::Upto(1 + q.below(4) as u32), _ => Habit::Every(2 + q.below(38) as u32) }).collect() } }
fn back(w:&World)->f64 { w.holds(0)[2] as f64*40.0 + w.progress_of()[0]*if w.progress_of()[0]>1.0 {1.0} else {40.0} }
fn main(){ let a: Vec<String> = std::env::args().skip(1).collect(); let p = Print::parse(&std::fs::read_to_string(&a[0]).unwrap()).unwrap();
 let secs:u64=a[1].parse().unwrap(); let t0=std::time::Instant::now(); let out=Mutex::new((0u64,vec![0u64;12],(0i64,String::new())));
 std::thread::scope(|s| for th in 0..3u64 { let (p,out)=(&p,&out); s.spawn(move || { let mut rng=Rng(th*771+9);
  while t0.elapsed().as_secs()<secs {
   // the worst of 400 starts over 300 ticks of random supply
   let mut pick:Vec<(f64,u64)>=(0..400).map(|_| { let sd=rng.next(); let (mut w,_)=start(p,sd); let mut q=Rng(sd^1); while w.now<700 { mk(&mut q,60).run(&mut w); } (back(&w),sd) }).collect(); pick.sort_by(|x,y| y.0.partial_cmp(&x.0).unwrap());
   let sd=pick[0].1; let (w,ph)=start(p,sd); let s0=w.now; let mut kept=vec![V{w,legs:vec![]}]; let mut top=0i64; let mut long=0i64;
   while kept[0].w.now-s0<6000 { let mut all=vec![]; for x in &kept { for _ in 0..10 { let mut v=x.clone(); let leg=mk(&mut rng,[6,20,60][long as usize%3]); long+=1; leg.run(&mut v.w); v.legs.push(leg); all.push((back(&v.w)-(v.w.now-s0) as f64*0.0,v)); } }
     all.sort_by(|a,b| b.0.partial_cmp(&a.0).unwrap()); all.truncate(12); if all[0].1.w.holds(0)[2]==0 && all[0].1.w.now-s0>600 { break } kept=all.into_iter().map(|x| x.1).collect(); top=top.max(kept[0].w.holds(0)[2] as i64); if top>=10 { break } }
   let mut g=out.lock().unwrap(); g.0+=1; g.1[top.min(11) as usize]+=1; if top>g.2.0 { g.2=(top,format!("seed {} phases {:?} at tick {}",sd,ph,kept[0].w.now-s0)); } } }); });
 let g=out.into_inner().unwrap(); println!("{} chases from 2 finished silicon; most A held, how often 0, 1, ..: {:?}; best {:?}",g.0,g.1,g.2); }
