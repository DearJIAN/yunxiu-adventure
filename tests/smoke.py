"""Browser smoke test. Run with Python's Playwright package and installed Chrome."""

import json
from pathlib import Path
from subprocess import PIPE, Popen
from tempfile import TemporaryDirectory
from urllib.request import Request, urlopen

from playwright.sync_api import TimeoutError as PlaywrightTimeout, sync_playwright


ROOT = Path(__file__).resolve().parents[1]


def click(page, action):
    page.locator(f'[data-do="{action}"]').click()


def check_http(url):
    for name, mime in [
        ("", "text/html"), ("src/core/main.js", "text/javascript"),
        ("src/styles/style.css", "text/css"), ("assets/bamboo.webp", "image/webp"),
        ("music/00.mp3", "audio/mpeg"), ("tracks/00", "application/octet-stream"),
    ]:
        with urlopen(Request(url + name, method="HEAD"), timeout=5) as response:
            assert response.headers.get_content_type() == mime, name


def check_game(page, url, downloads):
    errors = []
    bad_responses = []
    page.set_default_timeout(8000)
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.on("response", lambda response: bad_responses.append(response.url)
            if response.status >= 400 or not response.url.startswith(url) else None)
    page.goto(url, wait_until="domcontentloaded")
    page.wait_for_load_state("load")
    assert not errors, errors
    page.wait_for_function("gameReady", timeout=25000)
    assert page.evaluate("Object.keys(images).length === 94")
    assert page.evaluate("""gear.length === 160 && new Set(gear.map(g=>g[0])).size === gear.length &&
        new Set(gear.map((_,i)=>gearIcon(i))).size === gear.length &&
        relic.every((r,i)=>r.loose ? r.s===-1 && r.art===i-looseStart+16 : suits[r.s].ids[gear[i][1]]===i && r.art===r.s*6+gear[i][1])""")
    assert page.evaluate("""() => {
        const grid = document.createElement('div');
        grid.innerHTML = bagItems.map(it => itemIcon4(it.id)).join('');
        document.body.append(grid);
        const icons = [...grid.querySelectorAll('.cons4')].map(el => getComputedStyle(el));
        const folk = [...grid.querySelectorAll('.folk')].map(el => getComputedStyle(el));
        const ok = folk.length === 16 && folk.every((s,i)=>
            s.backgroundImage.includes('folk.webp') &&
            Math.abs(parseFloat(s.backgroundPositionX)-i%4*100/3)<.01 &&
            parseFloat(s.backgroundPositionY)===Math.floor(i/4)*20) && icons.length === 12 && icons.every((s, i) =>
            s.backgroundImage.includes('consumables.webp') &&
            Math.abs(parseFloat(s.backgroundPositionX) - i % 4 * 100 / 3) < .01 &&
            parseFloat(s.backgroundPositionY) === Math.floor(i / 4) * 50);
        grid.remove();
        return ok;
    }""")
    click(page, "continue15")
    page.evaluate("save()")
    page.evaluate("systemMenu()")
    assert page.locator(".person26").count() == 1
    assert page.locator(".sky26 footer button").count() == 8
    click(page, "c26_page_1")
    assert page.locator(".lotus26 .cons4").count() == 1
    click(page, "c26_page_2")
    assert page.locator(".kit26 button").count() == 6
    click(page, "c26_page_3")
    click(page, "c26_cat_2")
    assert page.locator(".rows26 button").count() == 4
    click(page, "c26_page_4")
    assert not page.locator('[data-do="c26_cult"]').count()
    click(page, "c26_page_5")
    click(page, "c26_page_6")
    click(page, "c26_write_1")
    click(page, "store7_1")
    assert page.locator(".snap26").count() == 1
    click(page, "c26_read_1")
    click(page, "load7_1")
    page.keyboard.press("Escape")
    assert page.evaluate("mode === 'sysMenu' && book26.page === 0")
    page.keyboard.press("Escape")
    page.evaluate("bag(0)")
    assert page.locator("#worn4 .socket").count() == 6
    assert page.locator("#figure").count() == 0
    page.locator(".socket.pos3").click()
    assert page.evaluate("tab === 3 && selected === state.wear[3]")
    click(page, "filter")
    page.locator("#catalog button[aria-pressed=false]").first.click()
    assert page.evaluate("selected !== state.wear[3] && $('jadeStats').textContent.length > 0")
    page.locator("#relicView button").first.click()
    assert page.locator("#pieceDetails").is_visible()
    page.evaluate("closePanel()")
    # 新档进度门：主线未推进时各系统未开启。
    assert page.evaluate("!gateOpen('team') && !gateOpen('sail') && !gateOpen('theatre')")
    page.keyboard.press("F2")
    normal_save = json.loads(page.evaluate("localStorage.getItem(saveKey)"))
    page.locator("#wlv").fill("18")
    page.locator("#wxp").fill("9999")
    page.locator('#form75 button[type="submit"]').click()
    assert page.evaluate("state.lv === 18 && state.xp === need()-1 && state.hp === hpMax()")

    click(page, "tool5")
    item = page.evaluate("gear.findIndex((_, i) => !state.owned.includes(i))")
    original_name = page.evaluate("(i) => gear[i][0]", item)
    click(page, f"add{item}")
    assert page.evaluate("(i) => state.owned.includes(i)", item)
    click(page, "tool1")
    page.locator("#wgear").select_option(str(item))
    page.locator("#wname").fill("试验星剑")
    page.locator("#wvalue").fill("99")
    page.locator("#wup").fill("12")
    page.locator('#form75 button[type="submit"]').first.click()
    assert page.evaluate("(i) => gear[i][0] === '试验星剑' && !state.wear.includes(i)", item)
    page.locator("#wrecipient").select_option("1")
    page.locator('button[value="equip"]').click()
    assert page.evaluate("(i) => state.builds[1][gear[i][1]] === i && up(i) === 12", item)

    click(page, "tool2")
    click(page, "foeRemove1")
    click(page, "foeAdd")
    page.locator("#wtype0").select_option("0")
    page.locator("#wlevel0").fill("4")
    page.locator("#wtype1").select_option("2")
    page.locator("#wlevel1").fill("11")
    page.locator("#wel1").select_option("5")
    page.locator(".labFoe").nth(1).locator("summary").click()
    page.locator("#wfoe1_0").fill("432")
    page.locator("#wfoe1_3").fill("350")
    page.locator("#wplaceType").select_option("1")
    page.locator("#wplaceLevel").fill("8")
    click(page, "placeFoe")
    assert page.evaluate("labMapObjects().length === 1 && labMapObjects()[0].n === 8")
    page.locator('#form75 button[type="submit"]').click()
    assert page.evaluate(
        "battle.foes.map(u => [u.type, u.n]).join('|') === '4,4|6,11' &&"
        " battle.foes[1].max === 432 && battle.foes[1].spd === 350 && battle.foes[1].el === 4"
    )
    page.locator('[data-ui="retreat"]').click()
    assert page.evaluate("mode === 'lab' && state.lv === 18 && state.herb === 3")
    page.get_by_role("button", name="继续测试").click()
    x, y = page.evaluate("(() => { const mob=labMapObjects()[0]; return [(mob.x-cam.x)*zoom,(mob.y-cam.y-15)*zoom] })()")
    page.locator("#field").click(position={"x": x, "y": y})
    page.wait_for_function("battle?.o.trial")
    assert page.evaluate("battle.o.trial && battle.foes.length === 1 && battle.foes[0].type === 5")
    page.locator('[data-ui="retreat"]').click()
    click(page, "slots")
    with page.expect_download() as download:
        click(page, "export7")
    test_save = downloads / "test-save.json"
    download.value.save_as(test_save)
    page.keyboard.press("Escape")
    page.reload(wait_until="domcontentloaded")
    page.wait_for_function("gameReady", timeout=25000)
    assert page.evaluate("inLab && state.lv === 18 && workshop().lineup.length === 2 && labMapObjects().length === 1")
    page.keyboard.press("F2")
    click(page, "tool2")
    click(page, "clearPlaced")
    assert page.evaluate("labMapObjects().length === 0")
    click(page, "leaveLab")
    assert page.evaluate("!inLab && state.lv === 1 && labMapObjects().length === 0")
    assert page.evaluate("(i) => gear[i][0]", item) == original_name
    restored = json.loads(page.evaluate("localStorage.getItem(saveKey)"))
    changed = [key for key in normal_save if normal_save[key] != restored.get(key)]
    assert not changed, changed
    page.keyboard.press("F2")
    click(page, "slots")
    with page.expect_file_chooser() as chooser:
        click(page, "import7")
    chooser.value.set_files(test_save)
    click(page, "applySave")
    assert page.evaluate("inLab && labMapObjects().length === 1")
    page.keyboard.press("F2")
    click(page, "leaveLab")

    page.keyboard.press("i")
    click(page, "theme12_10")
    try:
        page.wait_for_function("audio12?.current?.id === 10", timeout=12000)
    except PlaywrightTimeout as error:
        audio = page.evaluate(
            "({mode,preview12,current:audio12?.current?.id,loading:audio12?.loading,"
            "scene:sceneMusic12(),state:ac?.state,scoreError12,url:scores12[10]})"
        )
        raise AssertionError((audio, errors)) from error
    page.keyboard.press("Escape")
    # 纸影戏对新档有进度门，开发者模式不拦，在测试档中检查。
    page.keyboard.press("F2")
    page.keyboard.press("Escape")
    page.keyboard.press("5")
    click(page, "play25_0")
    assert page.evaluate("mode === 'show25' && drama25 === 0")
    page.keyboard.press("Escape")
    page.keyboard.press("Escape")
    page.keyboard.press("F2")
    click(page, "leaveLab")
    page.keyboard.press("p")
    with page.expect_file_chooser() as chooser:
        click(page, "c26_import")
    chooser.value.set_files(ROOT / "examples" / "灯影拾年-散场后.json")
    click(page, "applySave")
    assert page.evaluate("!inLab && state.lv === 22")
    # 示例存档是进度门上线前的老档，导入后全部开启、不回退。
    assert page.evaluate("state.progress.legacy && gateOpen('sail') && gateOpen('theatre')")
    page.evaluate("systemMenu()")
    assert page.locator(".person26").count() == 4
    click(page, "c26_kit_1")
    assert page.evaluate("book26.h===1 && book26.page===2")
    page.keyboard.press("Escape")
    click(page, "c26_page_6")
    click(page, "c26_settings")
    page.keyboard.press("Escape")
    assert page.evaluate("mode==='sysMenu' && book26.page===6")
    assert not errors, errors
    assert not bad_responses, bad_responses


