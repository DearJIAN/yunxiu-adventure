'use strict';
// 行囊制药只消耗一种药材，药铺与野外都可补充。
function folkReady(id){
 if(!itemCount4(id))return false;
 if(id<16)return true;
 if(id===24)return tale().room<0&&dist(state.p,point(level().start))>20;
 if(id===25)return matSites[state.area].some(o=>o.type===19&&stock().timers[o.index]>state.elapsed);
 if(id===26)return !stock().incense;
 const b=bagItems[id].battle;
 return !!(b.healAmt&&state.hp<hpMax()||b.manaAmt&&state.mp<mpMax())
}
function folkButton(it){
 const id=it.id;
 if(id===27)return '<small>战斗中使用</small>';
 if(id===26&&stock().incense)return '<small>余 '+Math.ceil(stock().incense)+' 秒</small>';
 const label=id<16?'制'+bagItems[id+4].name:id===24&&street()?'室外使用':id===24&&itemCount4(id)&&!folkReady(id)?'已在入口':id===25&&!folkReady(id)&&itemCount4(id)?'暂无可催生':'使用';
 return control('folkUse_'+id,label,!folkReady(id))
}
function looseShelf(){
 const l=stock();
 const rows=looseGear.map(([name,j,v,el,fx,story,cost,key,need,task,effect],n)=>{
  const i=looseStart+n,have=owned(i),ready=cost?l.cash>=cost:l[key]>=need;
  const label=have?'查看装备':cost?cost+' 铜钱':ready?'收下信物':task+' '+l[key]+'/'+need;
  return '<div class="line7">'+gearIcon(i)+'<div><b>'+name+'</b>　'+slots[j]+' · '+statText(j===5?1:j,v)+'<small>'+story+'</small><small>'+(effect||fx.map(([k,a])=>statText(k,a)).join(' '))+'</small></div>'+control('folkGear_'+i,label,!have&&!ready)+'</div>'
 }).join('');
 modal('itemBag','行旅 · 散件与信物',wallet()+'<div class="list7">'+rows+'</div><div class="actions">'+btn('folkBack','物品行囊')+btn('close','返回')+'</div>')
}
function folkAction(k){
 if(k==='looseShelf'){looseShelf();return true}
 if(k==='folkBack'){itemBag();return true}
 const id=Number(k.split('_')[1]),l=stock();
 if(k.startsWith('folkGear_')){
  const g=looseInfo(id);if(!g)return true;
  if(owned(id)){bag(g[1],id);return true}
  if(g[6]?!payment(g[6]):l[g[7]]<g[8])return true;
  gainGear(id);save();hud();looseShelf();chime();flash('收入行囊 · '+g[0]);return true
 }
 if(!k.startsWith('folkUse_')||!['itemBag','sysMenu'].includes(mode)||!Number.isInteger(id)||id<12||id>=27||!folkReady(id))return true;
 const it=bagItems[id];
 let msg=it.name;
 if(id<16){
  addItem4(id+4);l.brewed++;msg='制得 '+bagItems[id+4].name+' × 1'
 }else if(id<24){
  const hp=state.hp,mp=state.mp;
  state.hp=Math.min(hpMax(),hp+(it.battle.healAmt||0));
  state.mp=Math.min(mpMax(),mp+(it.battle.manaAmt||0));
  msg+=' · 精 +'+(state.hp-hp)+'　神 +'+(state.mp-mp)
 }else if(id===24){
  menuOrigin=false;closePanel();stop();state.p=point(level().start);snap();reveal();grace=Math.max(2,grace);msg+=' · 已回到入口'
 }else if(id===25){
  for(const o of matSites[state.area])if(o.type===19)l.timers[o.index]=0;
  msg+=' · 此地草药已再生'
 }else{
  menuOrigin=false;closePanel();l.incense=45;msg+=' · 45 秒内野怪不会主动追击'
 }
 addItem4(id,-1);save();hud();chime();if(mode==='itemBag')itemBag();flash(msg);return true
}
