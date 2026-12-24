//! Dense production shelves for the stock T5 tree. Positions are the lower
//! left corners of the machines. Reuse the tree's port, bridge and power passes.
use super::*;

#[derive(Clone, Copy, Debug)]
pub(super) struct Shelf {
    pub phase: i32,
    pub surge: i32,
    pub silicon: i32,
    pub trunk: i32,
}

impl Shelf {
    fn compact_compressors(pk: &mut Pack, x:i32, t4:usize, t5:usize){
        pk.cold(x+5,0,U,90.,"oil");
        for y in 1..=3 {pk.p("liquid-router",x+5,y);}
        for dx in 1..=8 {if dx!=5{pk.p("liquid-router",x+dx,3);}}
        let mut lo=vec![];
        for dx in [3,6] {
            lo.push(pk.machine("plastanium-compressor",x+dx,1));
            pk.inlet("titanium",2.,x+dx,0,U);
        }
        let mut hi=vec![];
        for dx in [1,4,7] {
            hi.push(pk.machine("plastanium-compressor",x+dx,4));
            if dx!=1 {pk.unload(x+dx-1,4,Some("titanium"));}
        }
        pk.raw(hi[0],"titanium",6.);
        pk.send(&hi,t4,"plastanium");
        pk.send(&lo,t5,"plastanium");
    }
    // One bank per 300 s: south oil + titanium, a vault for smelting and
    // weaving, one for alloy, and one for the two reconstructor silicon feeds.
    pub(super) fn place(self, pk: &mut Pack, x: i32, t4: usize, t5: usize, bank_rate: f64) {
        let Self {phase:p, surge:a, silicon:s, ..} = self;
        if p < 12 { Self::compact_compressors(pk,x,t4,t5); }else{
        let comp = pk.compressors(x, 2);
        pk.send(&comp[0], t4, "plastanium");
        pk.send(&comp[1], t5, "plastanium");
        }
        let bank = pk.put("vault", x + 4, p, 3, 0, None, false);
        let surge = pk.put("vault", x + 4, a, 3, 0, None, false);
        let silicon = pk.put("vault", x + 4, s, 3, 0, None, false);
        let mut smelt = vec![];
        let mut weave = vec![];
        let mut alloy = vec![];
        for left in [true,false] {
            let side = x + if left {1} else {8};
            let seam = x + if left {3} else {7};
            let mut si = vec![];
            for dy in [-1,2] {
                smelt.push(pk.machine("silicon-smelter",side,p+dy));
                pk.unload(seam,p+dy.max(0),None);
                si.push(pk.machine("silicon-smelter",side,s+dy));
                pk.unload(seam,s+dy.max(0),None);
            }
            let col = x + if left {3} else {6};
            let tap = x + if left {4} else {6};
            weave.push(pk.machine("phase-weaver",col,p-3));
            pk.unload(tap,p-1,None);
            if left {
                weave.push(pk.machine("phase-weaver",col,p+4));
                pk.unload(tap,p+3,None);
            }
            si.push(pk.machine("silicon-smelter",col,s+if left {-3} else {4}));
            pk.unload(tap,s+if left {-1} else {3},None);
            pk.send(&si,if left {t4} else {t5},"silicon");
            alloy.push(pk.machine("surge-smelter",x+if left {0} else {8},a));
            pk.unload(seam,a,None);
            pk.unload(seam,a+2,None);
        }
        alloy.push(pk.machine("surge-smelter",x+4,a-4));
        pk.unload(x+4,a-1,None);
        pk.unload(x+6,a-1,None);
        pk.send(&smelt,surge,"silicon");
        pk.send(&weave,t5,"phase-fabric");
        pk.send(&alloy,t5,"surge-alloy");
        pk.raw(bank,"coal",6.);
        pk.raw(bank,"thorium",bank_rate*1400.);
        pk.raw(bank,"sand",71./3.);
        pk.raw(surge,"copper",bank_rate*1500.);
        pk.raw(surge,"lead",7.);
        pk.raw(surge,"titanium",3.5);
        pk.raw(silicon,"coal",9.);
        pk.raw(silicon,"sand",18.);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::types::FedProduct;
    fn reign() -> Fed {
        let mut fed = Fed::default();
        let mut lane = Vec::new();
        for (i,block) in ["ground-factory","additive-reconstructor","multiplicative-reconstructor","exponential-reconstructor","tetrative-reconstructor"].into_iter().enumerate(){
            lane.push(Stage {block:block.into(),size:[3,3,5,7,9][i],unit:true,unit_rate:Some(1./[15.,10.,30.,90.,240.][i]),..Default::default()});
        }
        lane[0].unit_config=Some("dagger".into());
        lane[0].inputs.insert("lead".into(),1.);
        lane[3].out="scepter".into();
        for block in ["graphite-press","kiln","phase-weaver","plastanium-compressor","silicon-smelter","surge-smelter"]{
            fed.stages.push(Stage{block:block.into(),..Default::default()});
        }
        fed.stages.push(Stage{lane:Some(lane),..Default::default()});
        fed.products.insert("reign".into(),FedProduct{kind:"unit".into(),rate:1./60.,..Default::default()});
        fed
    }
    #[test]
    #[ignore]
    fn search(){
        let fed=reign();
        for phase in 10..=13{
            for surge in phase+10..=phase+11{
                for silicon in surge+6..=surge+7{
                    for trunk in silicon+11..=44 {
                        let shelf=Shelf{phase,surge,silicon,trunk};
                        if let Some(l)=pack(&fed,shelf){
                            eprintln!("{shelf:?} {}x{}",l.width,l.height);
                            break;
                        }
                    }
                }
            }
        }
    }
}
