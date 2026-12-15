extends "res://systems/page.gd"
## 28.0 云海仙册. Static, transparent ornament layers use 1280 × 720 logical units.
## Labels, contents, hit regions, portrait clipping, active states and scrolling are live.
const RED=Color("874423")
const POS=Color("14633d")
const NEG=Color("9a332b")
const LABELS=["回复","辅助","投掷","吃食","药材","奇门","材料","新得"]
const CHAPTERS=["solo","duo","trio","team","bag","gear","spell","grow","journal","save"]
var geo={}
var skin=""
var map={}
var ramps={}
var scroll=0
var rows={}
var journal_index=0
var sub=0
var action_cursor=-1
var actions=[]
var snaps={}
var drag=-1
var captured=null
var captured_meta=""
var page_time=0.0

func _init(game):
 super(game)
 geo=g.read_data("res://data/layout.json")

func rect(selector,i=0):
 var v=map[selector][i]
 return Rect2(v[0],v[1],v[2],v[3])

func stamp(n):
 return "%02d:%02d:%02d"%[int(n/3600),int(n/60)%60,int(n)%60]

func progress(a):
 if a.phase<7: return "序章 · "+d.aims8[a.phase]
 if a.step>=35: return "正传终章"
 var q=d.scenes9[a.step]
 return "第%d章 · "%(q.chapter+1)+q.title

func location(a):
 var place=a.ext.get("travel",{}).get("place","")
 if place in g.modules.travel.NAMES: return g.modules.travel.NAMES[place]
 return d.places8[a.ext.story.room] if a.ext.story.room>=0 else d.names[a.area]

func gradient(name,dest,colors,direction=0,offsets=[]):
 if not ramps.has(name):
  var t=GradientTexture2D.new()
  t.gradient=Gradient.new()
  t.width=256
  t.height=256
  t.gradient.colors=PackedColorArray(colors)
  if offsets: t.gradient.offsets=PackedFloat32Array(offsets)
  if direction==2:
   t.fill=GradientTexture2D.FILL_RADIAL
   t.fill_from=Vector2(0.5,0.5)
   t.fill_to=Vector2(1,0.5)
  else: t.fill_to=Vector2.DOWN if direction else Vector2.RIGHT
  ramps[name]=t
 g.draw_texture_rect(ramps[name],dest,false)

func glow(p,r):
 gradient("lit",Rect2(p-r,2*r),[Color("fff88aed"),Color("ffb900c3"),Color("ffef5800")],2,[0,0.47,1])

func jade(t,left,y,w,fn,selected=false,h=30,size=15,enabled=true):
 var r=Rect2(left,y,w,h)
 var hot=r.has_point(mouse) and enabled
 var tint=Color(1.07,1.07,1.07) if hot else Color.WHITE
 if not enabled: tint.a=0.55
 var key="jadeB" if selected else "jadeA"
 if not g.textures.has(key): g.textures[key]=load("res://assets/skins/"+key+".png")
 g.draw_texture_rect(g.textures[key],r,false,tint)
 center(t,left,y+(h+size*0.66)/2,w,size,Color("627f85") if not enabled else (RED if hot or selected else INK))
 if not enabled: return
 g.hit(r,fn)
 if g.page in [1,2,3]:
  if actions.size()==action_cursor: g.draw_rect(r.grow(2),Color("b57324"),false,2)
  actions.append(fn)

func heading(t,r,size=20):
 center(t,r.position.x,r.get_center().y+size*0.36+1,r.size.x,size,Color("0e3644"))
 center(t,r.position.x,r.get_center().y+size*0.36,r.size.x,size,Color("fff3cd"))

func vertical(t,px,py,size,dy,c):
 for j in range(t.length()):
  center(t[j],px-24,py+dy*j+2,48,size,Color("18384988") if c==GOLD else Color("ffffffaa"))
  center(t[j],px-24,py+dy*j,48,size,c)

func face(h,r):
 var texture=g.picture("face")
 if h!=0:
  var id="face%d"%h
  if not g.textures.has(id): g.textures[id]=load("res://assets/skins/"+id+".png")
  texture=g.textures[id]
 if r.position.x<0: return
 cameo(texture,r)

func cameo(texture,r):
 var points=PackedVector2Array()
 var uv=PackedVector2Array()
 for i in range(48):
  var frac=Vector2.from_angle(i*TAU/48)*0.5+Vector2.ONE*0.5
  points.append(r.position+frac*r.size)
  uv.append(frac)
 g.draw_polygon(points,PackedColorArray([Color.WHITE]),uv,texture)
 points.append(points[0])
 g.draw_polyline(points,Color("d4bd7b"),1.4,true)

