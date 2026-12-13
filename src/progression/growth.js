'use strict';
// 每位队员单独记录境界小阶段、经脉、流派招式与出战配置。
const paths9=[['御剑','破军','剑心','雷剑'],['花灵','岐黄','巫蛊','灵泉'],['凝霜','赤焰','奔雷','地脉'],['金城','凤羽','天风','星律']];
const channels9=['任脉','督脉','冲脉','带脉','阴阳跷脉','阴阳维脉'];
const channelDesc9=['精上限 +18 · 受疗 +5%','攻击 +3 · 暴击 +2%','神上限 +6 · 五灵伤害 +3%','防御 +3','身法 +4 · 闪避 +1%','异常命中 +5% · 护盾量 +5%'];
const sigils9=['初境','中境','圆满'];
function initGrowth9(s){
 const old=Array.isArray(s.training)?s.training:[];
 s.training=people.map((_,h)=>{
  const a=old[h]||{},num=(n,m,f=0)=>Math.min(lifeNum(n,f),m),known=surveyed(a.known,16).sort((x,y)=>x-y).filter((i,_,list)=>i%4===0||Array.from({length:i%4},(_,k)=>list.includes(i-1-k)).every(Boolean));
  const list=surveyed(a.page,45).filter(i=>i<6||i>=22||known.includes(i-6)&&!scrolls9[h][i-6].passive);
  return {stage:num(a.stage,29),xp:num(a.xp,1e7,s.lv*15),points:num(a.points,9999,2+s.lv),veins:channels9.map((_,j)=>num(a.veins?.[j],5)),known,page:[...new Set([...list,0,1,2,3,4,5])].slice(0,6)}
 })
}
const trainee=(h=state.hero)=>state.training[h],major9=a=>Math.floor(a.stage/3),title9=a=>realms75[major9(a)]+' · '+sigils9[a.stage%3];
const page9=h=>battlePool(h);
const cost9=a=>({xp:30+a.stage*8,ore:1+Math.floor(a.stage/12),leaf:1+Math.floor(a.stage/15)});
function augment9(v,ids,owner){
 const h=owner??state.builds.indexOf(ids),a=trainee(h<0?state.hero:h),[ren,du,chong,dai,qiao]=a.veins,n=a.stage;
 v[0]+=du*3+n*2+Math.min(12,Math.floor((state.sword4?.[h<0?state.hero:h]||0)/40));v[5]+=Math.floor((state.affinity4?.[h<0?state.hero:h]||0)/25);v[1]+=dai*3+n;v[2]+=18*ren+9*n;v[3]+=6*chong+2*n;v[5]+=2*du;v[7]+=qiao;
 for(let j=8;j<13;j++)v[j]+=chong*3;
 for(const i of a.known){const s=scrolls9[h<0?state.hero:h][i];if(s.passive)v[s.passive[0]]+=s.passive[1]}
}
function gain9(xp){
 state.training.forEach((a,h)=>{a.xp+=state.party.includes(h)?xp:Math.ceil(xp/2);if(state.party.includes(h))a.points+=1})
}

