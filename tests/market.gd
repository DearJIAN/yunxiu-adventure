extends "res://tests/suite.gd"
func run():
 var shop=g.modules.shop
 s.flags.intro=true
 g.start_trip()
 await RenderingServer.frame_post_draw
 g.open_mode("shop")
 await shot("townmenu")
 shop.greet(0)
 await shot("keeper")
 shop.enter(5)
 await shot("shop")
 var cash=s.cash
 shop.folk(154)
 check(154 not in s.owned and s.cash==cash,"gift condition")
 shop.folk(152)
 check(152 in s.owned and s.cash==cash-38,"bamboo sword")
 s.cash=5000
 s.ore=40
 s.leaf=40
 for id in [0,2,3,4]:
  shop.enter(id)
  await shot(["inn_shop","","blacksmith","market","apothecary"][id])
  for code in shop.inventory():
   var info=shop.describe(code)
   if code in range(36) and info[4]: info[3].call()
   check(info.size()==5 and info[3].is_valid(),"shop "+str(code))
 for j in range(6): shop.brew(j)
 for key in d.recipes28:
  var src=int(key)
  var dst=d.recipes28[key]
  var num=s.items[dst]
  g.consume(src)
  check(s.items[dst]==num+1,"recipe "+key)
 check(s.brew==12,"brewed")
 shop.folk(156)
 check(156 in s.owned,"drinking gift")
 shop.make(3)
 shop.make(4)
 shop.folk(151)
 check(s.made==2 and 151 in s.owned,"smith gift")
 for i in [3,4,152]:
  shop.sell(i)
  check(i in s.owned,"confirm sale")
  shop.sell_ok()
  check(i not in s.owned,"sold")
 for i in range(4):
  shop.enter(5)
  shop.start=i*4
  await process_frame
 g.resume_field()
 g.near=g.objects.filter(func(o):return o.type==8)[0]
 g.interact(true)
 await shot("loot")
 check(shop.index==6 and 3 in s.owned and 11 in s.owned,"chest and second item")
 shop.wear(3)
 check(s.wear[0][0]==3 and g.screen=="field","wear loot")
