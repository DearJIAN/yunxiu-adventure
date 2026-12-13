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
const glyph=i=>i>=24&&i<36?artIcon22(i):'<i class="glyph" style="background-position:'+i%6*20+'% '+(Math.floor(i/6)*100/3)+'%"></i>';
function rememberLead(){state.loss[state.hero]=[hpMax()-state.hp,mpMax()-state.mp]}
function vitals(h){
 const v=totals(state.builds[h]),d=state.loss[h];
 return [clamp(v[2]-d[0],1,v[2]),clamp(v[3]-d[1],0,v[3])]
}
const speedOf=h=>swift[h]+totals(state.builds[h])[4]-100+state.lv+trainee(h).veins[4]*4;
function teamPanel(h=state.hero){
 rememberLead();syncParty();
 const joined=joinedHeroes();if(!joined.includes(h))h=state.hero;
 const bench=joined.filter(i=>!state.party.includes(i)),active=state.party.includes(h);
 const row=joined.map(i=>{
  const [hp,mp]=vitals(i),v=totals(state.builds[i]);
  return '<button data-do="view'+i+'" class="'+(i===h?'chosen':'')+'"><img src="'+faces[i]+'"><span>'+people[i]+' · '+roles[i]+' '+elText(affinity[i])+'<small>精 '+hp+'/'+v[2]+'　神 '+mp+'/'+v[3]+'　身法 '+speedOf(i)+'</small></span><em>'+(i===state.hero?'领队':state.party.includes(i)?'出战':'候补')+'</em></button>'
 }).join('');
 const spells=page9(h).map(s=>'<div>'+glyph(s.icon)+'<div>'+elText(s.el)+' '+s.name+'　<small>'+(s.ult?'三级绝技 · ':'')+s.cost+' 神</small><small>'+s.desc+'</small></div></div>').join('');
 modal('team','同行 · 队伍与仙术','<div class="teamLayout"><section>'+row+'</section><section>'+spells+'</section></div><p>'+(bench.length?'选择候补替换队友':'同行伙伴随主线相遇')+'　·　五灵相克 '+circleText+'</p><p class="sub">'+(state.lv<3?'三级解锁绝技 · ':'')+(gateOpen('manuals')?'十二心诀已领悟 '+learned22().open.length+' / 12 · ':'')+'试玩提供无限神和四人绝技，结束后恢复原状态。</p><div class="actions">'+(h===state.hero?'':btn('lead'+h,'设为领队'))+(active&&h!==state.hero&&bench.length?btn('swap'+h,'换入'+people[bench[0]]):!active?state.party.slice(1).map(i=>btn('swap'+i,'替换'+people[i])).join(''):'')+btn('study22_'+h*3,'十二心诀')+btn('jointBook10','合击谱')+btn('grow9','修行')+btn('showcase','三打五试玩 · 全绝技',true)+btn('close','返回探索')+'</div>')
}
function partyAction(k){
 if(k==='showcase'&&mode==='team'){closePanel();beginFight({demo:true,trial:true,n:3,type:7,size:5});return true}
 if(k==='team'){teamPanel();return true}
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

