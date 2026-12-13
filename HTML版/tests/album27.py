"""Desktop album regression. Pass a running game URL as argv[1]."""
import sys
from pathlib import Path
from playwright.sync_api import sync_playwright

out = Path(__file__).resolve().parents[1] / 'tests/.artifacts/album27'
out.mkdir(parents=True, exist_ok=True)
with sync_playwright() as pw:
    b = pw.chromium.launch(channel='chrome')
    p = b.new_page(viewport=dict(width=1440,height=900))
    errors = []
    p.on('pageerror', lambda e: errors.append(str(e)))
    p.on('response',lambda r: errors.append(r.url) if r.status>=400 else None)
    p.set_default_timeout(6000)
    p.goto(sys.argv[1])
    p.wait_for_function("gameReady",timeout=30000)
    ev = p.evaluate
    def click(k):
        p.locator('[data-do="'+k+'"]').first.click()
    def shot(k):
        p.wait_for_timeout(350)
        p.screenshot(path=out/(k+'.jpg'),quality=85)
    click('continue15')
    ev("systemMenu()")
    shot('solo')
    ev("()=>{state.hp-=30;addItem4(1);addItem4(12);open26(1)}")
    p.keyboard.press('ArrowDown')
    assert ev('book26.row===1')
    p.keyboard.press('ArrowRight')
    assert ev('book26.cat===1')
    click('c26_cat_4')
    click('c26_cat_0')
    assert ev('book26.row===1')
    shot('bag')
    click('c26_use_1')
    assert ev('state.hp===hpMax()')
    ev("()=>{state.story.phase=5;state.training[1].stage=4;open26()}")
    shot('duo')
    click('c26_kit_1')
    assert ev('state.hero===0 && book26.h===1 && document.querySelector(".base26").innerText.includes("属性无变化")')
    # Same two bonus rolls as the native cloud test and archived reference.
    ev("()=>{gainGear(6);piece11(6).roll=[[11,6],[2,10]];show26()}")
    click('c26_row_1')
    changes = p.locator('.base26 .plus26, .base26 .minus26').all_text_contents()
    assert changes == ['攻击 29→42', '精上限 156→166', '暴击 7→10%',
                       '闪避 3→2%', '风伤 5→0%', '火伤 0→8%'], changes
    shot('gear')
    assert ev('state.builds[1][0]!==choices26()[1]')
    click('c26_wear')
    assert ev('state.builds[1][0]===choices26()[book26.row]')
    click('c26_page_3')
    click('c26_cat_4')
    before=ev('[state.dust,state.mp]')
    click('c26_demo')
    assert ev('[state.dust,state.mp]')==before and p.locator('.demo27').count()
    shot('spell')
    click('c26_learn')
    assert ev('state.arts4.known[1].includes(12)')
    click('c26_page_1')
    click('c26_cat_5')
    assert not p.locator('.rows26 button').count()
    click('c26_cat_4')
    click('c26_use_12')
    assert ev('itemCount4(12)===0 && itemCount4(16)===1')
    ev('()=>{state.story.phase=7;state.chronicle.step=20;open26(4)}')
    shot('grow')
    click('c26_page_5')
    click('c26_cat_1')
    shot('journal')
    click('c26_cat_2')
    assert p.locator('.folio27 section').count()==27
    click('c26_page_6')
    click('c26_write_1')
    click('store7_1')
    shot('save')
    click('c26_write_1')
    assert '即将覆盖' in p.locator('#panel').inner_text()
    click('slots')
    ev("()=>{const a=readSlot(1);delete a.photo;localStorage.setItem(slotKey(1),JSON.stringify(a));show26()}")
    assert '旧档无留影' in p.locator('#panel').inner_text()
    click('c26_page_0')
    shot('party')
    for w,h in [(1280,720),(1920,1080),(1600,1200),(3840,1906)]:
        p.set_viewport_size(dict(width=w,height=h))
        for j in range(7):
            ev('open26('+str(j)+')')
            overflow=ev("""[...document.querySelectorAll('.glass26,.rows26')].filter(x=>x.scrollHeight>x.clientHeight+3||x.scrollWidth>x.clientWidth+3).map(x=>[x.className,x.scrollHeight-x.clientHeight,x.scrollWidth-x.clientWidth])""")
            assert not [x for x in overflow if x[0]!='rows26'], (w,j,overflow)
    assert not errors,errors
    b.close()
    print('PASS album27 (seven menus, four desktop sizes)')