func remember():
 if g.page==1: rows[g.cat]=g.row

func recall():
 scroll=0
 action_cursor=-1
 g.row=rows.get(g.cat,0) if g.page==1 else 0
 if g.page==2: g.row=maxi(0,g.options().find(s.wear[g.hero][g.cat]))

func begin_page(keep_rows=false):
 page_time=elapsed
 sub=0
 action_cursor=-1
 if not keep_rows: rows.clear()
 journal_index=0
 scroll=0
 actions.clear()

func draw():
 var page=g.page
 skin=CHAPTERS[g.party_size()-1 if page==0 else page+3]
 map=geo[skin]
 actions=[]
 var bg=g.picture("sky26")
 var factor=maxf(1280.0/bg.get_width(),720.0/bg.get_height())
 var size=bg.get_size()*factor
 g.draw_texture_rect(bg,Rect2((Vector2(1280,720)-size)/2,size),false)
 var drift=0.0 if g.prefs[3] else 156.0*(1.0-cos(elapsed*PI/14))
 gradient("fog",Rect2(-215+drift,425,984,201),[Color("ffffff9a"),Color("ffffff00")],2)
 gradient("fog",Rect2(300+drift,508,1050,141),[Color("ffffff9a"),Color("ffffff00")],2)
 pic("skins/"+skin,0,0,1280,720)
 var title=["队列",LABELS[clampi(g.cat,0,7)],d.slots[clampi(g.cat,0,5)],"特技" if not g.cat else d.disciplines[clampi(g.cat-1,0,4)]+"系仙术","修行","行记","系统"][page]
 var height=83+39*title.length()
 gradient("ribbon",Rect2(14,94,44,height),[Color("12596200"),Color("125962ed"),Color("228585dd"),Color("22858500")],1,[0,0.15,0.72,1])
 for y in [94,94+height]: g.draw_line(Vector2(14,y),Vector2(58,y),Color("fff3bb9c"))
 vertical(title,36,145,28,39,GOLD)
 var style=StyleBoxFlat.new()
 style.bg_color=Color("143f55")
 style.set_corner_radius_all(14)
 var wide=max(79,47+str(s.cash).length()*8)
 g.draw_style_box(style,Rect2(1204-wide/2,44,wide,25))
 center("铜钱 "+str(s.cash),1136,61,135,14,GOLD)
 center(stamp(s.time),1136,101,135,14)
 center(stamp(elapsed),1136,142,135,14)
 g.hit(Rect2(1141,10,130,33),g.open_mode.bind("manual"))
 for i in range(8):
  var r=rect("footer button",i)
  g.hit(r,g.turn_page.bind(i) if i<7 else g.back_page)
  if r.has_point(mouse) and page!=i:
   part("jade26",i if i!=7 else 10,4,3,Rect2(r.get_center().x-31.5,629,63,63),Color(1.16,1.16,1.16,0.33))
 match page:
  0: team()
  1,2,3: browse()
  4,5: notes()
  6: archives()

func wear_name(i):
 var n=s.up.get(str(i),0)
 return d.gear[i][0]+(" +%d"%n if n else "")

func change_party(h):
 if h==s.lead: return
 if h in s.party:
  for candidate in range(g.party_size()):
   if candidate not in s.party:
    s.party[s.party.find(h)]=candidate
    break
 else: s.party[-1]=h
 save()

