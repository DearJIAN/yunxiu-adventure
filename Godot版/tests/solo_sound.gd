extends "res://tests/joint_sound.gd"
var heroes=[]

func configure():
 track=g.modules.music.solo
 pack="res://assets/solo_sound/"
 stem_count=106
 for catalog in [d.books,d.scrolls9]:
  for h in range(4):
   for m in catalog[h]:
    if m.get("ult",false):
     heroes.append(h)
     moves.append(m)
 check(moves.size()==20,"all twenty solo ultimates")

func start_move(id:int):
 var h=heroes[id]
 var m=moves[id]
 s.schools[h]=range(d.scrolls9[h].size())
 arrange(0,[h,(h+1)%4,(h+2)%4],3)
 if not m.power:
  g.allies[1].hp=0 if m.target=="revive" else 18
  g.allies[2].hp=21
  g.allies[0].status.poison=2
 generic_cursor=g.modules.music.player
 g.modules.arena.use(m)
