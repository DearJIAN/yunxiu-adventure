'use strict';
// 练习临时使用一支新队伍，不碰普通档、测试档或手动卷。
function beginGuide15(){
 if(guide15||battle||inLab)return;
 const origin=mode==='title15';
 if(!origin)save();
 titleOrigin15=false;
 guide15={snapshot:state,origin,step:0,from:{x:761,y:762},distance:0};
 stop();state=migrate(fresh());setupField();restore();snap();grace=3600;
 for(const o of mobs)o.asleep=true;
 document.body.classList.add('training15');closePanel();dirtyFrame=true;message15()
}
const chest15=()=>level().things.find(o=>o.type===8);
function guideMove15(){
 if(!guide15||mode!=='field')return;
 const g=guide15;
 if(!g.step){stop();path=route(state.p,{x:663,y:747});return}
 if(g.step===1){const o=chest15();if(dist(o,state.p)<64)return openGuide15();track(o);return}
 if(g.step===3)return practice15()
}
function message15(){
 const d=guide15;if(!d)return;
 const info=[
  ['循路而行','按住 WASD、方向键，或点脚下石路走几步。','示范行走'],
  ['树下藏珍','点亮光处的宝箱，或按 G 让队伍循路过去。','追踪宝箱'],
  ['换上佩剑','比较新旧佩剑，试着把溪光剑装备给听澜。','试穿'],
  ['试一式仙术','绿灵拦路。下一场练习可以放心试招，精、神和物品都会还原。','进入演练'],
  ['身法与五行','先点敌人，再按数字 1–6 施法。按 A 交给队友，X 可加速。','切换自动']
 ][d.step];
 const el=$('coach15');el.hidden=d.step===2;
 el.classList.toggle('arena15',d.step===4);
 el.innerHTML='<img src="'+faces[1]+'"><div><small>月棠　／　实景教学 '+(d.step+1)+' · 5</small><strong>'+info[0]+'</strong><span>'+info[1]+'</span></div><section><button id="coachGo15">'+info[2]+'</button><button id="coachOut15">退出教学</button></section>';
 $('coachGo15').onclick=()=>{if(!guide15)return;if(d.step===4){if(!battle.auto)toggleBattle('auto');$('coach15').hidden=true}else guideMove15()};
 $('coachOut15').onclick=()=>quitGuide15(false);
 $('mark15').hidden=d.step!==1
}
function guideTick15(old){
 const g=guide15;reveal();
 if(!g.step){
  g.distance+=dist(state.p,old);
  if(g.distance>=39){g.step=1;message15();note(587,.38)}
 }
 if(g.step===1&&dist(state.p,chest15())<56)return openGuide15();
 if(pursuit&&!path.length)pursuit=null
}
function guideDraw15(){
 const g=guide15;if(!g||g.step!==1||mode!=='field')return;
 const p=chest15(),w=$('mark15');
 const x=(p.x-cam.x)*zoom,y=(p.y-cam.y-34)*zoom,dx=clamp(x,44,W-44);
 w.style.left=dx+'px';w.style.top=clamp(y,80,H-117)+'px';
 w.textContent=x<32?'‹ 宝箱':x>W-32?'宝箱 ›':'开启'
}
function guideWalk15(p){
 if(guide15.step>=3)return;
 if(guide15.step===1&&dist(p,chest15())<87)return guideMove15();
 stop();path=route(state.p,confine(p))
}
function openGuide15(){
 if(!guide15||guide15.step!==1)return;
 stop();guide15.step=2;message15();const o=chest15();
 state.done[0].push(o.id);gainGear(o.n);chime();
 const slot=gear[o.n][1],current=state.wear[slot];
 modal('lesson15','月棠 · 宝箱里的剑','<div class="duel15">'+[current,o.n].map(i=>'<div>'+icon(i)+'<strong>'+gear[i][0]+'</strong><small>攻击 +'+value(i)+'</small></div>').join('<i>›</i>')+'</div><p>换上溪光剑，看看攻击能提高多少。以后按 B 打开装备，点一件就能比较属性。</p><p class="mint">攻击 +'+(value(o.n)-value(current))+'</p>'+btn('coachEquip15','换上溪光剑',true)+btn('finishGuide15','退出教学'))
}
function equipGuide15(){
 if(guide15?.step!==2)return;
 const d=guide15;wear(chest15().n);d.step=3;closePanel();message15();chime()
}
function practice15(){
 if(guide15?.step!==3)return;
 guide15.step=4;beginFight({n:1,type:5,size:2,trial:true,demo:true,lesson15:true});message15()
}
function quitGuide15(complete=false){
 if(!guide15)return;
 const d=guide15;
 if(battle)endBattle();
 stop();state=d.snapshot;guide15=null;document.body.classList.remove('training15');
 $('coach15').hidden=$('mark15').hidden=true;
 closePanel();setupField();snap();dirtyFrame=true;grace=1.8;hud();
 if(complete){
  if(d.origin){try{sessionStorage.setItem(hint15,'1')}catch{}}
  startSeen15=true;
  const start=tale().phase===0;
  modal('lesson15','月棠 · 江湖再会','<div class="seal15">行</div><p>练习结束，已回到你的旅程。记不清操作时按 H，找不到路就打开行记。</p><div class="actions">'+btn('close','自由探索')+btn(start?'learnStory15':'journal8',start?'去客栈开启序章':'继续旧梦',true)+'</div>')
 }else if(d.origin)welcome15();else flash('练习已结束，原进度未变')
}
$('mark15').onclick=guideMove15;