func team():
 var count=g.party_size()
 for h in range(count):
  var a=g.stats(h)
  var state="重伤待治" if s.hp[h]<a[2]*0.3 else ("负伤" if s.hp[h]<a[2] else ("神耗" if s.mp[h]<a[3] else "安好"))
  var r=rect(".person26 h3",h)
  var mid=r.get_center()
  center(d.people[h],mid.x-99,mid.y+8,97,22,Color("fff3cd"))
  center(d.roles[h]+" · "+state,mid.x-2,mid.y+6,108,14,Color("fff3cd"))
  var paint=rect(".paint26",h)
  var art=rect(".paint26 .art26",h)
  art.size.y=paint.size.y
  g.portrait(h,art)
  var at=Vector2(paint.end.x-28,paint.position.y+28)
  var seal=StyleBoxFlat.new()
  seal.bg_color=Color("942c23")
  seal.set_corner_radius_all(13)
  g.draw_style_box(seal,Rect2(at-Vector2(12,12),Vector2(24,51)))
  center(str(s.level),at.x-13,at.y+6,26,14,WHITE)
  center("级",at.x-13,at.y+27,26,14,WHITE)
  for j in range(3):
   var val=[s.hp[h],s.mp[h],s.xp][j]
   var limit=[a[2],a[3],45+25*(s.level-1)][j]
   var bar=rect(".bar4 i",3*h+j)
   var line=rect(".bar4",3*h+j)
   var y=line.get_center().y+5
   center(["精","神","经验"][j],line.position.x-1,y,34,13)
   meter(bar.position.x,bar.position.y,bar.size.x,bar.size.y,val,limit,[Color("de6953"),Color("219bce"),Color("d69436")][j])
   label("%d/%d"%[val,limit],bar.end.x+2,y,12,INK,line.end.x-bar.end.x,HORIZONTAL_ALIGNMENT_RIGHT)
  center("攻 %d　防 %d　身法 %d"%[a[0],a[1],speed(h)],r.position.x,rect(".vital26",h).end.y-17,r.size.x,15)
  ring(h,false)
  var b=rect(".person26 .tools26",h)
  var lead=h==s.lead
  var cnt=3 if lead else 4
  var gap=(b.size.x-cnt*46)/(cnt+1)
  var left=b.position.x+gap
  var y=b.get_center().y-13
  if lead: center("领队",left,y+18,46,14)
  else:
   jade("领队",left,y,46,g.change_lead.bind(h),false,27,13)
   left+=46+gap
   if count==4: jade("换下" if h in s.party else "出战",left,y,46,change_party.bind(h),false,27,13)
   else: center("出战",left,y+18,46,14)
  jade("装备",left+46+gap,y,46,g.person_page.bind(h,2),false,27,13)
  jade("仙术",left+92+gap*2,y,46,g.person_page.bind(h,3),false,27,13)
 if count==1:
  vertical("山色入衣袂",967,118,27,39,INK)
  vertical("云深闻泉声",907,118,27,39,INK)
  var r=rect(".solo27")
  label("沈听澜 · 风系",676,r.position.y+38,19,RED)
  label(progress(s),676,r.position.y+65,15)
  text("　".join(s.wear[0].map(wear_name)),676,r.position.y+91,393,14)
  label("行",1033,r.position.y+43,16,RED)

func speed(h):
 return d.swift[h]+g.stats(h)[4]-100+s.level+4*s.veins[h][4]

func element(h,e):
 g.person_page(h,3)
 g.choose_cat(e+1)

func ring(h,large):
 var r=rect(".circle26",0 if large else h)
 var p=r.get_center()
 var a=g.stats(h)
 if large:
  g.draw_set_transform(p,0 if g.prefs[3] else elapsed*TAU/64.0)
  g.tile("jade26",9,4,3,Vector2.ZERO,r.size.x)
  g.draw_set_transform(Vector2.ZERO)
  var core=rect(".center26")
  g.draw_circle(p,core.size.x*0.5+2,GOLD,true,-1,true)
  gradient("core",core,[Color("f4fffb"),Color("8cd4d3"),Color("49abae"),Color("49abae00")],2,[0,0.65,0.988,1])
  center("技" if g.cat==0 else d.disciplines[g.cat-1],p.x-62,p.y+20,124,62)
 else: center(d.disciplines[d.affinity[h]],p.x-24,p.y+7,48,21)
 for j in range(5):
  var el=[2,3,0,1,4][j]
  var pt=p+Vector2.UP.rotated(j*TAU/5)*r.size.x*0.43
  var icon_center=pt-Vector2(0,13 if large else 7)
  var active=large and g.cat==el+1
  var radius=36 if large else 16
  if active: glow(icon_center,Vector2.ONE*56)
  var br=Rect2(pt-Vector2.ONE*radius,Vector2.ONE*radius*2)
  var w=(64 if large else 28)*(1.13 if active else 1.0)
  g.tile("icons26",16+el,4,6,icon_center,w)
  var pos=Vector2(pt.x,pt.y+(33 if large else 13))
  var tag=StyleBoxFlat.new()
  tag.bg_color=Color("f2fff7dc")
  tag.set_corner_radius_all(12)
  g.draw_style_box(tag,Rect2(pos-Vector2(18,11 if large else 7),Vector2(36,23 if large else 15)))
  center(d.disciplines[el]+("" if large else " %d%%"%a[8+el]),pt.x-34,pos.y+(6 if large else 4),68,18 if large else 11,RED if active or br.has_point(mouse) else INK)
  g.hit(br.grow(5),g.choose_cat.bind(el+1) if large else element.bind(h,el))


func selected_row(r):
 gradient("row",r,[Color("efc16d77"),Color("fffbca"),Color("fffcdf"),Color("efc16d77")],0,[0,0.35,0.64,1])
 g.draw_rect(Rect2(r.position,Vector2(3,r.size.y)),Color("c5812b"))
 g.draw_line(r.end-Vector2(r.size.x,0),r.end,Color("c88632"),1)

