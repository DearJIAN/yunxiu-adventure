'use strict';
// 选择水层，抛浮子，等漂后按住收线。失手不消耗鱼饵，协助模式替玩家松线。
function angling17(id=null){
 const f=fisher17();
 if(id!==null){
  const q=breeds17[id];if(!q||!canFish17(id))return flash('记录十二种鱼后，传说鱼才会现身');
  if(!available17(q.port))return visitLake17(q.port);
  f.port=q.port
 }
 save();
 const list=locals17(f.port).filter(q=>canFish17(q.id)).map(q=>q.id),sel=Math.max(0,list.indexOf(id));
 water17={list,sel,time:0,phase:'ready',clock:0,pull:false,assist:f.relax,progress:0,tension:0,slack:0,team:school17(list),food:[],drops:[],angle:true};
 modal('angle17','听水','<canvas id="seaGlass17" aria-label="点水中的鱼抛浮子"></canvas><div class="fishTop17">'+btn('pier17','‹　钓场')+'<span>'+bays16[f.port].name+'　·　'+rods17[skill17()]+'竿</span>'+btn('relax17','协助'+(f.relax?' 开':' 关'))+'</div><section class="reel17"><div><b id="reelName17"></b><small id="advice17"></small></div><div class="bars17"><label>收线<meter min="0" max="1" id="range17"></meter></label><label>拉力<meter min="0" max="1" id="stress17"></meter></label></div><button id="hold17">抛浮子</button></section><button data-do="switch17" id="switch17">换一条　→</button>');
 const b=$('hold17'),c=$('seaGlass17');water17.canvas=c;
 b.onpointerdown=e=>{e.preventDefault();b.setPointerCapture(e.pointerId);hit17()};
 b.onlostpointercapture=b.onpointerup=b.onpointercancel=()=>pull17(false);
 b.onclick=e=>{if(!e.detail)hit17()};
 c.onpointerdown=ev=>{
  const a=water17;if(a.phase!=='ready')return hit17();
  const chosen=a.team.map((p,i)=>[Math.hypot(p.x*innerWidth-ev.clientX,p.y*innerHeight-ev.clientY),i]).sort((r,v)=>r[0]-v[0])[0];
  if(chosen[0]>Math.max(55,Math.min(innerWidth,innerHeight)*.21))return flash('点一条鱼，或点右下角抛浮子');
  a.sel=chosen[1];hit17()
 };
 c.onpointerup=c.onpointercancel=()=>pull17(false);
 updateAngler17();drawWater17()
}
function change17(n=1){
 const a=water17;if(!a?.angle||a.phase!=='ready')return;
 a.sel=(a.sel+n+a.list.length)%a.list.length;note(420,.2);updateAngler17()
}
function hit17(){
 if(mode!=='angle17')return;
 const a=water17,q=breeds17[a.list[a.sel]];
 if(a.phase==='ready'){
  a.phase='cast';a.clock=0;a.wait=1.15+Math.random()*.85;a.floater={x:a.team[a.sel].x,y:a.team[a.sel].y};
  a.drops.push({...a.floater,time:a.time});note(310,.34);updateAngler17();return
 }
 if(a.phase==='cast')return;
 if(a.phase==='bite'){
  a.phase='reel';a.clock=0;a.tension=.12;a.pull=true;a.slack=0;note(534,.4);updateAngler17();return
 }
 pull17(true)
}
function pull17(v){
 if(mode==='angle17'&&water17?.phase==='reel')water17.pull=v
}
function updateAngler17(){
 const a=water17,q=breeds17[a.list[a.sel]],t=a.tension;
 const tips={
  ready:['抛浮子','点鱼，或左右切换，空格下竿'],
  cast:['等一等','等鱼靠近，金圈亮起再提竿'],
  bite:['提竿！','咬钩了！按住此处或空格'],
  reel:a.assist?['协助中','会自动收放，静候鱼跃出水']:t>.72?['松开！','拉力过高，松手让它缓一缓']:a.pull?['收线中','留意拉力，变红前松手']:['按住收线',a.slack>1?'线要松了，快按住！':'按住收线，拉力快满就松开']
 }[a.phase];
 $('hold17').textContent=tips[0];$('advice17').textContent=tips[1];$('reelName17').textContent=q.name+'　·　'+tiers17[q.rarity];
 $('range17').value=a.progress;$('stress17').value=t;
 $('hold17').className=a.phase==='bite'?'lit17':a.phase==='reel'&&t>.72?'warn17':'';
 $('switch17').hidden=a.phase!=='ready'
}
function anglerTick17(dt){
 const a=water17,q=breeds17[a.list[a.sel]],r=q.rarity,u=skill17();
 a.clock+=dt;
 if(a.phase==='cast'&&a.clock>=a.wait){
  a.phase='bite';a.clock=0;note(761,.46);note(983,.32,.12,.15);
  a.drops.push({...a.floater,time:a.time})
 }else if(a.phase==='bite'){
  if(a.assist&&a.clock>.85)hit17();else if(a.clock>3.4-r*.38)return gone17('鱼已游开。金圈出现时就可以提竿。')
 }else if(a.phase==='reel'){
  if(a.assist){if(a.tension>.69)a.pull=false;else if(a.tension<.26)a.pull=true}
  const tug=Math.sin(5*a.clock+.7*q.id)>.36;
  a.tension=clamp(a.tension+dt*(a.pull?.38+r*.138+(tug?.235:0)-u*.058:-.86),0,1);
  a.progress=clamp(a.progress+dt*(a.pull?.44+u*.042-r*.062:-.041),0,1);
  a.slack=(!a.pull&&a.tension<.025)?a.slack+dt:0;
  if(a.tension>=1)return gone17('鱼挣开了。拉力到七成就松手，回落到三成左右再继续。');
  if(a.slack>2.8)return gone17('放线太久了，下次别让线空着。');
  if(a.progress>=1)return land17(q)
 }
 if(!a.last||a.time-a.last>.068||a.lastPhase!==a.phase){a.last=a.time;a.lastPhase=a.phase;updateAngler17()}
}
function gone17(reason){
 const a=water17,id=a.list[a.sel];a.phase='end';a.pull=false;
 modal('lost17','水波渐远','<div class="specimen17">'+fishIcon17(id)+'</div><p>'+reason+'　这次没有消耗任何物品。</p>'+btn('pier17','回钓场')+btn('easy17_'+id,'用协助模式')+btn('fish17_'+id,'再试一次',true))
}
function land17(q){
 const a=water17;if(mode!=='angle17'||a.phase!=='reel')return;
 a.phase='end';a.pull=false;
 const f=fisher17(),id=q.id,k=known17(),prev=f.best[id],len=Math.round(q.size*(7+Math.random()*6.7)),gold=6+q.rarity*5+(!prev?16:0);
 f.best[id]=Math.max(prev,len);f.count[id]++;seaData16().coins+=gold;
 if(!prev&&f.pond.length<6)f.pond.push(id);
 const prize=known17()!==k?trophies17.find(v=>v[0]===known17()):null;
 if(prize?.[0]===16)state.dust+=150;
 save();chime();
 modal('catch17',!prev?'首次记录':len>prev?'刷新纪录':'又见故人','<div class="specimen17">'+fishIcon17(id)+'</div><div class="lead14"><strong>'+q.name+'　'+len/10+' 厘米</strong><span>银贝 +'+gold+'</span></div><p>'+q.lore+'</p><p class="mint">'+(prize?prize[1]+'　·　'+prize[2]:'已放归水中，留影收入鱼谱　'+known17()+' / 16')+'</p><div class="actions">'+btn('pier17','回钓场')+btn('detail17_'+id,'看鱼谱')+btn('cast17','继续垂钓',true)+'</div>')
}
function key17(e,c){
 if(c==='KeyZ'&&mode==='field'&&!guide15&&!e.repeat){fishStart17('field');return true}
 if(!atWater17())return false;
 if(c==='Escape'){if(!e.repeat)back17();return true}
 if(mode!=='angle17')return false;
 if(c==='Space'||c==='Enter'){
  e.preventDefault();if(!e.repeat)hit17();return true
 }
 if(['ArrowRight','ArrowLeft','KeyX'].includes(c)){e.preventDefault();if(!e.repeat)change17(c==='ArrowLeft'?-1:1);return true}
 if(c==='KeyF'&&!e.repeat)action17('relax17');
 return true
}
