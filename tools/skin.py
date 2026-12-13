"""Compile the frozen 28.0 desktop CSS ornaments into transparent native UI skins.
Only the art and non-changing chrome are baked. No web runtime ships with the game.
"""
from pathlib import Path
import os
import json
import base64
from playwright.sync_api import sync_playwright

out = Path("assets/skins")
out.mkdir(exist_ok=True)
layout = {}
css = """
html,body,#veil,#panel.sysMenu{background:transparent!important;backdrop-filter:none!important}
body>*:not(#veil):not(#panel){visibility:hidden!important}
#panel.sysMenu,#panel.sysMenu *{visibility:visible;animation:none!important;transition:none!important}
#panel .sky26 :is(.body26,.body26 *,.title26,.cash26 b,.cash26,.cash26 time){
 -webkit-text-fill-color:transparent!important;text-shadow:none!important}
#panel .sky26 .cash26 :is(button,small){-webkit-text-fill-color:#113b51!important}
#panel .sky26 :is(.mist26,.title26,.cash26 b,.art26,.art26 *,.paint26 em,.vital26 i b,.tools26 button,.tools26 button *,.rail26 button,.rail26 button *,.rows26 button,.rows26 button *,.lotus26 div,.lotus26 div *,.kit26 button,.kit26 button *,.circle26 span,.circle26 span *,.folio27 section,.folio27 section *,.folio27 aside button,.save26 img,.save26 button,.save26 .blank27,.solo27 *, .demo27,.practice27 progress){visibility:hidden!important}
#panel .sky26 .vital26 .bar4 i>*{visibility:hidden!important}
#panel .sky26 .body26>.circle26>.jadeIcon{visibility:hidden!important}
#panel .sky26 .body26>.circle26 .center26{visibility:hidden!important}
#panel .sky26 .prose26 :is(progress,i,em){visibility:hidden!important}
#panel .sky26 h3 button{visibility:hidden!important}
#panel .sky26 .cash26 b{min-width:6em}
#panel .sky26 .rows26{scrollbar-width:none}
"""
measure = """()=>{let boxes={};for(const key of ['.cash26','.cash26 b','.cash26 small','.cash26 time','footer button','.title26','.body26','.person26','.person26 h3','.paint26','.paint26 .art26','.vital26','.bar4 i','.bar4','.circle26','.center26','.person26 .tools26','.solo27','.read26 h3','.read26 .glass26','.rows26','.rows26 button','.rail26 button','.rail26 i','.lotus26>div','.lotus26>div>*','.base26','.kit26 button','.bust27','.bust27 .art26','.feature26 .art26','.folio27','.save26','.scroll26 h3','.scroll26 .tools26']) {
let a=Array.from(document.querySelectorAll('.sky26 '+key)).map(o=>{let b=o.getBoundingClientRect();return [b.x,b.y,b.width,b.height].map(n=>Math.round(n*10)/10)});if(a.length)boxes[key]=a}
return boxes}"""
def capture(page, key):
    png=page.screenshot(omit_background=True, animations="disabled")
    # Use the browser's native WebP encoder to store each compiled texture.
    value=page.evaluate("""async src=>{const img=new Image();img.src=src;await img.decode();
      const cv=document.createElement('canvas');cv.width=img.width;cv.height=img.height;
      cv.getContext('2d').drawImage(img,0,0);
      return cv.toDataURL('image/webp',.965).split(',')[1]}""","data:image/png;base64,"+base64.b64encode(png).decode())
    (out/(key+".webp")).write_bytes(base64.b64decode(value))

with sync_playwright() as pw:
    browser=pw.chromium.launch(channel="chrome")
    page=browser.new_page(viewport={"width":1280,"height":720},device_scale_factor=1.5)
    page.goto(os.getenv("YUNXIU_HTML", "http://127.0.0.1:25325/"))
    page.wait_for_function("gameReady")
    assert "28.0" in page.title()
    page.click('[data-do="continue15"]')
    page.mouse.move(500,607)
    page.evaluate("()=>{state.hp-=20;state.story.phase=7;addItem4(1);addItem4(2)}")
    page.add_style_tag(content=css)
    for n in range(10):
        key=["solo","duo","trio","team","bag","gear","spell","grow","journal","save"][n]
        page.evaluate("""n=>{state.story.phase=n===0?0:n===1?5:7;
          state.chronicle.step=[0,0,15,20][n]??20;
          open26(Math.max(0,n-3));book26.cat=0;book26.h=0;book26.row=0;show26()}""",n)
        page.wait_for_timeout(90)
        layout[key]=page.evaluate(measure)
        capture(page,key)
    Path("data/layout.json").write_text(json.dumps(layout,ensure_ascii=False,indent=1),encoding="utf8")
    page.evaluate("""()=>{document.querySelector('.sky26').innerHTML=`<div class="tools26" style="position:absolute;display:flex;left:0;top:0;padding:0"><button id="jadeA" style="width:168px;height:56px"> </button><button id="jadeB" aria-pressed=true style="width:168px;height:56px"> </button></div>`}""")
    page.evaluate("""()=>{document.querySelectorAll('button[id]').forEach(b=>b.style.setProperty('visibility','visible','important'))}""")
    for key in ("jadeA","jadeB"):
        b=page.locator("#"+key)
        page.screenshot(path=out/(key+".png"),clip=b.bounding_box(),omit_background=True)
    for i,url in enumerate(page.evaluate("faces.slice(1)")):
        (out/("face%d.png"%(i+1))).write_bytes(base64.b64decode(url.split(",")[1]))
    browser.close()
