'use strict';
// 每位首领的观察提示与实际招式共用一张表。数值以攻击倍数计。
const bossCards10={
 '逆生竹王':['每两手缠根，群体中毒。带净泉雨。',spell('逆竹生',1,0,'',.55,{target:'all',bad:'poison'})],
 '吞声石':['每两手封住单体术法，普攻可回神。',spell('噤声',4,0,'',1.13,{bad:'seal'})],
 '雪魄':['每两手冰封两息，医修可净化。',spell('风雪迷灯',2,0,'',.7,{target:'all',bad:'ice',chance:.32})],
 '守桥者':['每两手叠一层护盾，地裂诀可直接破盾。',spell('断索',4,0,'',1.4,{selfShield:.12})],
 '雷 · 鼓动':['震击单体三次，优先用土系。',spell('震鼓',0,0,'',1.3,{hits:3,bad:'stun'})],
 '风 · 自由':['吹散阵形，延迟所有队员出手。',spell('长风过隙',1,0,'',.72,{target:'all',delay:.25})],
 '水 · 旧梦':['每两手从伤势中吸取精力。',spell('忆潮',2,0,'',1.21,{drain:.07})],
 '火 · 传薪':['双段火雨暴击率高，及时开盾。',spell('续炬',3,0,'',.84,{target:'all',hits:2,crit:24})],
 '土 · 归根':['重击先破护盾，防御仍然生效。',spell('沉城',4,0,'',1.62,{breakShield:true})],
 '第二声钟':['钟声同时封印和迟滞，先让治疗留神。',spell('暮钟',0,0,'',.78,{bad:'seal',target:'all',chance:.36,delay:.15})],
 '天门前':['收伞时同时命中全队并守御。',spell('照影归',1,0,'',.76,{target:'all',guard:true})],
 '天痕之主':['半血后灵属轮转，轮到首领前注意防御。',spell('裂界',0,0,'',1.16,{target:'all',hits:3})],
 '玄霄麟':['第三手震怒前会落雷，土法克雷。',spell('奔雷烙',0,0,'',1.06,{bad:'stun'})],
 '双龙镇守':['双印护身，每两手以连击加盾。',spell('双龙返',2,0,'',1.28,{hits:2,selfShield:.09})]
};
const phases10=['寒渊初醒','镜晶藏鳞','化龙卷雪','逆鳞狂澜'];
const clues10=['偶数回合寒息。用单体仙术瞄准龙角，破角后龙攻降低两成。','先毁两枚冰晶，冰晶畏火。存续期间本体免疫伤害。','暴风雪覆盖全场，群体护盾能有效减伤。','龙吟倒数两次行动。火系、雷系、破盾技或合击可削减蓄力。'];
function spawnDragon10(b){
 const d=b.foes[0],n=d.n;
 d.dragon=true;d.name='玄霜蛟龙';d.el=2;d.spd=96+n;d.next=period(d);d.atk=23+4*n;
 d.max=d.hp=800+210*n;d.def=n+1;
 b.drake={phase:0,horn:Math.ceil(d.max*.12),maxHorn:Math.ceil(d.max*.12),aim:false,charge:0,stagger:0,limit:Math.ceil(d.max*.055),fired:0};
}
function frostWall10(b){
 const x=b.foes[0],z=b.drake;
 x.shield=Math.round(x.max*.4);
 for(let i=1;i<=2;i++){
  const max=Math.round(x.max*.079),crystal={crystal:true,name:i===1?'朔冰晶':'望冰晶',i,id:i+4,n:x.n,el:1,foe:true,type:4,def:0,spd:1,hp:max,max,shield:0,status:{},next:Infinity,turns:0};
  b.foes.push(crystal);b.units.push(crystal)
 }
 b.focus=b.foes[1];z.aim=false
}
function stageCheck10(b){
 const z=b.drake,d=b.foes[0];
 if(!z||!d.hp||z.phase>=3||d.hp>Math.round(d.max*[.7,.4,.15][z.phase]))return;
 z.phase++;clean(d);d.status.burn=0;d.status.mud=0;
 if(z.phase===1)frostWall10(b);
 if(z.phase===2){d.el=1;d.spd+=12}
 if(z.phase===3){d.el=2;z.charge=2;z.stagger=0;d.spd+=8}
 const text=['','听澜，月亮碎成了两半！别追水里的影子，先烧掉那两颗冰晶。','鳞片下刻着守灯人的名字。它守在这里，是为了等一艘永远不会来的船。','我听见冰下的钟声了。趁它昂首时打断龙吟，我们还有两次机会！'][z.phase];
 b.interlude={text,left:3.25};b.shake=b.clock;note(104,1.4,.15);chime()
}
function interrupt10(){
 const b=battle,z=b.drake;z.charge=0;z.stagger=0;z.broken=true;b.stats.breaks++;pop(b.foes[0],'龙吟打断','#ffeb94',true);note(740,.48)
}
function bossIntent10(u,turn){
 if(u.crystal)return normal;
 if(u.dragon){
  const z=battle.drake;
  if(z.phase===3){
   if(z.broken)return spell('震断 · 气竭',2,0,'',.32);
   return z.charge===1?spell('万里冰封',2,0,'',3.6,{hits:4,target:'all',heavy:true}):spell('寒渊蓄势',2,0,'',.63,{target:'all'})
  }
  if(z.phase===2)return spell('暴风雪',1,0,'',.93,{hits:3,target:'all',bad:'ice',chance:.18});
  if(z.phase===1)return spell('冰镜折光',2,0,'',.74,{target:'all',hits:2});
  return turn%2?spell('探爪',-1,0,'',1):spell('寒冰吐息',2,0,'',1.15,{bad:'ice',chance:.6})
 }
 if(!u.trait)return;
 if(u.trait==='天痕之主'&&u.hp<=u.max*.5)return {...u.skill,el:u.el,heavy:true};
 if(turn%2===0)return u.skill
}
function dragonAfter10(b,u,f){
 const z=b.drake;
 if(u.trait==='天痕之主'&&u.hp<=u.max*.5)u.el=(u.el+1)%5;
 if(!u.dragon||f.skip||z.phase!==3)return;
 if(z.broken){z.broken=false;z.charge=2}
 else if(--z.charge===0){z.fired++;z.charge=2;z.stagger=0}
}
function dragonDamage10(x,s,n){
 if(x.crystal)return s.el===3?Math.round(n*1.7):n;
 if(!x.dragon)return n;
 const b=battle,z=b.drake;
 if(z.phase===1&&b.foes.some(v=>v.crystal&&v.hp))return 0;
 if(z.aim&&z.horn>0&&s.target==='foe'){
  z.horn=Math.max(0,z.horn-n);
  if(!z.horn){x.atk=Math.floor(x.atk*.8);z.aim=false;pop(x,'龙角破坏','#ffca6b',true);chime()}
 }
 if(z.charge&&(s.el===3||s.el===0||s.breakShield||s.duo!=null)){
  z.stagger+=n;if(z.stagger>=z.limit)interrupt10()
 }
 return Math.min(n,Math.max(0,x.hp-Math.round(x.max*[.7,.4,.15,0][z.phase])))
}
function dragonResult10(lost=false,quit=false){
 const b=battle,a=resonance(),z=b.drake,practice=b.o.rehearse,g=grade10(b),stats=summary10(b);
 let prize='';
 if(!lost&&!quit&&!practice){
  const cash=150+b.o.n*12,dust=55+(g==='S'?45:0);
  a.victories++;a.scale++;if(!z.horn)a.horn++;
  a.grade=!a.grade||'SABC'.indexOf(g)<'SABC'.indexOf(a.grade)?g:a.grade;
  state.life.cash+=cash;state.dust+=dust;gain9(88);record10(b);
  prize='龙鳞 +1　'+(!z.horn?'霜角 +1　':'')+'铜钱 +'+cash+'　星砂 +'+dust;
  if(a.victories===1){const i=suits[10].ids[0];gainGear(i);prize+='　首胜 · '+gear[i][0]}
 }
 if(!practice&&!quit){
  for(const p of b.allies)state.loss[p.id]=[p.max-Math.max(1,p.hp),p.cap-p.mp];
  [state.hp,state.mp]=vitals(state.hero);
  if(lost)restore()
 }
 endBattle();
 if(quit)return frostHall10();
 if(!lost)chime();
 modal('iceResult10',lost?'雪尽再来':practice?'演练完成':'冰河解封',stats+'<p>'+(!z.horn?'龙角已破':'龙角完好')+'　·　冰封释放 '+z.fired+' 次</p><p class="gold">'+(practice?'演练不结算奖励，已还原战前状态。':lost?'全队精、神已恢复。建议先破角再集火冰晶。':prize)+'</p><div class="actions">'+btn('hall10','寒渊挑战')+btn('close','返回探索',true)+'</div>')
}
function frostStart10(practice=false){
 closePanel();beginFight({type:7,n:practice?3:Math.max(3,state.lv),size:1,dragon:true,rehearse:practice,trial:practice})
}
