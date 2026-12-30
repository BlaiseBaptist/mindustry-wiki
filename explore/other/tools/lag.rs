//! lag SECONDS FILES: the most smelter-ticks lost from the empty start, by random hostile legs (each leg kept if it loses more).
use sim2::{*, adversary::*, print::Print, orders::Orders};
struct Rng(u64);
impl Rng { fn next(&mut self)->u64{ self.0=self.0.wrapping_add(0x9E3779B97F4A7C15); let mut z=self.0; z=(z^(z>>30)).wrapping_mul(0xBF58476D1CE4E5B9); z=(z^(z>>27)).wrapping_mul(0x94D049BB133111EB); z^(z>>31)} fn below(&mut self,n:u64)->u64{self.next()%n} }
fn main(){ let a:Vec<String>=std::env::args().skip(1).collect(); let secs:f64=a[0].parse().unwrap();
 for f in &a[1..] { let p=match Print::parse(&std::fs::read_to_string(f).unwrap()){Ok(p)=>p,Err(e)=>{println!("{f} {e}");continue}};
  let o=Options{timing:Timing::Nominal,feed:FeedCount::Pattern,exact_clock:true,..Options::default()};
  let site=p.site(&o).unwrap().0; let all=Orders::new(&site,&o).unwrap(); let t0=std::time::Instant::now(); let mut best=0; let mut r=Rng(5); let mut n=0u64;
  while t0.elapsed().as_secs_f64()<secs { let mut ws=vec![all.sample(r.next())];
   for _ in 0..40 { let mut nx=vec![]; for w in &ws { for _ in 0..6 { let mut v=w.clone(); let h=|r:&mut Rng| match r.below(5){0|1=>Habit::Late,2=>Habit::Flood,3=>Habit::Upto(1+r.below(4) as u32),_=>Habit::Every(2+r.below(38) as u32)}; let l=Leg{ticks:5+r.below(120) as u32,habits:vec![h(&mut r),h(&mut r)]}; l.run(&mut v); n+=1; nx.push((lost(&v)+r.below(20) as i64,v)); } }
     nx.sort_by_key(|x|-x.0); nx.truncate(8); ws=nx.into_iter().map(|x|x.1).collect(); for w in &ws { let s=w.spare.1 as i64; best=best.max(lost(w)/s.max(1)); } } }
  println!("{best:5} {n:7} legs {}",f.rsplit('/').next().unwrap()); } }
