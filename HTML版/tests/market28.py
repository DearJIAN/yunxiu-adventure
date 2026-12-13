"""Run against the local development server with a fresh Chrome context."""
import sys
from pathlib import Path
from playwright.sync_api import sync_playwright

out = Path(__file__).resolve().parents[1] / 'docs/shots/2026-12-13/market28'
out.mkdir(parents=True, exist_ok=True)
with sync_playwright() as pw:
    b = pw.chromium.launch(channel='chrome')
    p = b.new_page(viewport=dict(width=1600,height=900))
    p.set_default_timeout(5000)
    errors = []
    p.on('pageerror',lambda e:errors.append(str(e)))
    p.on('response',lambda r:errors.append(r.url) if r.status>=400 else None)
    p.goto(sys.argv[1])
    p.wait_for_function("gameReady",timeout=30000)
    ev = p.evaluate
    def button(k):
        return p.locator('[data-do="'+k+'"]').first
    def shot(name):
        p.wait_for_timeout(400)
        p.screenshot(path=out/(name+'.jpg'),quality=86)
    button('continue15').click()
    ev("open26(3)")
    for k in ['c26_page_0','c26_el_0_0','c26_cat_1']:
        x=button(k)
        x.hover()
        assert x.evaluate("e=>getComputedStyle(e).backgroundColor==='rgba(0, 0, 0, 0)' && getComputedStyle(e).backgroundImage==='none'"), k
    assert button('c26_page_3').get_attribute('aria-pressed')=='true'
    shot('hover')
    assert ev("""()=>{
        const s={items:Array(28).fill(3),herb:4};
        ensureItems4(s);
        return s.items[27]===3 && s.items[28]===0 && s.items.length===36 &&
          new Set([...gear.slice(-8).map((_,i)=>gearIcon(152+i)),...goods28.map((_,i)=>itemIcon4(28+i))]).size===16
    }""")
    ev("()=>{stock().cash=1500;shop(4)}")
    for i in [28,29]:
        button('buyItem4_'+str(i)).click()
    ev("open26(1)")
    button('c26_cat_4').click()
    shot('herb')
    for i in [28,29]:
        button('c26_use_'+str(i)).click()
    assert ev("itemCount4(30)===1&&itemCount4(31)===1&&stock().brewed===2")
    ev("shop(0)")
    for i in [32,33]:
        button('buyItem4_'+str(i)).click()
    ev("open26(1)")
    button('c26_cat_3').click()
    shot('cake')
    ev("shop(3)")
    for i in [34,35]:
        button('buyItem4_'+str(i)).click()
    ev("open26(1)")
    button('c26_cat_5').click()
    shot('lamp')
    seen=ev("zone().seen.length")
    button('c26_use_34').click()
    assert ev('zone().seen.length')>seen
    ev("()=>{stock().brewed=4;stock().picked=5;stock().fights=12;looseShelf()}")
    for i in range(152,160):
        button('folkGear_'+str(i)).click()
    ev("open26(2)")
    for i,name in [(154,'peach'),(155,'water'),(158,'fan')]:
        button('c26_row_'+str(ev('choices26().indexOf('+str(i)+')'))).click()
        shot(name)
    assert ev("""()=>{
        save();const restored=migrate(JSON.parse(JSON.stringify(state)));
        return restored.owned.includes(159)&&restored.items[35]===1&&restored.items[34]===0
    }""")
    assert ev("""()=>{
        closePanel();wear(156);state.mp=1;
        beginFight({type:4,n:1,size:1,trial:true});
        const u=battle.actor=battle.allies[0];
        for(const i of [30,31,33,35]){
          u.status.poison=2;battle.fx=null;
          cast(battleItems4()[i],u);impact(battle.fx);
          if(itemCount4(i)||(i===30||i===35)&&u.status.poison||i===33&&!u.status.spdUp)return false;
        }
        return u.shield>0
    }""")
    assert ev("""()=>{
        endBattle();
        const herbs=resources().filter(o=>o.type===19);
        stock().picked=11;
        for(const o of herbs)gather(o);
        if(!itemCount4(28)||!itemCount4(29))return false;
        wear(159);wear(154);
        for(let i=0;i<8&&weather8()!==1;i++)workshop().hour=i*180;
        beginFight({type:4,n:1,size:1,trial:true,fog:true});
        const u=battle.actor=battle.allies[0],x=battle.foes[0];
        if(!u.shield)return false;
        u.v[5]=0;u.v[6]=0;
        const hit=()=>{
            x.hp=x.max=999;
            impact({s:normal,hits:0,targets:[x]});
            return x.max-x.hp
        };
        const fog=hit();battle.o.fog=false;
        const base=hit();
        state.builds[u.id][0]=157;u.hp=1;
        return fog>base&&hit()>base
    }""")
    assert not errors,errors
    print('PASS market28')
    b.close()
