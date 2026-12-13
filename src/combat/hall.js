'use strict';
function lists10(s){return s.party.map(i=>people[i]).join(' · ')}
function journal10(){
 const a=resonance(),help='<p class="sub">同场正式胜利让每对同伴好感 +1，听澜与月棠另计剧情好感。三人阵取最低一对。每式每场一次，助攻者下次行动推迟四分之一。</p>';
 const cards=joint10.map(s=>{
  if(s.duo===6)s={...s,party:state.party};
  return '<div class="line7">'+glyph(s.icon)+'<div><b>'+s.name+'</b>　'+(a.uses.includes(s.duo)?'已施展':'')+'<small>'+lists10(s)+'　每人 '+s.cost+' 神<br>'+s.desc+'</small></div><span class="'+(bond10(s.party)>=s.need?'mint':'gold')+'">好感 '+bond10(s.party)+' / '+s.need+'</span></div>'
 }).join('');
 modal('log8','同心 · 合击谱',help+'<div class="list7">'+cards+'</div><div class="actions">'+btn('team','调整出战')+btn('hall10','寒渊')+btn('drill10','直接演练',true)+'</div>')
}
function frostHall10(){
 const a=resonance();
 modal('frost10','玄霜蛟龙','<div class="banner10"><div><small>照雪峰　/　寒渊</small><h3>逆鳞之约</h3><p>上一次冰湖解封，距今已有七百年。<br>这回，龙角上又系着一缕蓝线。</p></div></div>'+
 '<div class="steps10">'+phases10.map((p,i)=>'<div><b>'+['100','70','40','15'][i]+'% · '+p+'</b><small>'+clues10[i]+'</small></div>').join('')+'</div>'+
 '<p class="gold">首胜赠飞霜剑　·　胜场 '+a.victories+'　龙鳞 '+a.scale+'　霜角 '+a.horn+'　最高 '+(a.grade||'—')+'</p><div class="actions">'+btn('jointBook10','合击谱')+btn('team','队伍')+btn('drill10','合击演练')+btn('dragon10','正式挑战 · Lv.'+Math.max(3,state.lv),true)+'</div><p class="sub">演练免好感与神消耗，结束还原。正式战按当前队伍出战，建议三级后挑战。战斗中按 V 选合击。</p>')
}
function action10(k){
 if(k==='hall10')frostHall10();
 else if(k==='jointBook10')journal10();
 else if(k==='dragon10'||k==='drill10')frostStart10(k==='drill10');
 else return false;
 return true
}
function overlayFight10(b){
 const z=b.drake,d=b.foes[0],ready=!b.o.demo&&onDuty(b)&&!b.guide&&!b.interlude;
 if(b.interlude)return '<div class="manual break10"><article><h2>'+phases10[z.phase]+'</h2><p><b class="gold">林月棠</b>　'+b.interlude.text+'</p><p>'+clues10[z.phase]+'</p><button class="primary" data-ui="resume10">应战　›</button></article></div>';
 if(b.list10){
  const choices=joint10.map(s=>activeJoint10(s)).map(s=>{
   const hint=jointReason(s);
   return '<button class="line7" data-joint="'+s.duo+'" '+(hint?'disabled':'')+'>'+glyph(s.icon)+'<div><b>'+s.name+'</b>　'+(s.target==='foe'?'单体':s.target==='revive'?'全队':'全敌')+'<small>'+lists10(s)+'　'+(b.o.rehearse?'演练':bond10(s.party)+' / '+s.need+' 好感　各 '+s.cost+' 神')+'<br>'+s.desc+'</small></div><em>'+(hint||'施放 ›')+'</em></button>'
  }).join('');
  return '<div class="manual joint10"><article><h2>同 心 合 击</h2><div class="list7">'+choices+'</div><button class="secondary" data-ui="joint10">返回选招</button></article></div>'
 }
 if(b.guide)return '';
 const data=z?'<div class="dragonBar"><b>'+phases10[z.phase]+'</b>　'+(z.charge?'冰封倒数 '+z.charge+'　打断 '+z.stagger+'/'+z.limit:z.broken?'已打断 · 下次气竭':z.phase===1?'火克冰晶 · 击破双晶解除冰障':z.phase===2?'暴风雪 · 开盾防御':z.horn?'单体瞄准龙角可破坏':'破角 · 龙攻 −20%')+
 (z.phase!==1&&z.horn>0?'<button data-ui="horn10" class="'+(z.aim?'aimHorn':'')+'">龙角 '+z.horn+'　'+(z.aim?'瞄准中':'瞄准')+'</button>':'')+'</div>':'';
 return data
}
function guideFight10(b){
 const d=b.foes[0],z=b.drake;
 return '<p class="gold">'+(z?'龙角剩余 '+z.horn+' · '+clues10[z.phase]:d.badge||'观察敌人灵属，选用相克的招式。')+'</p><p>合击按 V，需当前行动者参与，每式每战一次。龙吟可用火、雷、破盾技或合击累积打断伤害。</p><div class="chainGrid">'+chains10.map(([x,y,n,v])=>'<div>'+[...disciplines,'冰'][x]+'＋'+[...disciplines,'冰'][y]+' · <b>'+n+'</b><small>'+v+'</small></div>').join('')+'</div><p class="sub">连续元素命中同一敌人触发，前后次序均可。带冰冻的水系攻击作冰计算。敌人标签显示当前印记。</p>'
}
function popMenu10(k,b){
 if(b.interlude){if(k==='resume10'){b.interlude=null;fightUI()}return true}
 if(k==='joint10'&&onDuty(b)&&!b.guide&&!b.o.demo){
  b.list10=!b.list10;b.pending=null;fightUI();return true
 }
 if(b.list10)return true;
 if(k==='horn10'&&b.drake&&!b.guide&&b.drake.phase!==1){
  b.drake.aim=!b.drake.aim;b.focus=b.foes[0];fightUI();return true
 }
 return false
}
function auto10(b,u,book,low){
 if(b.o.demo||b.o.trial&&!b.o.rehearse)return false;
 const z=b.drake,d=b.foes[0],target=b.foes.find(x=>x.crystal&&x.hp);
 const options=joint10.map(s=>activeJoint10(s,b)).filter(s=>!jointReason(s,b));
 const revive=options.find(s=>s.duo===4);
 if(revive&&(low.hp/low.max<.42||b.allies.some(x=>!x.hp))){cast(revive);return true}
 if(z?.horn&&z.phase!==1)z.aim=true;
 if(target||z?.charge){
  const fire=book.filter(s=>s.power&&!blocked(s)&&(s.el===3||!target&&(s.el===0||s.breakShield))).sort((a,b)=>b.power-a.power)[0];
  b.focus=target||d;
  if(fire){cast(fire);return true}
  if(target){const best=[normal,...book].filter(s=>s.power&&!blocked(s)).sort((a,b)=>b.power-a.power)[0];cast(best);return true}
 }
 if(z?.phase===0&&z.horn&&u.mp>=8){
  const strike=book.find(s=>s.power&&s.target==='foe'&&!blocked(s));if(strike){cast(strike,d);return true}
 }
 if(b.boss||b.foes.filter(living).length>=3){
  const s=options.find(s=>s.power>0);
  if(s){cast(s);return true}
 }
 if(z?.charge===1&&u.hp<u.max*.5){cast(guard);return true}
 return false
}
$('raid10').onclick=frostHall10;

