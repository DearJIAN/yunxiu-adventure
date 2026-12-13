'use strict';
// 五灵编号与装备词条 8..12 一一对应。前两种沿用旧物品的编号和套装加成。
const spiritColors=['#deb0ff','#74f5c6','#84daff','#ff9467','#ffd477'];
const roles=['剑修','医修','法师','辅助'],affinity=[1,2,0,3],swift=[119,103,96,111];
const beats=[2,4,3,1,0],factor=(a,b)=>beats[a]===b?1.4:beats[b]===a?.75:1;
const elText=e=>'<b style="color:'+spiritColors[e]+'">'+disciplines[e]+'</b>';
const circleText=[2,3,1,4,0,2].map(elText).join(' › ');
const spell=(name,el,cost,desc,power=0,more={})=>({name,el,cost,desc,power,hits:1,target:'foe',...more});
const books=[
 [
  spell('流风诀',1,12,'单体二连斩，共 200% 伤害',2,{hits:2}),
  spell('引雷刺',0,14,'单体 145%，眩晕 1 次',1.45,{bad:'stun'}),
  spell('磐石心',4,9,'自身护盾 35%，吸引单体攻击 2 次行动',0,{target:'self',shield:.35,taunt:2}),
  spell('回风舞',1,16,'敌方全体二连斩，共 125%',1.25,{target:'all',hits:2}),
  spell('焚心剑',3,15,'单体 185%，目标半血以下伤害翻倍',1.85,{execute:true}),
  spell('天河落',2,26,'万剑齐落，敌方全体三连击，共 265%',2.65,{hits:3,target:'all'})
 ],[
  spell('花间露',2,12,'单体 150%，自身回复 16% 精',1.5,{drain:.16}),
  spell('回春术',1,10,'一名队友回复 48% 精，解除负面状态',0,{target:'friend',heal:.48,clean:true}),
  spell('净泉雨',2,18,'全队回复 24% 精，解除负面状态',0,{target:'team',heal:.24,clean:true}),
  spell('夜兰香',1,12,'敌方全体 75%，中毒 3 次',.75,{target:'all',bad:'poison'}),
  spell('蝶引魂',4,18,'复苏一名倒下的队友，回复 55% 精',0,{target:'dead',heal:.55}),
  spell('莲华生',2,28,'复苏全队，回复 60% 精，净化并加盾 18%',0,{target:'revive',heal:.6,clean:true,shield:.18})
 ],[
  spell('霜河引',2,12,'单体 165%，冰冻 1 次，自身护盾 15%',1.65,{bad:'ice',selfShield:.15}),
  spell('流火星',3,14,'单体三连击，共 235%',2.35,{hits:3}),
  spell('惊雷咒',0,17,'敌方全体 120%，各有 35% 几率眩晕',1.2,{bad:'stun',chance:.35,target:'all'}),
  spell('风卷残云',1,15,'敌方全体 110%，行动推迟 20%',1.1,{target:'all',delay:.2}),
  spell('地裂诀',4,13,'单体 180%，先破盾再造成伤害',1.8,{breakShield:true}),
  spell('九霄劫',0,30,'雷暴轰击全体四次，共 300%，封印 2 次',3,{hits:4,target:'all',bad:'seal'})
 ],[
  spell('烬羽斩',3,12,'单体 170%，暴击率额外提高 40%',1.7,{crit:40}),
  spell('金城阵',4,16,'全队获得 24% 护盾',0,{target:'team',shield:.24}),
  spell('乘风令',1,14,'其余队友下次行动提前 45%，暴击 +25% 两次',0,{target:'team',haste:true}),
  spell('锁灵符',0,11,'单体 135%，封印 2 次',1.35,{bad:'seal'}),
  spell('沧海珠',2,8,'另一名队友恢复 26 神，解除负面状态',0,{target:'other',mana:26,clean:true}),
  spell('凤鸣天阙',3,26,'全体二连击，共 225%，全队获得 25% 护盾',2.25,{hits:2,target:'all',teamShield:.25})
 ]
];
books.forEach((list,h)=>list.forEach((s,i)=>Object.assign(s,{icon:6*h+i,ult:i===5})));
// 五行仙术：全队共享的仙术谱（仙剑4式），五系各四阶，每人自选流派领悟，学了即可在战斗中使用。
// 在出战页中编码为 25+id（id=系*4+阶），与基础招式 0–5、流派 6–21、心诀 22–24 并列。
const arts4=[
 [spell('落雷诀',0,10,'单体 125%，25% 几率眩晕',1.25,{bad:'stun',chance:.25}),
  spell('疾雷闪',0,14,'单体二连，共 180%',1.8,{hits:2}),
  spell('万雷天牢',0,18,'敌方全体 130%，30% 几率眩晕',1.3,{target:'all',bad:'stun',chance:.3}),
  spell('神霄天雷',0,24,'单体 280%，穿甲',2.8,{pierce:true})],
 [spell('清风咒',1,9,'单体 115%',1.15),
  spell('风刃连环',1,13,'单体三连，共 165%',1.65,{hits:3}),
  spell('旋风裂空',1,17,'敌方全体 120%，行动推迟 20%',1.2,{target:'all',delay:.2}),
  spell('罡风破阵',1,23,'敌方全体 175%，先破盾再造成伤害',1.75,{target:'all',breakShield:true})],
 [spell('凝水诀',2,9,'单体 115%，30% 几率冰冻',1.15,{bad:'ice',chance:.3}),
  spell('寒冰刺',2,13,'单体 165%，冰冻 1 次',1.65,{bad:'ice'}),
  spell('冰封千里',2,18,'敌方全体 115%，45% 几率冰冻',1.15,{target:'all',bad:'ice',chance:.45}),
  spell('天河倒悬',2,24,'敌方全体 195%',1.95,{target:'all'})],
 [spell('星火诀',3,10,'单体 125%',1.25),
  spell('烈焰掌',3,14,'单体 175%',1.75),
  spell('焚天火雨',3,18,'敌方全体 140%',1.4,{target:'all'}),
  spell('九阳真火',3,24,'单体 270%，目标半血以下伤害翻倍',2.7,{execute:true})],
 [spell('落石诀',4,9,'单体 120%',1.2),
  spell('地刺阵',4,13,'敌方全体 110%',1.1,{target:'all'}),
  spell('山崩地裂',4,17,'单体 205%，先破盾再造成伤害',2.05,{breakShield:true}),
  spell('后土镇岳',4,23,'敌方全体 165%，全队获得 15% 护盾',1.65,{target:'all',teamShield:.15})]
];
const artsList4=arts4.flat();
artsList4.forEach((s,id)=>Object.assign(s,{icon:100+id,art4:id}));
const artsCost4=[30,70,140,260],artsLv4=[1,4,7,10];
// 威力值：招式强弱的标尺（伤害倍率/回复比例×100），威力越大伤害越高，不等于实际伤害。
const powerVal=s=>s.power?Math.round(s.power*100):s.heal?Math.round(s.heal*100):0;
// 已学技能池：专属（基础+已学流派+已学心诀）与五行仙术，学了就能在战斗中使用，不再装配六式。
function learnedSkills(h){
 const a=trainee(h);
 return {
  exclusive:[...books[h],...scrolls9[h].filter((s,i)=>a.known.includes(i)&&!s.passive),...heart22.slice(h*3,h*3+3).filter(s=>learned22().open.includes(s.art22))],
  arts:state.arts4.known[h].map(id=>artsList4[id])
 }
}
function battlePool(h){
 if(battle?.o.demo)return books[h];
 const {exclusive,arts}=learnedSkills(h),pool=[...exclusive,...arts];
 if(academy22()&&Math.floor(battle.o.class22/3)===h){const s=heart22[battle.o.class22];return [s,...pool.filter(v=>v!==s)]}
 return pool
}
const glyph=i=>i>=100?'<i class="glyph art4" style="background-position:'+artsList4[i-100].el*25+'% '+(i-100)%4*100/3+'%"></i>':i>=24&&i<36?artIcon22(i):'<i class="glyph" style="background-position:'+i%6*20+'% '+(Math.floor(i/6)*100/3)+'%"></i>';
function rememberLead(){state.loss[state.hero]=[hpMax()-state.hp,mpMax()-state.mp]}
function vitals(h){
 const v=totals(state.builds[h]),d=state.loss[h];
 return [clamp(v[2]-d[0],1,v[2]),clamp(v[3]-d[1],0,v[3])]
}
const speedOf=h=>swift[h]+totals(state.builds[h])[4]-100+state.lv+trainee(h).veins[4]*4;
const bar4=(label,value,max,color)=>'<span class="bar4"><em>'+label+'</em><i><b style="width:'+clamp(100*value/max,0,100)+'%;background:'+color+'"></b></i><small>'+value+'/'+max+'</small></span>';
function teamPanel(h=state.hero){
 rememberLead();syncParty();
 const joined=joinedHeroes();if(!joined.includes(h))h=state.hero;
 const bench=joined.filter(i=>!state.party.includes(i)),active=state.party.includes(h);
 const cards=joined.map(i=>{
  const [hp,mp]=vitals(i),v=totals(state.builds[i]);
  return '<button class="heroCard'+(i===h?' chosen':'')+'" data-do="view'+i+'"><img src="'+faces[i]+'"><span class="hcMain"><b>'+people[i]+' <small>'+roles[i]+'</small> '+elText(affinity[i])+'</b>'
   +bar4('精',hp,v[2],'#e5484d')+bar4('神',mp,v[3],'#3e8ef7')+bar4('经验',state.xp,need(),'#f5c542')
   +'<small class="hearts4">'+'♥'.repeat(Math.floor(state.affinity4[i]/20))+'♡'.repeat(5-Math.floor(state.affinity4[i]/20))+' 好感 '+state.affinity4[i]+' · 剑意 Lv.'+Math.min(12,Math.floor(state.sword4[i]/40))+'</small>'
   +'</span><em class="hcTag">'+(i===state.hero?'领队':state.party.includes(i)?'出战':'候补')+'</em></button>'
 }).join('');
 const pool=learnedSkills(h);
 const wall=[...pool.exclusive,...pool.arts].map(s=>'<span class="wallIcon" title="'+s.name+' · 威力 '+powerVal(s)+' · '+s.cost+' 神">'+glyph(s.icon)+'<small>'+s.name+'</small></span>').join('');
 const spells='<div class="skillWall">'+wall+'</div>';
 const flow=trainee(h).known.length,heart=learned22().open.filter(i=>Math.floor(i/3)===h).length;
 const entries='<div class="skillEntries">'
  +'<button data-do="grow9"><b>专属技能</b><small>基础 6 · 流派 '+flow+'/16 · 心诀 '+heart+'/3</small></button>'
  +'<button data-do="arts4_'+h+'"><b>五行仙术</b><small>已领悟 '+state.arts4.known[h].length+'/20 · 自选流派</small></button></div>';
 modal('team','同行 · 队伍与仙术','<div class="teamLayout"><section class="teamCards">'+cards+'</section><section class="teamMain">'+spells+entries+'</section></div><p class="sub">五灵相克 '+circleText+(bench.length?' · 选择候补替换队友':' · 同行伙伴随主线相遇')+(state.lv<3?' · 三级解锁绝技':'')+'</p><div class="actions">'+(h===state.hero?'':btn('lead'+h,'设为领队'))+(active&&h!==state.hero&&bench.length?btn('swap'+h,'换入'+people[bench[0]]):!active?state.party.slice(1).map(i=>btn('swap'+i,'替换'+people[i])).join(''):'')+btn('jointBook10','合击谱')+btn('showcase','三打五试玩 · 全绝技',true)+btn('close','返回探索')+'</div>')
}
let artsHero=0,artsEl=1;
let joinThen=null;
function joinCard(h,then){
 joinThen=then||null;chime();
 modal('join4','新的同行者','<div class="joinCard" style="--el:'+spiritColors[affinity[h]]+'"><img src="'+faces[h]+'"><h2>'+people[h]+'</h2><p>'+arts[h][0]+' · '+roles[h]+' · '+disciplines[affinity[h]]+'系</p><h3>加入队伍</h3></div><div class="actions">'+btn('joinOk4','继续',true)+'</div>')
}
function artsPanel(h=state.hero){
 if(!joinedHeroes().includes(h))h=state.hero;
 artsHero=h;
 const known=state.arts4.known[h];
 const tabs=joinedHeroes().map(j=>'<button data-do="arts4_'+j+'" class="'+(j===h?'sel23':'')+'"><img src="'+faces[j]+'">'+people[j]+'<small>'+state.arts4.known[j].length+'/20</small></button>').join('');
 // 仙剑4式五行轮盘：相生序排布（水→风→火→土→雷），星线为相克。
 const order=[2,1,3,4,0],pos=[[50,11],[87,38],[73,82],[27,82],[13,38]];
 const pts=order.map((el,i)=>pos[i].join(',')).join(' ');
 const star=[0,2,4,1,3,0].map(i=>pos[i].join(',')).join(' ');
 const nodes=order.map((el,i)=>{
  const cnt=[0,1,2,3].filter(t=>known.includes(el*4+t)).length;
  return '<button class="elNode'+(el===artsEl?' sel':'')+'" data-do="el4_'+el+'" style="left:'+pos[i][0]+'%;top:'+pos[i][1]+'%;--el:'+spiritColors[el]+'">'
   +'<i style="background-position:'+el*25+'% 100%"></i><b>'+disciplines[el]+'</b><small>'+cnt+'/4</small></button>'
 }).join('');
 const wheel='<div class="elWheel"><svg viewBox="0 0 100 100"><polygon points="'+pts+'" class="elRing"/><polygon points="'+star+'" class="elStar"/></svg>'
  +'<div class="elCenter"><img src="'+faces[h]+'"><b>'+people[h]+'</b><small>仙术 '+known.length+'/20</small></div>'+nodes+'</div>';
 const el=artsEl;
 const rows=arts4[el].map((s,tier)=>{
  const id=el*4+tier,have=known.includes(id);
  const prevOk=tier===0||known.includes(id-1),lvOk=state.lv>=artsLv4[tier];
  const foot=have?'<em class="mint">已领悟 · 战斗可用</em>':prevOk&&lvOk?btn('learn4_'+id,'领悟 · '+artsCost4[tier]+' 星砂'):'<em>'+(!prevOk?'先悟上一阶':artsLv4[tier]+' 级解锁')+'</em>';
  return '<div class="artRow'+(have?' have':'')+'">'+glyph(s.icon)+'<span><b>'+s.name+' <small>'+['一阶','二阶','三阶','四阶'][tier]+'</small></b><small>威力 '+powerVal(s)+' · '+s.cost+' 神 · '+s.desc+'</small></span>'+foot+'</div>'
 }).join('');
 modal('arts4','五行仙术 · '+people[h],'<div class="artsTabs">'+tabs+'</div><p class="sub">全队共享的仙术谱，每人自选流派领悟（星砂 '+(inLab?'∞':state.dust)+'）。点轮盘选系，领悟后战斗中直接可用。</p>'
  +'<div class="artsLayout">'+wheel+'<section class="artTiers"><h3 style="color:'+spiritColors[el]+'">'+disciplines[el]+'系仙术</h3>'+rows+'</section></div>'
  +'<div class="actions">'+btn('team','返回队伍')+btn('close','返回探索',true)+'</div>')
}
function partyAction(k){
 if(k==='joinOk4'){const t=joinThen;joinThen=null;closePanel();t?.();return true}
 if(k==='showcase'&&mode==='team'){closePanel();beginFight({demo:true,trial:true,n:3,type:7,size:5});return true}
 if(k==='team'){teamPanel();return true}
 if(k.startsWith('arts4_')){artsEl=affinity[+k.slice(6)];artsPanel(+k.slice(6));return true}
 if(k.startsWith('el4_')){artsEl=+k.slice(4);artsPanel(artsHero);return true}
 if(mode==='arts4'){
  const h=artsHero;
  if(k.startsWith('learn4_')){
   const msg=study26(h,+k.slice(7));artsPanel(h);flash(msg);return true
  }
  return true
 }
 if(mode!=='team')return false;
 const h=+k.at(-1);
 if(k.startsWith('view'))teamPanel(h);
 if(k.startsWith('lead')){changeLead(h);teamPanel()}
 if(k.startsWith('swap')){
  const bench=joinedHeroes().find(i=>!state.party.includes(i));if(bench==null)return true;
  state.party[state.party.indexOf(h)]=bench;
  save();teamPanel(bench)
 }
 return true
}
$('partyBtn').onclick=()=>teamPanel();


function study26(h,id){
 const tier=id%4,known=state.arts4.known[h];
 if(!artsList4[id]||known.includes(id))return '已习得';
 if(tier&&!known.includes(id-1))return '先领悟上一阶';
 if(state.lv<artsLv4[tier])return artsLv4[tier]+' 级解锁';
 if(!inLab&&state.dust<artsCost4[tier])return '星砂不足 · 需 '+artsCost4[tier];
 if(!inLab)state.dust-=artsCost4[tier];
 known.push(id);save();return '领悟仙术 · '+artsList4[id].name
}
