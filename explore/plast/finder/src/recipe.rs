//! recipes.txt: the machine and what it turns into what.
pub const MAXI: usize = 6;

#[derive(Clone, Debug, Default)]
pub struct Recipe {
    pub name: String,
    pub machine: String,
    pub size: i32,
    pub cost: u32,
    pub cap: u32,
    pub time: u32,
    pub power: bool,
    /// Items in the game's id order; the program counts them from 0.
    pub items: Vec<String>,
    /// Units per craft, by item; 0 for the product.
    pub need: [u32; MAXI],
    pub inputs: Vec<u8>,
    pub product: u8,
    pub amount: u32,
    /// Where an unloader without a setting starts: it looks at the item after this one first (Unloader.rotations = 0).
    pub first: u8,
    /// What one machine drinks: the liquid, units a second.
    pub liquid: Option<(String, f64)>,
}

impl Recipe {
    pub fn load(name: &str) -> Recipe {
        let text = std::fs::read_to_string(std::env::var("RECIPES").unwrap_or("recipes.txt".into())).expect("recipes.txt");
        for l in text.lines() {
            let l = l.split('#').next().unwrap();
            let Some((head, rest)) = l.split_once('|') else { continue };
            let h: Vec<&str> = head.split_whitespace().collect();
            if h[0] != name { continue; }
            let (rest, wet) = match rest.split_once(':') { Some((a, b)) => (a, Some(b)), None => (rest, None) };
            let liquid = wet.map(|b| { let v: Vec<&str> = b.split_whitespace().collect(); (v[0].to_string(), v[1].parse().unwrap()) });
            let (ins, out) = rest.split_once('>').unwrap();
            let stack = |s: &str| { let v: Vec<&str> = s.split_whitespace().collect(); (v[1].parse::<u8>().unwrap(), v[0].to_string(), v[2].parse::<u32>().unwrap()) };
            let ins: Vec<_> = ins.split(',').map(stack).collect();
            let out = stack(out);
            let mut all: Vec<(u8, String)> = ins.iter().chain([&out]).map(|x| (x.0, x.1.clone())).collect();
            all.sort();
            assert!(all.len() <= MAXI);
            let at = |id: u8| all.iter().position(|x| x.0 == id).unwrap() as u8;
            let n = |i: usize| h[i].parse::<u32>().unwrap();
            let mut need = [0; MAXI];
            for i in &ins { need[at(i.0) as usize] = i.2; }
            return Recipe {
                liquid,
                name: name.into(), machine: h[1].into(), size: n(2) as i32, cost: n(3), cap: n(4), time: n(5), power: h[6] == "1",
                need, inputs: ins.iter().map(|i| at(i.0)).collect(), product: at(out.0), amount: out.2,
                first: if all[0].0 == 0 { 0 } else { all.len() as u8 - 1 },
                items: all.into_iter().map(|x| x.1).collect(),
            };
        }
        panic!("no recipe {name}");
    }
    pub fn n(&self) -> usize { self.items.len() }
    /// Product a second of one machine that never stops.
    pub fn rate(&self) -> f64 { self.amount as f64 * 60.0 / self.time as f64 }
    /// Items a second of input i when w product a second is made.
    pub fn use_of(&self, i: u8, w: f64) -> f64 { w * self.need[i as usize] as f64 / self.amount as f64 }
}