func change(delta):
 g.select_person(posmod(g.hero+delta,g.party_size()))

func character_header():
 var r=rect(".read26 h3")
 heading(d.people[g.hero],r,21)
 for i in [-1,1]:
  var b=Rect2(r.get_center()+Vector2(85*i-24,-20),Vector2(48,40))
  center("‹" if i<0 else "›",b.position.x,b.position.y+29,48,30,GOLD)
  g.hit(b,change.bind(i))

func glyph(skill,at,w):
 var i=skill.get("icon",0)
 if skill.has("art4"): g.tile("artsIcons",skill.art4%4*5+skill.el,5,4,at,w)
 elif skill.has("art22"): g.tile("arts22",skill.art22,4,3,at,w)
 else: g.tile("tactics",i%24,6,4,at,w)

func browse():
 var page=g.page
 var names=[[],LABELS,d.slots,["特技"]+d.disciplines.map(func(e):return e+"系")][page]
 var base=[0,0,8,15][page]
 for i in range(names.size()):
  var r=rect(".rail26 button",i)
  var active=i==g.cat
  var hover=r.grow(5).has_point(mouse)
  var mid=r.get_center()
  var icon=Vector2(mid.x-16,mid.y-3 if active else mid.y)
  if active: glow(icon,Vector2(43,39))
  g.tile("icons26",base+i,4,6,icon,44 if active else 39)
  label(names[i],mid.x+6,mid.y+5,15,RED if active or hover else INK)
  g.hit(r.grow(5),g.choose_cat.bind(i))
 var ids=g.options()
 g.row=clampi(g.row,0,max(0,ids.size()-1))
 var heading_rect=rect(".read26 h3")
 if page==1:
  heading(names[g.cat]+"　·　数量",heading_rect)
 else: character_header()
 var first=rect(".rows26 button")
 var height=first.size.y
 var n=max(1,int((rect(".read26 .glass26").end.y-first.position.y)/height))
 scroll=clampi(scroll,max(0,g.row-n+1),min(g.row,max(0,ids.size()-n)))
 for i in range(scroll,min(ids.size(),scroll+n)):
  var id=ids[i]
  var r=Rect2(first.position+Vector2(0,height*(i-scroll)),first.size)
  var c=INK
  if i==g.row:
   selected_row(r)
   c=Color("6e350b")
  else:
   g.draw_line(r.end-Vector2(r.size.x,0),r.end,Color("6baec677"))
   if r.has_point(mouse): c=RED
  var name_text=""
  var val=""
  var start=r.position.x+20
  match page:
   1:
    if id<d.bagItems.size():
     name_text=d.bagItems[id].name
     val=str(s.items[id])
    elif id>=d.bagItems.size()+3:
     name_text=g.modules.river.keepsakes()[id-d.bagItems.size()-3][0]
     val="随身信物"
    else:
     name_text=["月露草","青晶矿","星砂"][id-d.bagItems.size()]
     val=str([s.leaf,s.ore,s.dust][id-d.bagItems.size()])
   2:
    name_text=wear_name(id)
    val="已装备" if s.wear[g.hero][g.cat]==id else (str(g.gear_value(id)) if id in s.owned else ("寻访" if id>=144 else "打造"))
   3:
    var skill=g.spell_at(id)
    name_text=skill.name
    glyph(skill,Vector2(start+15,r.get_center().y),31)
    start+=42
    val="已习得" if not g.cat or id in s.known[g.hero] else "%d 星砂"%d.artsCost4[id%4]
  label(name_text,start,r.get_center().y+6,17,c)
  label(val,r.end.x-207,r.get_center().y+6,16,c,186,HORIZONTAL_ALIGNMENT_RIGHT)
  g.hit(r,g.pick.bind(i))
 if ids.size()>n:
  var h=n*height
  var y=first.position.y+scroll*h/ids.size()
  g.draw_rect(Rect2(first.end.x-5,y,4,h*n/ids.size()),JADE)
  g.hit(Rect2(first.end.x-14,first.position.y,14,h/2),g.shift.bind(-n))
  g.hit(Rect2(first.end.x-14,first.position.y+h/2,14,h/2),g.shift.bind(n))
 if not ids:
  label("此类尚未收集",616,105,17)
  text("新购、采得与制成的物品会记在这里。" if g.cat==7 else "可在云桥镇补给，或在野外采集。",608,427,482,17)
  jade("散件与信物",780,545,147,g.smith)
  return
 var i=ids[g.row]
 if page==3:
  spells(i)
 else:
  var art=rect(".lotus26>div>*")
  var at=art.get_center()
  if not g.prefs[3]: at.y-=5+5*sin(elapsed*0.92)
  if page==1: items(i,at,art.size.x)
  else: gear(i,at,art.size.x)

