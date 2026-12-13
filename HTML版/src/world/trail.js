'use strict';
// 独立记录踏勘、首胜和刷新时间。时钟只在野外推进，切图不清空计时。
let arrivalFx=-5,mobs=[],pursuit=null,walkStamp=-1,memoPoint=null,saveClock=0,regionStamp=0,focusRoute=0;
const runeNames=['青篁','流泉','紫晶','玄冰','霜松','赤霞','日轮','月轮'];
const sealNames=['青龙','玄武','白虎','朱雀'];
const zSteps=[1330,940,650,440];
const isFloor=()=>state.area>=3,zone=()=>state.world[state.area];
const percent=i=>Math.floor(100*state.world[i].seen.length/levels[i].samples.length);
const hasSeal=i=>state.done[i].includes(4),unlocked=i=>inLab||i===3||hasSeal(i-1);
const floorOpen=()=>hasSeal(state.area)&&(state.area!==6||!left().some(o=>o.type===7));
const surveyed=(s,n)=>[...new Set((Array.isArray(s)?s:[]).filter(i=>Number.isInteger(i)&&i>=0&&i<n))];
function prepareWorld(s){
 s.done=levels.map((l,i)=>surveyed(s.done?.[i],l.things.length));
 s.elapsed=Number.isFinite(s.elapsed)&&s.elapsed>=0?s.elapsed:0;
 s.world=levels.map((l,i)=>{
  const src=s.world?.[i],respawn={};
  for(const o of l.things.filter(enemy)){
   const value=src?.respawn?.[o.id];
   if(o.type!==7&&s.done[i].includes(o.id))respawn[o.id]=Number.isFinite(value)?Math.min(value,s.elapsed+75):s.elapsed+75
  }
  return {seen:surveyed(src?.seen,l.samples.length),found:surveyed(src?.found,l.things.length),respawn}
 });
 s.lens=Number.isInteger(s.lens)?clamp(s.lens,0,3):1;
 s.cleared=s.cleared===true;
 const a=s.anchor;
 if(!a||![0,1,2].includes(a.area)||![a.x,a.y].every(Number.isFinite))s.anchor={area:0,x:761,y:762}
}
function setupField(){
 bind75();frameBank.clear();tracks8=[];view8={};near8=null;
 const l=level();buildNetwork(l,isFloor()&&!left().some(o=>o.type===13));
 mobs=l.things.filter(enemy).map(o=>{
  const home=confine(o),next=zone().respawn[o.id];
  return {...o,...home,home,dx:0,dy:-1,ai:'patrol',points:[],rethink:0,wait:o.id%3*.28,
   asleep:o.type===7?done(o):next>state.elapsed}
 });
 for(const o of mobs)if(o.type!==7&&!o.asleep)planPatrol(o);
 pursuit=null;memoPoint=null;arrivalFx=t;regionStamp++;radarAt=-1;walkStamp=-1;dirtyFrame=true
}
function exitPoint(){return {type:10,id:-10,...point(level().end)}}
function objects(){
 const list=left().filter(o=>!enemy(o)&&(o.type!==15||level().open)&&(o.type!==16||zone().found.includes(o.id)));
 if(goal8())list.push(goal8());list.push(...resources(),...wild11(),...trail21());list.push(...mobs.filter(o=>!o.asleep),exitPoint());
 if(inLab)list.push(...labMapObjects());
 if(state.area)list.push({type:12,id:-12,x:level().start[0],y:isFloor()?level().nodes[0].y:929});
 if(isFloor()&&!level().open)list.push(level().door);
 return list
}
function wildLabel(o){if(o.type===23)return '留影 · '+species21[o.index][0];if(o.type===22)return familiars[o.index][0];if(o.type===21)return o.id===-91?current9()?.title:o.id===-81?'竹间笛声':'七百年古玉';if(o.type>18)return material(o);
 switch(o.type){
  case 10:return !floorOpen()?'封印之门':state.area===6?'双龙祭坛':names[state.area+1];
  case 12:return state.area===3?'返回三境':'返回'+names[state.area-1];
  case 13:return runeNames[o.n]+'机关';
  case 14:return '传送阵';
  case 15:return sealNames[state.area-3]+'印匣';
  case 16:return '隐秘宝箱';
  case 17:return '四象秘境';
  case 18:return '密道 · 未开'
 }
}
function questText(){
 const n=left().filter(o=>o.type===13).length;
 if(n)return '启动两座机关　'+(2-n)+' / 2';
 if(!hasSeal(state.area))return '穿过密道，取得'+sealNames[state.area-3]+'印';
 if(!floorOpen())return '击败地宫镇守';
 return state.area===6?state.cleared?'四印归位 · 自由探索':'前往双龙祭坛':'前往'+names[state.area+1]
}
function enterRealm(i){
 if(!unlocked(i))return;
 if(!isFloor())state.anchor={area:state.area,x:state.p.x,y:state.p.y};
 closePanel();travel(i)
}
function leaveRealm(){
 const {area,x,y}=state.anchor;closePanel();travel(area);
 state.p=confine({x,y});snap();save();hud();grace=2
}
function wildInteract(o){if(o.type===23){lens21(o.index);return true}if(o.type===22){befriend11(o.index);return true}if(o.type===21){sceneEvent8();return true}if(o.type>18){gather(o);return true}
 if(o.type===17){realmMenu();return true}
 if(!isFloor())return false;
 if(o.type===12){state.area===3?leaveRealm():travel(state.area-1,true);return true}
 if(o.type===10){
  if(!floorOpen()){flash(questText());return true}
  if(state.area<6){travel(state.area+1);return true}
  if(![3,4,5,6].every(hasSeal)){flash('集齐四印后再来祭坛');return true}
  const first=!state.cleared;
  if(first){state.cleared=true;state.dust+=260;for(const id of suits[19].ids)gainGear(id);save();hud()}
  chime();modal('shrine','四象归位','<p class="gold">龙吟入云，地宫石门缓缓开启。<br>四枚灵印化作星光，照亮了回家的路。</p><p>'+(first?'星砂 +260　·　昆仑六件已收入行囊':'四象秘境已通关')+'</p><p class="sub">已找到 '+count(x=>x.type===16)+' / 8 处隐藏宝箱</p>'+btn('close','继续探索')+btn('homeRealm','返回三境',true));return true
 }
 if(o.type===18){flash('分别启动两座机关，解除密道封印');return true}
 if(o.type===14){
  const target=level().things.find(x=>x.type===14&&x.id!==o.id);
  state.p={x:target.x,y:target.y};arrivalFx=t;grace=2;chime();save();snap();reveal();flash('阵法共鸣 · 已抵达另一端');return true
 }
 if(![13,15,16].includes(o.type))return false;
 if(done(o))return true;
 state.done[state.area].push(o.id);chime();
 if(o.type===13){
  const all=!left().some(v=>v.type===13);
  if(all){buildNetwork(level(),true);memoPoint=null;regionStamp++}
  restore();flash(all?'双印共鸣 · 密道开启，按 G 前往印匣':wildLabel(o)+'已启动 · 全队恢复')
 }else{
  const seal=o.type===15,n=state.area-3;
  const prize=seal?80:55,id=suits[(seal?[9,13,16,18]:[8,10,14,17])[n]].ids[seal?0:o.id-4];
  state.dust+=prize;state.herb+=2;gainGear(id);
  modal('relicBox',seal?sealNames[n]+'印归位':'寻得隐秘宝箱','<div class="newDrop">'+icon(id)+'</div><h3 class="gold">'+gear[id][0]+'</h3><p>星砂 +'+prize+'　·　凝露丹 × 2</p><p class="mint">'+(seal?n===3?'击败镇守，拜访北侧祭坛':'已解锁下一层 · '+names[state.area+1]:'秘境藏宝　'+count(x=>x.type===16)+' / 8')+'</p>'+btn('close','收入行囊',true))
 }
 save();hud();return true
}
function recordDefeat(o){
 if(!done(o))state.done[state.area].push(o.id);
 const m=mobs.find(v=>v.id===o.id);if(m)m.asleep=true;
 if(o.type!==7)zone().respawn[o.id]=state.elapsed+75
}
function planPatrol(o){
 let list=level().nodes.filter(x=>dist(o.home,x)<265&&dist(o,x)>85);
 if(!list.length)list=level().nodes.filter(x=>dist(o.home,x)<370&&dist(o,x)>40);
 const target=list[Math.floor(Math.random()*list.length)]||o.home;
 o.points=route(o,target,true);o.ai='patrol'
}
function behind(o){
 if(!enemy(o)||!o.home||o.ai==='chase'||o.type===7)return false;
 const d=dist(o,state.p);
 return d>0&&d<125&&((state.p.x-o.x)*o.dx+(state.p.y-o.y)*o.dy)<-d*.42
}
const sheltered=()=>dist(state.p,point(level().start))<58;
function monsterStep(o,dt){
 if(o.asleep){
  if(o.type===7||state.elapsed<zone().respawn[o.id]||dist(state.p,o.home)<155)return;
  Object.assign(o,o.home,{asleep:false,ai:'patrol',dx:0,dy:-1,wait:1});planPatrol(o);radarAt=-1;return
 }
 if(o.type===7)return;
 const range=dist(o,state.p),facing=(state.p.x-o.x)*o.dx+(state.p.y-o.y)*o.dy;
 o.rethink-=dt;
 if(o.rethink<=0){
  o.rethink=.29;
  const sees=!stock().incense&&!state.peace&&!sheltered()&&grace<=0&&o.ai!=='return'&&range<185&&facing>range*.32&&clearPath(o,state.p);
  if(sees&&o.ai!=='chase'){o.ai='chase';o.wait=0;note(215,.22,.05);radarAt=-1}
  if(o.ai==='chase'){
   if(stock().incense||state.peace||sheltered()||range>310||dist(state.p,o.home)>445){o.ai='return';o.points=route(o,o.home,true)}
   else o.points=route(o,state.p,true)
  }
 }
 if(o.wait>0){o.wait-=dt;return}
 if(!o.points.length&&o.ai!=='chase'){planPatrol(o);o.wait=.4+Math.random();return}
 const target=o.points[0];if(!target)return;
 const d=dist(o,target);
 if(d<.1){o.points.shift();return}
 o.dx=(target.x-o.x)/d;o.dy=(target.y-o.y)/d;
 const step=Math.min(d,(o.ai==='chase'?133:o.ai==='return'?85:33+o.id%4*5)*dt);
 o.x+=o.dx*step;o.y+=o.dy*step;if(step===d)o.points.shift()
}
function reveal(radius=132){
 if(radius===132&&memoPoint&&dist(state.p,memoPoint)<14)return;
 memoPoint={...state.p};
 const l=level(),z=zone(),seen=new Set(z.seen),last=seen.size;
 l.samples.forEach((p,i)=>{if((l.open||!p.hidden)&&dist(p,state.p)<radius)seen.add(i)});
 if(last!==seen.size){
  z.seen=[...seen];dirty=true;regionStamp++;
  if(seen.size===l.samples.length){state.dust+=40;flash(names[state.area]+' · 探索 100%　星砂 +40');chime()}
 }
 for(const x of l.things)if(x.type===16&&!done(x)&&!z.found.includes(x.id)&&dist(state.p,x)<106&&clearPath(state.p,x)){
  z.found.push(x.id);dirty=true;flash('发现隐秘宝箱');note(880,.7)
 }
 updateGuide()
}
function updateGuide(){
 const el=$('progress');if(!el||!state.world)return;
 el.textContent='探索 '+percent(state.area)+'%　·　'+(isFloor()?'藏匣 '+level().things.filter(o=>o.type===16&&done(o)).length+'/2':'宝箱 '+level().things.filter(o=>o.type===8&&done(o)).length+'/'+level().things.filter(o=>o.type===8).length);
 $('guideBtn').innerHTML=pursuit?'停止引路':'追踪 <small>G</small>'
}
function goalObject(){
 const list=objects(),n=isFloor()?!level().open?13:!hasSeal(state.area)?15:!floorOpen()?7:10:opened()?10:state.area===2?7:9;
 return list.filter(o=>o.type===n).sort((a,b)=>dist(state.p,a)-dist(state.p,b))[0]
}
function track(o){
 if(!o)return;
 pursuit=o;path=route(state.p,o);keys.clear();focusRoute=t+.36;updateGuide();radarAt=-1
}
function trackNext(){
 if(pursuit){stop();updateGuide();return}
 const target=goal8()||goalObject();
 if(target){track(target);flash('引路 · '+label(target),1000)}
}
function wildStep(dt){
 state.elapsed+=dt;
 if(stock().incense){
  stock().incense=Math.max(0,stock().incense-dt);
  if(!stock().incense)flash('避尘香已燃尽')
 }
 if((saveClock+=dt)>4){dirty=true;saveClock=0}
 if(!guide15)for(const m of mobs)monsterStep(m,dt);
 if(pursuit&&enemy(pursuit)&&t>focusRoute){path=route(state.p,pursuit);focusRoute=t+.36}
 if(walkStamp!==(pursuit?.id??null)){walkStamp=pursuit?.id??null;updateGuide()}
}
function checkArrival(old){
 reveal();
 const list=objects();
 const near=list.filter(o=>dist(o,state.p)<69&&clearPath(state.p,o)).sort((a,b)=>dist(a,state.p)-dist(b,state.p)),next=near[0];nearby=next;
 $('action').hidden=!next;
 if(next)$('actName').textContent=(enemy(next)?behind(next)?'背袭 · ':'迎战 ':next.type===8?'开启 ':next.type===9?'点亮 ':next.type===11?'采集 ':'')+label(next);
 const hit=near.find(o=>enemy(o)&&!o.labPlaced&&dist(o,state.p)<(o.type===7?53:39));
 if(!state.peace&&!grace&&!sheltered()&&hit&&(!stock().incense||hit.type===7)){interact(hit);return}
 if(pursuit){
  if(pursuit.survey){if(!path.length){stop();updateGuide()}return}
  if(dist(pursuit,state.p)<(enemy(pursuit)?53:17)&&clearPath(state.p,pursuit))return interact(pursuit);
  if(!path.length&&!enemy(pursuit)){stop();updateGuide()}
  return
 }
 if(path.length||!next||enemy(next)||!walking||[14,17,18,22,23].includes(next.type))return;
 if(dist(next,state.p)<21&&dist(old,next)>dist(next,state.p)){interact(next);grace=Math.max(.5,grace)}
}


