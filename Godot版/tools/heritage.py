"""Read immutable reference data via an isolated, fresh instance of HTML 28.0."""
from pathlib import Path
import os
import json
from playwright.sync_api import sync_playwright

TABLES = """
gateTable marks15 chips23 route23 person8 lead12 lessonGates cast8 places8 doors8 inn8 parent8 walkAreas8 skies8 tracks8 chapters9 endings9 pattern9
paths9 channelDesc9 sigils9 ranks handStats bonusLimit11 fits11 gems11 decor11 scenes11 cups11 familiars lairs11
folkGoods goods28 stock matSites resources townNames npcNames voices extraDrops
heroRects ladyRects monsterRects mageRects12 emberRects12 spellRects fxRects4 auraRects4 badges auras spiritColors
pairs10 chains10 joint10 namesFx normal guard bossCards10 phases10 clues10 tests22 ranks22 trials13 stages13 chapterStart13 vows13 arc13 tales13 finalEcho13 follow13 paths13
season14 role14 acts14 seasons14 notes14 skills14 clues14 sprites14 orders14 cookLabels14 scents14 bells14 riders14
bays16 hulls16 bottles16 cargo16 mail16 fav16 price16 guest16 grid16 story16 seaVoices16 finds16 tips16 foe16 breeds17 rods17 trophies17
actors18 acts18 namesGate18 tales18 starMobs19 stars19 floors19 paths19 pathInfo19 skyModes19
tales20 doors20 switches20 paths20 species21 crops21 mile21 homes21 regions23 cards23 cardGates23 titles23
scripts25 shapes25 scenes25 tails25 colors25 target25 seed25 labels12 guide13 lessons short15 tales26
cascades pools currents flora12 ledges12 floors runeNames sealNames zSteps
""".split()
KEYS = """progress world story chronicle union house tides seasons seaway fishing rainCase starlit
invites wildbook heart album23 theatre affinity4 sword4 life workshop training plus""".split()
with sync_playwright() as pw:
    browser = pw.chromium.launch(channel="chrome")
    page = browser.new_page()
    page.goto(os.getenv("YUNXIU_HTML", "http://127.0.0.1:25325/"))
    page.wait_for_function("gameReady")
    assert "28.0" in page.title()
    page.click('[data-do="continue15"]')
    data = page.evaluate("""([tables, keys])=>{
      const res={initial:{}};
      const clean=o=>JSON.parse(JSON.stringify(o,(k,v)=>k==='edges'?undefined:v));
      for (const k of keys) res.initial[k]=clean(state[k]);
      for (const k of tables) {
        try {
          const val=eval(k);
          if(typeof val!='function' && val!==undefined) res[k]=clean(val);
        }catch{}
      }
      return res;
    }""", [TABLES, KEYS])
    print("Not static:", " ".join(k for k in TABLES if k not in data))
    print(" ".join(f"{k}:{len(v)}" for k,v in data.items() if isinstance(v,(dict,list))))
    assert len(data["scripts25"])==4 and len(data["species21"])==14
    Path("data/heritage.json").write_text(json.dumps(data,ensure_ascii=False,indent=1),encoding="utf8")
    browser.close()