func keepsake(i):
 if i<d.bagItems.size()+3: return false
 var item=g.modules.river.keepsakes()[i-d.bagItems.size()-3]
 g.modules.river.seek(item[4])
 return true

func items(i,at,w):
 if i>=d.bagItems.size()+3:
  var mark=g.modules.river.keepsakes()[i-d.bagItems.size()-3]
  g.modules.street_art.prop(mark[3],at,w)
  text(mark[1],607,420,487,17)
  text(mark[2],607,505,488,17)
  jade("寻访",686,561,103,keepsake.bind(i),false,36,16)
  jade("散件与信物",874,561,138,g.smith,false,36,16)
  return
 var story=""
 var desc=""
 var recipe=d.recipes28.get(str(i))
 var info=null
 if i<d.bagItems.size():
  g.thing_icon(i,at,w)
  var item=d.bagItems[i]
  desc=item.desc
  story=item.get("story",d.tales26[i] if i<28 else item.name)
  info=d.battleItems[i]
 else:
  g.tile("icons26",[4,6,7][i-d.bagItems.size()],4,6,at,w*0.75)
  story=["月露草","青晶矿","星砂"][i-d.bagItems.size()]
  desc=["炼药用的山野灵草","锻造与炼制材料","打造、强化、领悟仙术"][i-d.bagItems.size()]
 text(story,607,420,487,17)
 text(desc,607,505,488,17)
 var usable=recipe!=null or i in [24,25,26,34]
 if recipe!=null:
  label("配制后可得 "+d.bagItems[recipe].name+" × 1",607,532,16,POS)
 elif info and (info.has("healAmt") or info.has("manaAmt")):
  var lines=[]
  for h in range(g.party_size()):
   if i!=3 and s.lead!=h: continue
   var a=g.stats(h)
   var line=d.people[h]
   for j in range(2):
    var inc=info.get(["healAmt","manaAmt"][j],0)
    if inc<=0: continue
    var now=[s.hp[h],s.mp[h]][j]
    var next=min(a[2+j],now+inc)
    if next>now: usable=true
    line+="　%s%d → %d"%[["精","神"][j],now,next]
   lines.append(line)
  for j in range(lines.size()): label(lines[j],607+j%2*245,532+int(j/2)*18,14,POS)
 if i<d.bagItems.size() and (i<4 or i in [24,25,26,34] or d.bagItems[i].cat in ["herb","food","heal"]):
  var block=g.item_block(i)
  var action="制"+d.bagItems[recipe].name if recipe!=null else "使用"
  var caption=block if block else action
  var width=82 if caption.length()<=3 else 128
  jade(caption,743-width/2,561,width,g.consume.bind(i),false,36,16,usable and block.is_empty())
 else: label("战斗中使用" if i<d.bagItems.size() else "随行材料",692,583,16)
 jade("散件与信物",874,561,138,g.smith,false,36,16)

func stat(j,num):
 return d.marks[j]+(" +" if num>=0 else " ")+str(num)+("%" if j>=4 else "")