let growthPage=0,hero9=0,branch9=0,replacing9=-1;
function cultivation(h=state.hero,page=0,branch=0){
 hero9=h;growthPage=page;branch9=branch;
 const a=trainee(h),c=cost9(a),rank=major9(a),l=stock(),max=a.stage===29;
 const status='<div class="hero9">'+joinedHeroes().map(j=>'<button data-do="char9_'+j+'" class="'+(j===h?'sel9':'')+'"><img src="'+faces[j]+'"><span>'+people[j]+'<small>'+title9(trainee(j))+'</small></span></button>').join('')+'</div>';
 const tabs='<div class="actions">'+['境界突破','经脉','流派','技能总览'].map((n,i)=>btn('train9_'+i,n,i===page)).join('')+'</div>';
 let text='';
 if(page===0){
  text='<div class="stages9">'+realms75.map((n,i)=>'<span class="'+(i===rank?'sel9':i<rank?'lit9':'')+'">'+n+'<small>'+['○○○','●○○','●●○','●●●'][clamp(a.stage-i*3+1,0,3)]+'</small></span>').join('')+'</div><div class="box9"><h3>'+title9(a)+'</h3><p>'+(max?'九天之上，再无桎梏。':'下一阶 · '+title9({stage:a.stage+1})+'　攻击 +2　防御 +1　精 +9　神 +2')+'</p>'+
  (max?'':'<p>修为 '+a.xp+' / '+c.xp+'　月露草 '+l.leaf+' / '+c.leaf+'　青晶矿 '+l.ore+' / '+c.ore+'</p><div class="actions">'+btn('rise9',a.stage%3===2?'挑战心魔':'凝神进阶',true)+btn('gather9_19','寻草')+btn('gather9_20','采矿')+'</div>')+'</div><p class="sub">战斗积累修为，候补得一半。每升大境需通过试炼，失败保留突破材料。</p>'
 }else if(page===1){
  text='<div class="grid9">'+channels9.map((n,i)=>'<section>'+glyph([6,0,12,19,21,23][i])+'<div><b>'+n+'　'+a.veins[i]+' / 5</b><small>'+channelDesc9[i]+'</small></div>'+control('vein9_'+i,a.veins[i]===5?'圆通':(1+a.veins[i])+' 点',a.veins[i]===5)+'</section>').join('')+'</div><p class="sub">每次打通一重，效果累加。阴阳维脉的异常命中加成按百分点计算。</p>'
 }else if(page===2){
  text='<div class="actions">'+paths9[h].map((n,i)=>btn('branch9_'+i,n+'流',i===branch)).join('')+'</div>';
  text+='<div class="list7">'+scrolls9[h].slice(branch*4,branch*4+4).map((s,j)=>{
   let i=j+branch*4,known=a.known.includes(i),locked=j>0&&!a.known.includes(i-1),cost=[1,2,3,5][j],use=a.page.includes(i+6);
   return '<div class="line7">'+glyph(s.icon)+'<div><b>'+(s.passive?'心法':s.ult?'绝技':disciplines[s.el]+'系')+' · '+s.name+'</b><small>'+s.desc+(s.passive?'':'　威力 '+powerVal(s))+(s.cost?'　消耗 '+s.cost+' 神':'')+'</small></div>'+
   (known?control('assign9_'+(i+6),s.passive?'已生效':'已学会 · 战斗可用',true):control('learn9_'+i,locked?'需前式':cost+' 点领悟',locked&&!debug75('allSkills')))+'</div>'
  }).join('')+'</div>'
 }else{
  const pool=learnedSkills(h);
  const line=s=>'<div class="line7">'+glyph(s.icon)+'<div><b>'+elText(s.el)+' · '+s.name+(s.ult?' · 绝技':'')+'</b><small>'+s.desc+'</small></div><em class="pow9">威力 '+powerVal(s)+'<br>'+s.cost+' 神</em></div>';
  text='<p class="gold">已学的专属技能与五行仙术在战斗中全部可用，无需装配。</p>'
   +'<h4 class="sub">专属技能 · '+pool.exclusive.length+' 式</h4><div class="list7">'+pool.exclusive.map(line).join('')+'</div>'
   +'<h4 class="sub">五行仙术 · '+pool.arts.length+' 式</h4><div class="list7">'+(pool.arts.length?pool.arts.map(line).join(''):'<p class="sub">尚未领悟 · 在队伍面板的五行仙术中领悟</p>')+'</div>'
 }
 modal('grow9','问道 · '+people[h]+'　　技能点 '+a.points,status+tabs+text+'<div class="actions">'+btn('study22_'+h*3,'十二心诀 · 6')+btn('team','编队')+btn('close','返回',true)+'</div>')
}
function promote9(h){
 const a=trainee(h),c=cost9(a);
 if(a.stage>=29||a.xp<c.xp||!payment(0,c.leaf,c.ore))return;
 a.xp-=c.xp;a.points+=a.stage%3===2?4:2;a.stage++;
 restore();save();hud();chime();cultivation(h);flash(people[h]+' · '+title9(a))
}
function growAction(k){
 if(k==='grow9'){replacing9=-1;cultivation();return true}
 if(mode!=='grow9')return false;
 const h=hero9,a=trainee(h),i=Number(k.split('_')[1]);
 if(k.startsWith('char9_')){replacing9=-1;cultivation(i,growthPage);return true}
 if(k.startsWith('train9_')){replacing9=-1;cultivation(h,i,branch9);return true}
 if(k.startsWith('branch9_')){cultivation(h,2,i);return true}
 if(k.startsWith('gather9_'))return lifeAction('hunt'+i);
 if(k==='rise9'){
  const c=cost9(a);
  if(a.stage>=29)return true;
  if(a.xp<c.xp||stock().leaf<c.leaf||stock().ore<c.ore){flash('修为或材料不足');return true}
  if(a.stage%3===2){if(!state.party.includes(h)){flash('请先让该角色出战');return true}
   closePanel();beginFight({ascend:h,type:7,n:1+major9(a)*2,size:1+Math.min(4,major9(a)),trial:true})
  }else promote9(h);
  return true
 }
 if(k.startsWith('vein9_')){
  const cost=1+a.veins[i];if(cost>5||a.points<cost){flash('技能点不足');return true}
  a.points-=cost;a.veins[i]++
 }else if(k.startsWith('learn9_')){
  const cost=[1,2,3,5][i%4];if(a.known.includes(i))return true;
  if(debug75('allSkills')){for(let j=i-i%4;j<=i;j++)if(!a.known.includes(j))a.known.push(j)}
  else{if(a.points<cost||i%4&&!a.known.includes(i-1)){flash('技能点不足或未领悟前式');return true}a.points-=cost;a.known.push(i)}
  chime()
 }else if(k.startsWith('assign9_')){replacing9=i;cultivation(h,3,branch9);return true}
 else if(k.startsWith('slot9_')){
  if(replacing9<0||!own22(a,h,replacing9)||a.page.includes(replacing9)){flash('请先从下方选择招式');return true}
  a.page[i]=replacing9;replacing9=-1;chime()
 }else if(k==='base9'){a.page=[0,1,2,3,4,5];replacing9=-1}
 else return false;
 save();hud();cultivation(h,growthPage,branch9);return true
}
$('growBtn').onclick=()=>growAction('grow9');