def check_mobile(page, url):
    page.goto(url, wait_until="domcontentloaded")
    page.wait_for_function("gameReady", timeout=25000)
    click(page, "continue15")
    page.keyboard.press("F2")
    click(page, "tool2")
    assert page.locator(".labFoe").count() == 2
    assert page.evaluate("document.documentElement.scrollWidth === innerWidth")
    panel = page.locator("#panel")
    dimensions = panel.evaluate("element => [element.scrollWidth, element.clientWidth]")
    assert dimensions[0] <= dimensions[1] + 1, dimensions


def check_folk(page, url):
    """Independent save for gathering, crafting, heirlooms and trial consumption."""
    page.goto(url)
    page.wait_for_function("gameReady", timeout=25000)
    click(page, "continue15")
    assert page.evaluate("""() => {
        state.items = Array.from({length:12}, (_,i)=>i);
        stock().cash = 500;
        shop(4);
        return ensureItems4().length === 36 && itemCount4(11) === 11 && !itemCount4(12);
    }""")
    click(page, "buyItem4_12")
    page.evaluate("itemBag('herb')")
    click(page, "folkUse_12")
    assert page.evaluate("!itemCount4(12) && itemCount4(16) === 1")
    page.evaluate("()=>{addItem4(15);itemBag('herb')}")
    click(page, "folkUse_15")
    click(page, "looseShelf")
    click(page, "folkGear_150")
    assert page.evaluate("owned(150) && !saleable(150) && !owned(151)")
    assert page.evaluate("""() => {
        for(let i=looseStart;i<looseStart+8;i++){gainGear(i);wear(i)}
        const node=resources().find(o=>o.type===19),id=herbAt(node),count=itemCount4(id);
        gather(node);
        addItem4(25);itemBag('odd');
        return counts(state.wear).every(v=>!v) && itemCount4(id)===count+2;
    }""")
    click(page, "folkUse_25")
    assert page.evaluate("resources().filter(o=>o.type===19).length===2")
    assert page.evaluate("""() => {
        closePanel();state.mp=1;addItem4(27);
        beginFight({type:4,n:1,size:1,trial:true});
        const u=battle.actor=battle.allies[0];
        if(!u.shield||u.mp<13||u.next>=period(u))return false;
        for(const id of [16,27]){
            u.status.poison=3;battle.fx=null;
            cast(battleItems4()[id],u);impact(battle.fx);
            if(u.status.poison||itemCount4(id))return false;
        }
        endBattle();
        return itemCount4(16)===1 && itemCount4(27)===1;
    }""")


def main():
    command = ["node", str(ROOT / "start.cjs"), "--port=0", "--no-open"]
    with Popen(command, cwd=ROOT, stdout=PIPE, text=True, encoding="utf-8") as server:
        try:
            url = server.stdout.readline().strip()
            assert url.startswith("http://127.0.0.1:"), url
            check_http(url)
            with TemporaryDirectory() as temporary, sync_playwright() as pw:
                browser = pw.chromium.launch(channel="chrome", headless=True)
                try:
                    check_game(browser.new_page(), url, Path(temporary))
                    check_folk(browser.new_page(), url)
                    check_mobile(browser.new_page(viewport={"width":390,"height":844},
                                                  is_mobile=True, has_touch=True), url)
                finally:
                    browser.close()
        finally:
            server.terminate()
    print("PASS: cloud menus and manual save roundtrip, folk inventory and gear, split assets, developer tools, isolated saves, audio, 25.0 scene and mobile layout")


if __name__ == "__main__":
    main()