# Keep each attribute and its unit together when a build changes several bonuses.
func gear_preview(before,after):
 var entries=[]
 for j in range(before.size()):
  if before[j]==after[j]: continue
  var value="%s %d→%d%s"%[d.marks[j],before[j],after[j],"%" if j>=4 else ""]
  entries.append({"value":value,"color":POS if after[j]>before[j] else NEG})
 if not entries: entries.append({"value":"属性无变化","color":INK})
 for size in range(15,10,-1):
  var left=0
  var line=0
  for entry in entries:
   var width=ceili(g.font.get_string_size(entry.value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)
   if left and left+width>344:
    left=0
    line+=1
   entry.left=left
   entry.line=line
   left+=width+size
  if line<=4 or size==11:
   return {"entries":entries,"size":size,"lines":line+1}

func gear(i,at,w):
 var h=g.hero
 var slot=g.cat
 var prev=s.wear[h][slot]
 var on=prev==i
 var held=i in s.owned
 g.gear_icon(i,at,w)
 var info=g.modules.craft.lore(i)
 label(wear_name(prev)+(" · 穿戴中" if on else " → "+wear_name(i)),606,300,16)
 text(info,606,322,496,14)
 var fx=[stat(1 if slot==5 else slot,g.gear_value(i))]
 for f in d.relic[i].fx+g.modules.craft.bonuses(i): fx.append(stat(f[0],f[1]))
 var cost="打造 · %d 星砂"%g.price(i)
 if i>=144:
  var loose=d.looseGear[i-144]
  if loose.size()>10: fx.append(loose[10])
  cost="寻访"
  if not held:
   var key="brew" if loose[7]=="brewed" else loose[7]
   var source="%d 铜钱"%loose[6] if loose[6] else "%s %d/%d"%[loose[9],s[key],loose[8]]
   label("散件与信物 · "+source,606,372,14,JADE)
 text("　".join(fx),606,352,498,13)
 jade("只看持有" if g.browse else "全部图谱",627,390,112,g.toggle_catalog)
 jade("详情与强化",758,390,124,details.bind(i))
 jade("已装备" if on else ("装备" if held else cost),901,390,177,g.select_equipment.bind(i),false,30,14,not on)
 var r=rect(".bust27")
 g.portrait(h,r)
 var a=g.stats(h)
 var proposed=s.wear[h].duplicate()
 proposed[slot]=i
 var b=g.stats(h,proposed)
 var delta=gear_preview(a,b)
 var step=mini(21,88/maxi(1,delta.lines-1))
 var y=roundi(rect(".base26").get_center().y+6-(46+(delta.lines-1)*step)*0.5)
 label(d.people[h]+"　%d 级"%s.level,229,y,17)
 label("攻 %d　防 %d　身法 %d"%[a[0],a[1],speed(h)],229,y+24,15)
 for entry in delta.entries:
  label(entry.value,229+entry.left,y+46+entry.line*step,delta.size,entry.color)
 for j in range(6):
  var box=rect(".kit26 button",j)
  var id=s.wear[h][j]
  if slot==j: selected_row(box)
  g.gear_icon(id,Vector2(box.position.x+22,box.get_center().y),39)
  label(d.slots[j],box.position.x+48,box.get_center().y+5,13)
  label(wear_name(id),box.position.x+85,box.get_center().y+5,15,RED if box.has_point(mouse) or slot==j else INK)
  g.hit(box,g.choose_cat.bind(j))

func details(i):
 if g.hero!=s.lead: return say("请先在队列中将这位同伴设为领队")
 open("forge",i)

func spells(i):
 var skill=g.spell_at(i)
 ring(g.hero,true)
 var target_name={"foe":"敌方单体","all":"敌方全体","team":"我方全体","other":"另一名队友","self":"自身","dead":"倒下的队友","revive":"我方全体","friend":"友方单体"}.get(skill.target,"")
 label(skill.name,608,438,18,JADE)
 label(target_name,751,438,17)
 text(skill.desc,608,471,488,16)
 label("耗神 %d　·　%s系　　星砂 %d"%[skill.cost,d.disciplines[skill.el] if skill.el>=0 else "无",s.dust],608,532,17)
 jade("观招",697,554,92,g.cast_preview,false,37,16)
 var req="已习得"
 if g.cat and not i in s.known[g.hero]:
  var tier=i%4
  if tier>0 and not i-1 in s.known[g.hero]: req="先悟上一阶"
  elif s.level<d.artsLv4[tier]: req="%d 级解锁"%d.artsLv4[tier]
  elif not g.laboratory and s.dust<d.artsCost4[tier]: req="尚缺 %d 星砂"%(d.artsCost4[tier]-s.dust)
  else: req=""
 if req: center(req,861,579,174,16)
 else: jade("领悟 · %d 星砂"%d.artsCost4[i%4],861,554,174,g.learn.bind(i),false,37,16)
 if g.preview>0:
  var p=rect(".circle26").get_center()
  gradient("demo",Rect2(p-Vector2.ONE*217,Vector2.ONE*434),[Color("08283cf5"),Color("0c3548d9"),Color("0a273300")],2,[0,0.52,1])
  var t=1.5-g.preview
  var source=p-Vector2(79,0)
  var target=p+Vector2(72,0)
  var beat=t*(1.3+(skill.hits-1)*0.16)/1.5-0.63
  g.modules.action.actor(g.hero,skill,beat,source+Vector2(0,62),122,1.0)
  g.modules.action.effect(skill,source,target,beat)
  center(skill.name,p.x-110,p.y+134,220,21,WHITE)

func notes():
 if g.page==4: training()
 else: journal()

func training():
 var h=g.hero
 character_header()
 g.portrait(h,rect(".feature26 .art26"))
 var n=s.rank[h]
 var title=d.realms75[int(n/3)]+" · "+["初境","中境","圆满"][n%3]
 var total=0
 for point in s.veins[h]: total+=point
 var lines=[
  ["内修",title+"　·　修为 "+str(s.cult[h]),g.open_mode.bind("practice",0),"grow"],
  ["经脉","已投入 %d 点"%total,g.open_mode.bind("practice",1),"grow"],
  ["流派","已学 %d 式"%s.schools[h].size(),g.open_mode.bind("practice",2),"grow"],
  ["制药","行囊药材　·　已制 %d 次"%s.brew,g.person_page.bind(h,1),""],
  ["锻造","前往装备图谱",catalogue,""],
  ["洞府","栖云小筑",g.open_mode.bind("house"),"house"]]
 lines[3][2]=herbs
 lines_view(lines)
 if not g.gate("grow"):
  label("随旅途推进，方可踏入修行之门。",579,503,18)
  return
 if n>=29:
  label(title+"　已臻圆满",579,503)
  return
 var next=d.realms75[int((n+1)/3)]+" · "+["初境","中境","圆满"][(n+1)%3]
 label(title+"  →  "+next,577,487,17)
 var b=rect(".bar4 i")
 g.draw_rect(b,Color("c7dfd8"))
 meter(b.position.x,b.position.y,b.size.x,b.size.y,s.cult[h],30+n*8)
 label("修为",570,514,13)
 label("%d／%d"%[s.cult[h],30+n*8],925,514,14)
 var cost=g.modules.practice.threshold(h)
 label("月露草 %d/%d　青晶矿 %d/%d"%[s.leaf,cost[1],s.ore,cost[2]],577,542,16)
 label("攻 +2　防 +1　精 +9　神 +2",577,568,16)

func catalogue():
 g.open_page(2)
 g.toggle_catalog()

func herbs():
 g.open_page(1)
 g.choose_cat(4)

func lines_view(lines):
 var i=0
 var base=rect(".rows26 button")
 for line in lines:
  if line.size()>3 and not g.gate(line[3]): continue
  var r=Rect2(base.position+Vector2(0,i*base.size.y),base.size)
  var col=RED if r.has_point(mouse) else INK
  label(line[0],r.position.x+19,r.get_center().y+6,18,col)
  label(line[1],r.position.x+130,r.get_center().y+6,16,col,r.size.x-150,HORIZONTAL_ALIGNMENT_RIGHT)
  g.draw_line(r.end-Vector2(r.size.x,0),r.end,Color("6baec677"))
  g.hit(r,line[2])
  i+=1

func journal_page(j):
 journal_index=0
 g.choose_cat(j)

func journal():
 var tab=clampi(g.cat,0,2)
 var percent=g.exploration(s.area)
 heading("行旅见闻",rect(".read26 h3"))
 lines_view([
  ["主线",g.objective(),g.open_mode.bind("chapters")],
  ["山河",d.names[s.area]+"　探索 %d%%"%percent,g.open_page.bind(8)],
  ["委托","已交付 %d / 7"%s.quests.count(2),g.open_quests],
  ["万物志","装备收集 %d / 160"%s.collection.size(),g.open_mode.bind("journal")],
  ["云桥镇","长街与东埠 · 候时、采买、访友",g.open_page.bind(7)],
  ["百事一览","旅途见闻与活动",g.open_mode.bind("hub")]])
 label("野外采集 %d 次　·　胜战 %d 场"%[s.picked,s.fights],578,501,17)
 center(["此行所向","同行之人","旧事回望"][tab],114,96,397,25,Color("54361f"))
 var lines=[]
 if tab==0:
  lines=[[progress(s),location(s)+" · 探索 %d%%"%percent]]
  for row in g.modules.river.logs(): lines.append([row[0],row[1]])
  if s.quay.taste: lines.append(["云桥食记","、".join(s.quay.taste.map(func(i):return g.modules.river.FOOD[i][0]))])
 elif tab==1:
  for h in range(g.party_size()):
   lines.append([d.people[h],d.roles[h]+" · "+d.disciplines[d.affinity[h]]+"系　"+("领队" if s.lead==h else ("同行" if h in s.party else "候补"))+("　好感 %d"%x.affinity4[h] if h else "")])
 else:
  for j in range(s.phase): lines.append(["序章",d.aims8[j]])
  for j in range(s.step):
   var q=d.scenes9[j]
   var choice=s.choices.get(str(j),"")
   lines.append([q.name+" · "+q.title,q.lines[-1]+("　曾选「"+choice+"」" if choice else "")])
  for entry in x.story.history:
   if entry.begins_with("云桥 · "): lines.append(["云桥灯火",entry.trim_prefix("云桥 · ")])
  g.modules.echoes.journal(lines)
  lines.reverse()
  if lines.is_empty(): lines=[["云桥旧梦","初入山中，尚无往事。"]]
 var cap=3 if tab==2 else 4
 journal_index=clampi(journal_index,0,max(0,lines.size()-cap))
 for i in range(journal_index,min(lines.size(),journal_index+cap)):
  var y=151+(i-journal_index)*(119 if tab==2 else 81)
  var left=153
  if tab==1:
   face(i,Rect2(147,y-18,56,56))
   left+=70
  label(lines[i][0],left,y,18,RED)
  text(lines[i][1],left,y+26,492-left,15,Color("523d2d"))
  g.draw_line(Vector2(145,y+(79 if tab==2 else 53)),Vector2(487,y+(76 if tab==2 else 50)),Color("b7976499"))
 if lines.size()>cap:
  jade("‹",131,531,41,scroll_folio.bind(-cap))
  jade("›",451,531,41,scroll_folio.bind(cap))
 for j in range(3):
  jade(["眼下","相识","往事"][j],183+j*91,531,74,journal_page.bind(j),j==tab)

func scroll_folio(delta):
 journal_index+=delta

func archives():
 heading(("测试档" if g.laboratory else "行旅留影")+"　·　存读记录",rect(".scroll26 h3"))
 for i in range(3):
  var a=g.slots[i]
  var r=rect(".save26",i)
  var mid=r.get_center().y
  label("卷 %d"%(i+1),94,mid+6,16)
  if a:
   for j in range(a.party.size()): face(a.party[j],Rect2(164+j*61,mid-29,58,58))
   label(location(a)+"　·　"+progress(a),367,mid-6,15)
   label("等级 %d　历时 %s　%s"%[a.level,stamp(a.time),a.get("saved_at","")],367,mid+20,13)
  else:
   label("空白卷轴",367,mid-6,16)
   label("尚未记录",367,mid+20,13)
  var shot=snaps.get(i+1)
  if a and shot: g.draw_texture_rect(shot,Rect2(794,mid-48,171,96),false)
  else:
   pic("sky26",794,mid-48,171,96)
   g.draw_rect(Rect2(794,mid-48,171,96),Color("ffffff77"))
   center("旧档无留影" if a else "—",794,mid+6,171,13)
  for j in range(2):
   jade(["保存","读取"][j],978+j*67,mid-15,59,g.slot_action.bind(i+1,j==0),false,30,14,j==0 or a!=null)
 var m=g.modules.records
 var funcs=[g.open_mode.bind("records",0),m.export_pack.bind(true),m.export_pack.bind(false),m.browse,g.open_mode.bind("records",3),music,g.open_mode.bind("manual"),g.home]
 for i in range(7 if g.laboratory else 8):
  jade(["回退记录","合卷备份","导出当前","导入文件","系统设置","音律","操作帮助","回到封面"][i],213+i%4*224,474+int(i/4)*54,103,funcs[i],false,30,14)

func music():
 open("music")

func key(k):
 if k==KEY_Q:
  if g.page==0: return g.change_lead((s.lead+1)%g.party_size())
  if g.page in [2,3,4]: change(1)
  return
 if k==KEY_I: return open("music")
 if k==KEY_H: return open("manual")
 if g.page==5:
  if k in [KEY_UP,KEY_DOWN]: scroll_folio(1 if k==KEY_DOWN else -1)
  if k in [KEY_LEFT,KEY_RIGHT]: journal_page(cycle(g.cat+(1 if k==KEY_RIGHT else -1),3))
  if k in [KEY_ENTER,KEY_N]: open("chapters")
 if g.page not in [1,2,3]: return
 if k==KEY_TAB:
  if actions: action_cursor=cycle(action_cursor+1,actions.size())
  return
 if k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_PAGEUP,KEY_PAGEDOWN]:
  action_cursor=-1
  g.preview=0
  if k in [KEY_LEFT,KEY_RIGHT]: g.choose_cat(cycle(g.cat+(1 if k==KEY_RIGHT else -1),8 if g.page==1 else 6))
  elif k in [KEY_PAGEUP,KEY_PAGEDOWN]: g.shift(5 if k==KEY_PAGEDOWN else -5)
  elif g.options(): g.pick(cycle(g.row+(1 if k==KEY_DOWN else -1),g.options().size()))
  return
 if k not in [KEY_SPACE,KEY_ENTER]: return
 if action_cursor>=0 and action_cursor<actions.size():
  var fn=actions[action_cursor]
  action_cursor=-1
  fn.call()
  return
 var ids=g.options()
 if not ids or g.row>=ids.size(): return
 var i=ids[g.row]
 match g.page:
  1:
   if not keepsake(i): g.consume(i)
  2: g.select_equipment(i)
  3:
   if g.cat and i not in s.known[g.hero]: g.learn(i)
   else: g.cast_preview()
