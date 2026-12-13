'use strict';
// 装备只保存每件的独立变化，品质、基础词条、套装沿用原有图鉴。
const estate=()=>state.house;
const gems11=[['赤霞',0,4,'#ff815b'],['沧浪',3,10,'#73caff'],['青禾',2,24,'#8ee6a3'],['流星',5,4,'#f4caff'],['玄岳',1,4,'#ffe29b']];
const fits11=[0,1,2,3,5,6,7,8,9,10,11,12];
const bonusLimit11=k=>k===2?26:k===3?13:k===7||k===6?2:k>=8?8:4;
const clamp11=(n,m=99999)=>Math.min(m,lifeNum(n));
function init11(s){
 const h=s.house||{},items={};
 for(const i of s.owned){
  const v=h.items?.[i]||{},roll=[];
  if(Array.isArray(v.roll))for(const pair of v.roll.slice(0,2)){
   if(Array.isArray(pair)&&fits11.includes(pair[0])&&lifeNum(pair[1])&&!roll.some(a=>a[0]===pair[0]))roll.push([pair[0],clamp11(pair[1],bonusLimit11(pair[0]))])
  }
  items[i]={roll,lock:v.lock===true,gem:gems11[v.gem]&&Number.isInteger(v.gem)?v.gem:-1,star:clamp11(v.star,3)}
 }
 const pets=Array.from({length:6},(_,i)=>{
  const p=h.pets?.[i]||{};return {caught:p.caught===true,xp:clamp11(p.xp,270),form:clamp11(p.form,2)}
 });
 const follows=Number.isInteger(h.follows)&&pets[h.follows]?.caught?h.follows:-1;
 const furniture=new Set(),slots=Array.from({length:3},(_,j)=>{
  const k=h.slots?.[j];if(!Number.isInteger(k)||k<0||k>5||furniture.has(k))return -1;furniture.add(k);return k
 });
 const letters={};for(let i=0;i<16;i++)if(h.letters?.[i]===0||h.letters?.[i]===1)letters[i]=h.letters[i];
 s.house={letters,items,gems:gems11.map((_,i)=>Math.min(99999,lifeNum(h.gems?.[i],1))),pets,follows,
  scent:clamp11(h.scent,999),finds:clamp11(h.finds),slots,visitors:surveyed(h.visitors,4).slice(0,2),
  decor:[...new Set([0,1,...surveyed(h.decor,6)])],focus:Math.min(6,lifeNum(h.focus,2)),
  pots:[0,1,2].map(i=>clamp11(h.pots?.[i],3)),harvest:clamp11(h.harvest),practice:clamp11(h.practice),altar:surveyed(h.altar,gear.length).filter(i=>items[i]?.star).slice(0,3)}
}
const piece11=i=>estate().items[i],sealed11=i=>!!piece11(i)?.lock;
function roll11(i,exclude=[]){
 const pool=fits11.filter(k=>!exclude.includes(k)),k=pool[Math.floor(Math.random()*pool.length)];
 return [k,Math.max(1,Math.ceil(bonusLimit11(k)*(.12+.04*relic[i].q+Math.random()*.68)))]
}
function inscribe11(i){
 const a=roll11(i);return [a,...(relic[i].q>=3?[roll11(i,[a[0]])]:[])]
}
function new11(i){estate().items[i]={roll:inscribe11(i),lock:false,gem:-1,star:0}}
function discard11(i){
 const p=piece11(i);
 if(p.gem>=0)estate().gems[p.gem]++;
 delete estate().items[i];delete state.forge[i];state.owned=state.owned.filter(j=>j!==i)
}
function added11(i){
 const p=piece11(i);if(!p)return [];
 const out=p.roll.slice();
 if(p.gem>=0)out.push(gems11[p.gem].slice(1,3));
 if(p.star)out.push([gear[i][1]===0?0:2,p.star*(gear[i][1]===0?5:16)],[8+relic[i].el,p.star*4]);
 return out
}
function apply11(ids,v){
 if(!state.house)return;
 for(const i of ids)for(const [k,n] of added11(i))v[k]+=n;
 // 同一套装至少两件镶入相同宝石，每两件多一颗的效果
 for(const [s,n] of counts(ids).entries())if(n>=2){
  for(const [g,[,k,a]] of gems11.entries()){
   const number=ids.filter(i=>relic[i].s===s&&piece11(i)?.gem===g).length;v[k]+=Math.floor(number/2)*a
  }
 }
}
const rock11=k=>'<i class="jewel11" style="--stone:'+gems11[k][3]+'"></i>';
const gemName11=k=>gems11[k][0]+' · '+statText(...gems11[k].slice(1,3));
const starAble11=i=>relic[i].q>=4||i===suits[10].ids[0];
const trash11=()=>state.owned.filter(i=>saleable(i)&&!up(i)&&relic[i].q<=2&&piece11(i).gem<0);
const dust11=ids=>ids.reduce((n,i)=>n+Math.max(2,Math.floor(price(i)*.55+up(i)*2)),0);
function melt11(ids){
 if(!ids.length)return flash('没有可分解的闲置装备');
 modal('smelt11','分解确认','<p>下列装备将被分解，随机词条和强化会清除，镶嵌的宝石自动返回。图鉴记录保留。</p><p class="sub">'+ids.map(plusName).join('　·　')+'</p><p class="gold">可得星砂 '+dust11(ids)+'</p><div class="actions">'+btn('forge11_'+selected,'保留')+btn('melt11_'+(ids.length===1?ids[0]:gear.length),'分解 '+ids.length+' 件',true)+'</div>')
}
function forge11(i){
 if(!owned(i))return;
 selected=i;
 const p=piece11(i),h=estate(),s=relic[i].s,r=suits[s],gem=p.gem,n=trash11().length,fee=12+relic[i].q*3;
 const on=state.wear.includes(i),now=totals(),diff=totals(preview(i)).map((v,k)=>[k,v-now[k]]).filter(([,d])=>d);
 const description=on?'领队已穿戴':diff.map(([k,d])=>'<span class="'+(d>0?'mint':'down')+'">'+marks[k]+(d>0?' +':' ')+d+unit(k)+'</span>').join('　')||'穿戴后属性相同';
 const sockets=gems11.map(([name,k,a,c],g)=>'<button data-do="gem11_'+g+'" class="'+(gem===g?'in11':'')+'" '+(gem!==g&&!h.gems[g]?'disabled':'')+'>'+rock11(g)+'<b>'+name+'</b><small>'+statText(k,a)+'</small><small>'+(gem===g?'取下':'持有 '+h.gems[g])+'</small></button>').join('');
 const hint=starAble11(i)?p.star===3?'神器已觉醒至三重':up(i)<5?'强化至 +5 后可觉醒':p.star===2?'最后一重需龙鳞与霜角各一':'每重需龙鳞一枚，寒渊胜利可得':'橙、红装备与飞霜剑可觉醒';
 const value=p.roll.map(([k,a])=>statText(k,a)).join('　');
 const same=s<0?0:state.wear.filter(j=>relic[j].s===s&&piece11(j).gem===gem&&gem>=0).length;
 modal('forge11','琢玉阁',wallet()+'<div class="temple11"><div class="forgeSide11"><div class="show11 '+(p.star?'divine11':'')+'">'+sigil(i)+'</div><h3 style="color:'+quality(i)+'">'+plusName(i)+'</h3><p>'+(r?r.name+'套装　':'独立散件　')+(p.star?'觉醒 '+p.star+' 重':'')+'</p><p>穿戴预览</p><div class="preview11">'+description+'</div><div class="actions">'+btn('lock11',p.lock?'已收藏 · 解锁':'锁定收藏')+control('scrap11','分解此件',!saleable(i))+'</div><p class="sub">'+hint+'</p>'+control('star11','觉醒 · 龙鳞 '+resonance().scale+'　霜角 '+resonance().horn,!starAble11(i)||p.star>=3||up(i)<5||!resonance().scale||p.star===2&&!resonance().horn)+'</div><div class="forgeBody11"><h3>天工词条</h3><p class="gold">'+(value||'老装备可免费开光，紫品及以上有两条属性。')+'</p>'+control('wash11',p.roll.length?'洗练预览 · '+fee+' 星砂':'免费开光',p.roll.length&&!inLab&&state.dust<fee)+'<h3>宝石镶嵌</h3><div class="gems11">'+sockets+'</div><p class="sub">点击宝石镶入或取下，替换无损。同套装每两件镶同一种宝石，额外激活一颗的属性。'+(gem<0?'当前未镶嵌。':'当前 '+gemName11(gem)+'，领队共鸣 '+Math.floor(same/2)+' 次。')+'</p><div class="actions">'+btn('quarry11','青晶矿 × 1 换随机宝石')+btn('house11','洞府')+'</div></div></div><div class="actions">'+control('trash11','一键分解闲置 · '+n+' 件',!n)+btn('backBag11','返回行囊',true)+'</div><small class="sub">批量仅选未强化、未镶嵌的基础装备（详见分解清单）。穿戴中、收藏、觉醒与保留装备均受保护。</small>')
}
let washPreview11=null;
function craftAction11(k,v){
 if(k==='forge11'){forge11(v);return true}
 if(!['forge11','smelt11','wash11'].includes(mode))return false;
 const i=selected,p=piece11(i),h=estate(),g=p?.gem;
 if(!p)return false;
 let msg='';
 if(k==='backBag11'){bag(gear[i][1],i);return true}
 if(k==='lock11')p.lock=!p.lock;
 else if(k==='star11'&&starAble11(i)&&p.star<3&&up(i)>=5&&resonance().scale&&(p.star<2||resonance().horn)){
  resonance().scale--;if(p.star===2)resonance().horn--;
  equipChange(()=>{p.star++;p.lock=true});msg='神器觉醒 · '+p.star+' 重，已收藏'
 }else if(k==='quarry11'){
  if(!payment(0,0,1))return flash('青晶矿不足，可在市集购买或野外采集'),true;
  const a=Math.floor(Math.random()*gems11.length);h.gems[a]++;msg='获得 '+gemName11(a)
 }else if(k==='gem11'&&gems11[v]&&(g===v||h.gems[v])){
  equipChange(()=>{if(g>=0)h.gems[g]++;p.gem=g===v?-1:v;if(p.gem>=0)h.gems[v]--});msg=g===v?'宝石已取下':'镶嵌完成'
 }else if(k==='wash11'){
  if(!p.roll.length){equipChange(()=>p.roll=inscribe11(i));msg='天工开光 · '+p.roll.map(a=>statText(...a)).join('　')}
  else{
   if(!pay(12+3*relic[i].q))return true;
   washPreview11=inscribe11(i);save();hud();
   modal('wash11','洗练 · '+plusName(i),'<p>原词条　'+p.roll.map(a=>statText(...a)).join('　')+'</p><p class="gold">新词条　'+washPreview11.map(a=>statText(...a)).join('　')+'</p><p class="sub">星砂已消耗。关窗保留原词条。</p>'+btn('forge11_'+i,'保留原词条')+btn('replace11','采用新词条',true));return true
  }
 }else if(k==='replace11'&&washPreview11&&mode==='wash11'){equipChange(()=>p.roll=washPreview11);washPreview11=null;msg='洗练完成'}
 else if(k==='scrap11'&&saleable(i)){melt11([i]);return true}
 else if(k==='trash11'){melt11(trash11());return true}
 else if(k==='melt11'&&mode==='smelt11'){
  const list=v===gear.length?trash11():saleable(v)?[v]:[],n=dust11(list);state.dust+=n;list.forEach(discard11);
  if(!owned(i))selected=state.wear[gear[i][1]];msg='分解 '+list.length+' 件 · 星砂 +'+n
 }else return false;
 save();hud();forge11(selected);chime();if(msg)flash(msg);return true
}
