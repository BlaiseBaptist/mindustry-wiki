//! drain PRINT16.json SECONDS RATE: A always has 4 or more finished silicon (more are put in when it runs low), and hostile supply tries to keep its
//! belt busy. The fewest of A's silicon that got out per 40 ticks (it makes 1), over windows of 120, 240, 480, 960 and 1920 ticks, and the phase
//! of R's craft after H's in the worst case. For sim2's src/bin (claude/bend2-check).
use sim2::{*, adversary::*, print::Print}; use std::sync::Mutex; use std::collections::VecDeque;
struct Rng(u64);
impl Rng { fn next(&mut self) -> u64 { self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15); let mut z = self.0; z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9); z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB); z ^ (z >> 31) } fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize } }
#[derive(Clone)] struct V { w: World, put: i64, log: VecDeque<i64>, base: i64 }
const WIN: [usize; 5] = [120, 240, 480, 960, 1920];
fn outs(v: &V) -> i64 { v.put + v.w.crafts()[0] as i64 - v.w.holds(0)[2] as i64 }
fn main(){ let a: Vec<String> = std::env::args().skip(1).collect(); let r:f64=a[2].parse().unwrap(); let text=std::fs::read_to_string(&a[0]).unwrap().replace("\"rate\":7.5", &format!("\"rate\":{}", r)).replace("\"rate\":15", &format!("\"rate\":{}", 2.0*r)); let p = Print::parse(&text).unwrap();
 let secs:u64=a[1].parse().unwrap(); let t0=std::time::Instant::now(); let out=Mutex::new((vec![9e9f64;5],0u64));
 std::thread::scope(|s| for th in 0..3u64 { let (p,out)=(&p,&out); s.spawn(move || { let mut rng=Rng(th*77+31);
  while t0.elapsed().as_secs()<secs { let o = Options { feed: FeedCount::Pattern, neighbors: Neighbors::Shuffled(rng.next()), counters: Counters::Random(rng.next()), exact_clock: true, ..Options::default() };
   let site=p.site(&o).unwrap().0; let mut w=World::new(&site,&o).unwrap();
   let longest=[2,5,12,40][rng.below(4)]; let calm=rng.below(2)==0;
   let mk=|rng:&mut Rng,l:usize| Leg { ticks: 1 + rng.below(l) as u32, habits: (0..2).map(|_| if calm && rng.below(4)>0 { Habit::Flood } else { match rng.below(6) { 0..=2 => Habit::Late, 3 => Habit::Flood, 4 => Habit::Upto(1 + rng.below(4) as u32), _ => Habit::Every(2 + rng.below(38) as u32) } }).collect() };
   for _ in 0..rng.below(80) { mk(&mut rng,200).run(&mut w); }
   let mut marks=vec![9e9f64;5]; let mut kept=vec![V { w, put: 0, log: VecDeque::new(), base: 0 }]; let start=kept[0].w.now;
   while kept[0].w.now-start<2600 { let mut all=vec![];
     for x in &kept { for _ in 0..8 { let mut v=x.clone(); let leg=mk(&mut rng,longest);
        let h=v.w.holds(0)[2]; if h<4 { v.w.put(0,2,5); v.put+=5; if outs(&v)-outs(x)!=0 { v.put+=outs(x)-outs(&v); } }
        let (put,mut log)=(v.put,std::mem::take(&mut v.log)); let mut mk2=marks.clone();
        leg.each(&mut v.w, |w| { let n=put + w.crafts()[0] as i64 - w.holds(0)[2] as i64; log.push_back(n); if log.len()>1921 { log.pop_front(); } let l=log.len(); for (k,m) in WIN.iter().enumerate() { if l>*m { mk2[k]=mk2[k].min((n-log[l-1-m]) as f64*40.0/ *m as f64); } } });
        marks=mk2; v.log=log; let t=(v.w.now-start) as f64; let n=outs(&v)-v.base; let l=v.log.len(); let rec=if l>160 { (v.log[l-1]-v.log[l-161]) as f64 } else { n as f64 };
        all.push((t/30.0 - n as f64 - rec + rng.below(10) as f64/30.0, v)); } }
     all.sort_by(|a,b| b.0.partial_cmp(&a.0).unwrap()); all.truncate(8); kept=all.into_iter().map(|x| x.1).collect(); }
   let mut g=out.lock().unwrap(); g.1+=1; for k in 0..5 { g.0[k]=g.0[k].min(marks[k]); } } }); });
 let g=out.into_inner().unwrap(); println!("rate {}: {} beams; fewest of A's silicon out per 40 ticks, over {:?} ticks: {:.2?}", r,g.1,WIN,g.0); }
