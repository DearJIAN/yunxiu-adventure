"""Generate local-only visual baselines from a clean copy of the frozen game."""
import json
from pathlib import Path
from playwright.sync_api import sync_playwright
out=Path(".godot/ref")
out.mkdir(parents=True,exist_ok=True)
with sync_playwright() as pw:
    b=pw.chromium.launch(channel="chrome")
    p=b.new_page(viewport={"width":1280,"height":720})
    p.goto("http://127.0.0.1:25325/")
    p.wait_for_function("gameReady")
    assert "28.0" in p.title()
    ev=p.evaluate
    def shot(k,code="",delay=480):
        if code:
            try: ev("()=>{"+code+"}")
            except Exception as e: print(k,str(e)[:125]);return
        p.wait_for_timeout(delay)
        p.screenshot(path=out/(k+".jpg"),quality=93)
    shot("title")
    p.click('[data-do="continue15"]')
    shot("intro")
    shot("field","closePanel();snap();dirtyFrame=true")
    shot("solo","systemMenu()")
    shot("bag","state.hp-=30;addItem4(1);addItem4(12);open26(1);book26.row=1;show26()")
    shot("duo","state.story.phase=5;state.training[1].stage=4;open26()")
    shot("gear","gainGear(6);open26(2);book26.h=1;book26.row=1;show26()")
    shot("spell","open26(3);book26.h=1;book26.cat=4;show26()")
    ev("()=>{state.story.phase=7;state.chronicle.step=33;syncParty();restore();closePanel()}")
    for k,code in [
      ("party","open26()"),("grow","open26(4)"),("journal","open26(5);book26.cat=1;show26()"),("save","open26(6)"),
      ("atlas","world23()"),("hub","drawer15()"),("music","soundMenu12()"),("manual","manual()"),("forge","bag()"),
      ("shop","looseShelf()"),("practice","cultivation()"),("townmenu","town()"),("realm","realmMenu()"),("frost","frostHall10()"),
      ("house","cottage11()"),("tides","hall13()"),("seasons","pavilion14()"),("case","files18()"),("feast","home20()"),
      ("photo","album21()"),("theatre","foyer25()"),("paper","open25(0)"),("heart","study22()"),("spire","spireHome19()"),
      ("fish","fishStart17('field')"),("sea","sea16()"),("town","closePanel();enter8(0)"),("inn","enter8(1)"),
      ("fight","closePanel();travel(0);beginFight({type:5,n:2,size:4})")]:
        shot(k,code)
    b.close()
