"""Extract static data from the frozen local 28.0 build in an empty browser profile."""
from pathlib import Path
import os
import json
from playwright.sync_api import sync_playwright
with sync_playwright() as pw:
    browser=pw.chromium.launch(channel='chrome')
    page=browser.new_page()
    page.goto(os.getenv("YUNXIU_HTML", "http://127.0.0.1:25325/"))
    page.wait_for_function('gameReady')
    assert '28.0' in page.title()
    page.click('[data-do="continue15"]')
    result=page.evaluate("""()=>JSON.parse(JSON.stringify({
      gear,relic,suits,looseGear,gifts28,itemStory,slots,marks,baseWear,people,roles,books,artsList4,artsCost4,artsLv4,
      bagItems,battleItems:battleItems4(),recipes28,disciplines,affinity,swift,beats,boxes,titles,
      titles12,commissions:commissions(),names,scenes,aims8,scenes9,realms75,channels9,scrolls9,heart22,starting:state.builds,
      maps:levels.map(l=>({start:l.start,end:l.end,things:l.things,lines:l.lines,samples:l.samples,secret:l.secret,door:l.door}))
    },(k,v)=>k==="edges"?undefined:v))""")
    print(result['starting'],result['names'],list(result['maps'][0]['lines'][0]),result['gear'][0],result['bagItems'][0])
    print({k:len(v) for k,v in result.items()})
    assert len(result['gear'])==160 and len(result['bagItems'])==36
    Path('data/catalog.json').write_text(json.dumps(result,ensure_ascii=False,indent=1),encoding='utf8')
    browser.close()
