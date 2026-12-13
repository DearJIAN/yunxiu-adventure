extends "res://tests/suite.gd"
## Compare against the JS functions evaluated by Chrome, independently of
## Godot's data exports. Never load the user's browser profile or game saves.
var stage=""
func same(a,b,what):
 if a!=b and errors.size()<12: print(stage," ",what," expected ",str(b).left(240)," received ",str(a).left(240))
 check(a==b,stage+" "+what)

func run():
 var rows=g.read_data("res://.godot/acceptance/html28.json")
 if not check(rows is Dictionary and rows.size()==4,"four HTML scenarios"): return
 for title in rows:
  stage=title
  var row=rows[title]
  var v=records.decode(row.data)
  if not check(v!=null,title+" HTML import"): continue
  if title=="fresh":
   # Verify that the native initial equipment agrees even without migration.
   same(s.wear,row.data.builds,"starting gear")
   same(s.items,row.items+[0,0,0,0],"starting bag with empty local meals")
   same(s.owned,row.data.owned,"starting ownership")
  records.activate(v)
  same(s.party,row.data.party,"party")
  same(s.lead,row.data.hero,"leader")
  same(s.items,row.items+[0,0,0,0],"36 original items and 4 empty local meals")
  same(s.owned,row.data.owned,"ownership")
  same(g.party_size(),row.team.size(),"recruits")
  same(g.quality_limit(),row.cap,"catalogue")
  for k in row.gates: same(g.gate(k),row.gates[k],"unlock "+k)
  for h in range(4):
   var a=row.heroes[h]
   same(s.wear[h],a.slots,"kit "+str(h))
   same(g.stats(h),a.stats,"attributes "+str(h))
   same(g.modules.cloud.speed(h),a.speed,"speed "+str(h))
   same([s.hp[h],s.mp[h]],a.vitals,"vitals "+str(h))
   same(g.exclusive(h).map(func(k):return k.name),a.special,"techniques "+str(h))
   same(s.known[h].map(func(k):return d.artsList4[k].name),a.arts,"spells "+str(h))
   for id in range(160):
    var kit=s.wear[h].duplicate()
    kit[d.gear[id][1]]=id
    same(g.stats(h,kit),a.swaps[id],"hero %d gear %d"%[h,id])
  var saved=s.up.duplicate()
  for id in range(160):
   same([g.gear_value(id),g.price(id)],row.prices[id],"value "+str(id))
   if title=="fresh":
    for rank in range(16):
     s.up[str(id)]=rank
     same(g.gear_value(id),row.rankValues[id][rank],"upgrade %d +%d"%[id,rank])
  s.up=saved
  check(g.store_slot(1) and g.restore_slot(1),stage+" native roundtrip")
  print(stage," compared, ",errors.size()," total differences")
