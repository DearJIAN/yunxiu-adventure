"""Build test vectors in the ignored cache from a private, temporary Chrome context."""
import json
from pathlib import Path
import subprocess
import sys

from playwright.sync_api import sync_playwright


ROOT = Path(__file__).resolve().parents[1]
HTML = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ROOT.parent / "HTML版"
SAMPLE = json.loads((HTML / "examples/灯影拾年-散场后.json").read_text(encoding="utf-8"))
SUMMARY = """() => {
    syncParty()
    rememberLead()
    const items = bagItems.map(({id}) => itemCount4(id))
    const heroes = state.builds.map((ids, h) => ({
        stats: totals(ids, h),
        speed: speedOf(h),
        vitals: vitals(h),
        slots: ids,
        special: learnedSkills(h).exclusive.map(k => k.name),
        arts: learnedSkills(h).arts.map(k => k.name),
        swaps: gear.map((item, i) => {
            const copy = ids.slice()
            copy[item[1]] = i
            return totals(copy, h)
        })
    }))
    return {
        data: JSON.parse(JSON.stringify(state)),
        items, heroes,
        team: joinedHeroes(),
        cap: gearQualityCap(),
        gates: Object.fromEntries(Object.keys(gateTable).map(id => [id,gateOpen(id)])),
        prices: gear.map((_, i) => [value(i),price(i)]),
        rankValues: gear.map((_, i) => Array.from({length:16}, (_, rank) => value(i,rank)))
    }
}"""
# Test builds with nonzero progression, arbitrary learning order, gems and rolls.
BUILD = """() => {
    state.story.phase=7
    state.chronicle.step=22
    state.lv=23
    state.plus=[2,4,6,8]
    state.hero=2
    state.party=[2,0,3]
    state.affinity4=[0,65,85,100]
    state.sword4=[45,490,180,100]
    state.heart.open=[8,0,1,4,11,9,6]
    state.training.forEach((a,h)=>{
        a.stage=2+5*h
        a.veins=[1,3,5,4,2,1]
        a.known=[11,3,2,0,1,8,9,10]
        state.arts4.known[h]=[12,13,4,0]
    })
    gear.forEach((e,i)=>{
        gainGear(i)
        state.forge[i]=i%16
        state.house.items[i]={roll:[[1,2],[3,5]],lock:false,gem:Math.floor(i/2)%5,star:i%4}
    })
    state.builds=people.map((_,i)=>suits[5+i].ids.slice())
    state.wear=state.builds[state.hero]
    state.loss=[[9,7],[1,10],[13,14],[15,16]]
    const v=totals(state.wear)
    state.hp=v[2]-13; state.mp=v[3]-14
    for (let i=0; i<36; i++) addItem4(i,i+1)
}"""


def collect(url):
    with sync_playwright() as pw:
        browser = pw.chromium.launch(channel="chrome")
        page = browser.new_page(viewport={"width": 1280, "height": 720})
        errors = []
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.goto(url)
        page.wait_for_function("gameReady")
        assert "28.0" in page.title(), "Use the HTML 28.0 baseline"
        page.click('[data-do="continue15"]')
        page.evaluate("()=>{closePanel();save()}")
        rows = {"fresh": page.evaluate(SUMMARY)}
        page.evaluate("""()=>{state.story.phase=5;state.training[1].stage=4;
                         addItem4(1);addItem4(12);state.hp-=30;gainGear(6);
                         state.house.items[6].roll=[[2,6]];save()}""")
        rows["companion"] = page.evaluate(SUMMARY)
        page.evaluate(BUILD)
        rows["trained"] = page.evaluate(SUMMARY)
        page.evaluate("old=>{state=migrate(old);restore()}", SAMPLE["data"])
        rows["epilogue"] = page.evaluate(SUMMARY)
        browser.close()
        assert not errors, errors
        return rows


def main():
    command = ["node", str(HTML / "start.cjs"), "--no-open", "--port=0"]
    with subprocess.Popen(command, cwd=HTML, stdout=subprocess.PIPE,
                          text=True, encoding="utf-8") as server:
        try:
            url = server.stdout.readline().strip()
            if not url.startswith("http://127.0.0.1:"):
                raise RuntimeError("HTML test server failed")
            rows = collect(url)
        finally:
            server.terminate()
    out = ROOT / ".godot/acceptance/html28.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(rows, ensure_ascii=False), encoding="utf-8")
    print(f"HTML 28.0: {len(rows)} test saves at {out}")


if __name__ == "__main__":
    main()
