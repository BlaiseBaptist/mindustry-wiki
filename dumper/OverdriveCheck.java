import arc.*; import arc.backend.headless.*; import arc.util.*; import mindustry.*; import mindustry.content.*; import mindustry.core.*; import mindustry.game.*; import mindustry.gen.*; import mindustry.world.*; import java.util.*;
/** Sustained speed of a plastanium compressor beside an overdrive projector or dome,
 *  with unlimited inputs and a cheat team for power, in both build orders. */
public class OverdriveCheck implements ApplicationListener {
  public static void main(String[] a){ Vars.platform=new Platform(){}; Vars.net=new mindustry.net.Net(Vars.platform.getNet()); Log.level=Log.LogLevel.err; new HeadlessApplication(new OverdriveCheck(), t->{t.printStackTrace();System.exit(1);}); }
  public void init(){
    Core.settings.setDataDirectory(Core.files.local("build/tmpconfig")); Vars.loadLocales=false; Vars.headless=true; Vars.loadSettings(); Vars.init();
    Core.bundle=I18NBundle.createBundle(new arc.files.Fi("vendor/assets/bundles/bundle"), Locale.ROOT); UI.loadColors(); mindustry.ui.Fonts.loadContentIconsHeadless(); Vars.content.createBaseContent(); Vars.content.init();
    Vars.state.rules=new Rules(); Vars.world.loadGenerator(40,40,t->t.each((x,y)->t.set(x,y,new Tile(x,y,Blocks.stone,Blocks.air,Blocks.air)))); Vars.state.set(GameState.State.playing);
    Team team=Team.sharded; Vars.state.rules.teams.get(team).cheat=true;
    for (int cfg = 1; cfg < 3; cfg++) for (boolean domeFirst : new boolean[]{true, false}) {
      Block od = cfg == 2 ? Blocks.overdriveDome : Blocks.overdriveProjector; boolean phase = cfg > 0;
      Block blk = Blocks.plastaniumCompressor;
      if (domeFirst) Vars.world.tile(20,10).setBlock(od,team,0);
      Vars.world.tile(10,10).setBlock(blk,team,0);
      if (!domeFirst) Vars.world.tile(20,10).setBlock(od,team,0);
      Building b=Vars.world.build(10,10), d=Vars.world.build(20,10);
      int made=0; int T=60*3000;
      for(int i=0;i<T;i++){ Time.delta=1f; Time.time+=1f; Vars.state.tick++;
        b.items.set(Items.titanium,10); b.liquids.set(Liquids.oil, blk.liquidCapacity);
        if (phase) { d.items.set(Items.silicon, 10); d.items.set(Items.phaseFabric, 10); }
        Groups.update();
        made+=b.items.get(Items.plastanium); b.items.remove(Items.plastanium,b.items.get(Items.plastanium));
      }
      var p = (mindustry.world.blocks.defense.OverdriveProjector)od;
      boolean boosted = phase && p.hasBoost;
      System.out.printf(Locale.ROOT,"%s%s, %s placed first: %.5fx (nominal %.2fx, model %.5fx)%n", od.name, boosted ? " + phase" : "",
          domeFirst ? "booster" : "crafter", made/3000f, p.speedBoost + (boosted ? p.speedBoostPhase : 0),
          (p.reload * (p.speedBoost + (boosted ? p.speedBoostPhase : 0)) + 1) / (p.reload + 1));
      Vars.world.tile(10,10).setAir(); Vars.world.tile(20,10).setAir();
    }
    System.exit(0);
  }
}
