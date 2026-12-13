'use strict';
// 只在行动边界推进虚拟时钟，选招、看说明和切换演出速度都不消耗身法时间。
const living=u=>u.hp>0,period=u=>10000/u.spd/(u.status?.mud?.7:1)/(u.status?.spdUp?1.3:1),weakest=(units)=>units.slice().sort((u,v)=>u.hp/u.max-v.hp/v.max)[0];
const clean=u=>{for(let k of ['ice','stun','seal','poison','burn','mud'])delete u.status[k]};
const namesFx={burn:'灼烧',mud:'泥沼',poison:'毒',ice:'冰冻',stun:'眩晕',seal:'封',focus:'会心',taunt:'引敌',atkUp:'攻升',spdUp:'疾风'};
const normal=spell('普攻',-1,0,'攻击一名敌人，恢复 8 神',1);
const guard=spell('防御',4,0,'下次行动前减伤 85%，恢复 18 神',0,{target:'self',guard:true});
const pill=spell('凝露丹',2,0,'一名队友回复 90 精、24 神',0,{target:'friend',item:true,itemId:0,healAmt:90,manaAmt:24});
const battleItems4=()=>[
 pill,
 spell('金创药',1,0,'恢复一名队友 160 精',0,{target:'friend',item:true,itemId:1,healAmt:160}),
 spell('还神散',2,0,'恢复一名队友 65 神',0,{target:'friend',item:true,itemId:2,manaAmt:65}),
 spell('回春露',2,0,'全队恢复 95 精',0,{target:'team',item:true,itemId:3,healAmt:95}),
 spell('赤血丹',3,0,'一名队友攻击 +35%，持续 3 次行动',0,{target:'friend',item:true,itemId:4,buff:true,atkUp:3}),
 spell('磐石散',4,0,'一名队友获得 45% 最大生命护盾',0,{target:'friend',item:true,itemId:5,buff:true,shield:.45}),
 spell('疾风符',1,0,'一名队友身法 +30%，持续 3 次行动',0,{target:'friend',item:true,itemId:6,buff:true,spdUp:3}),
 spell('清心丸',2,0,'解除一名队友负面状态并回 40 精',0,{target:'friend',item:true,itemId:7,buff:true,clean:true,healAmt:40}),
 spell('雷火珠',0,0,'投掷单体造成雷系伤害，可破冰',.95,{target:'foe',item:true,itemId:8,flatDmg:75}),
 spell('风刃符',1,0,'投掷敌方全体造成风系伤害',.75,{target:'all',item:true,itemId:9,flatDmg:50}),
 spell('冰魄针',2,0,'投掷单体造成水系伤害并有几率冰冻',.85,{target:'foe',item:true,itemId:10,flatDmg:60,bad:'ice',chance:.65}),
 spell('烈焰镖',3,0,'投掷单体造成火系伤害，可燃毒',.95,{target:'foe',item:true,itemId:11,flatDmg:75}),
 ...bagItems.slice(12).map(it=>it.battle?spell(it.name,it.el,0,it.desc,0,{target:'friend',item:true,itemId:it.id,...it.battle}):null)
];
function beginFight(o){
 stop();syncParty();save();mode='fight';$('toast').hidden=true;
 const lineup=inLab&&o.trial?o.lineup:null;
 const boss=o.type===7,size=lineup?.length||o.size||(o.mirror?3:boss?5:1+(((o.id??0)+state.area*2)%[3,4,5,3,4,5,5][state.area]));
 const party14=o.pupils22?o.pupils22:o.stars19?climb19().team:o.outing14!=null?[o.outing14,...state.party.filter(id=>id!==o.outing14)].slice(0,3):o.guest!=null?[...state.party,o.guest].filter((id,i,a)=>a.indexOf(id)===i).slice(0,3):state.party;
 const allies=party14.map((id,i)=>{
  const v=totals(state.builds[id]);
  if(o.demo){v[0]=34;v[1]=11;v[2]=210;v[3]=60}
  const [hp,mp]=o.demo?[210,60]:vitals(id);
  return {id,i,name:people[id],el:affinity[id],hp,mp,max:v[2],cap:v[3],spd:speedOf(id),v,atk:v[0],def:v[1]}
 });
 const foes=Array.from({length:size},(_,i)=>{
  const config=lineup?.[i];
  const type=config?.type??(i?4+(o.type+i+o.n)%3:o.type),king=type===7,n=config?.level??Math.max(1,o.n-(i&&!o.trial?1:0));
  const max=king?Math.round(440+113*n+(o.trial||o.mirror?0:360)):Math.round((65+n*41+(type===6?16:0))*(i?.76:1)*(o.trial||o.mirror?1:1+.15*(n-1)));
  const hp=config?.stats[0]||max;
  return {i,id:i+4,type,king,n,foe:true,name:titles[type],hp,max:hp,
   el:config?.el>=0?config.el:king?0:i===3?1:[2,4,3][type-4],
   atk:config?.stats[1]||((king?27:11)+n*5),def:config?.stats[2]||n,
   spd:config?.stats[3]||([99,79,94,106][type-4]+n*2-i+(o.trial||o.mirror?0:3*(n-1)))}
 });
 if(inLab&&o.trial&&o.stats){
  const x=foes[0],[hp,atk,def,spd]=o.stats;
  if(hp)x.hp=x.max=hp;if(atk)x.atk=atk;if(def)x.def=def;if(spd)x.spd=spd;if(o.el>=0)x.el=o.el
 }
 if(o.fog){const x=foes[0];x.name='雾灵 · '+x.name;x.max=x.hp=Math.round(x.hp*1.25);x.spd+=10;x.el=1}
 if(o.ascend!=null){
  const x=foes[0],a=trainee(o.ascend);
  x.name=realms75[major9(a)+1]+' · 心魔';x.el=major9(a)%5;
  x.max=x.hp=Math.round(x.max*.72);x.shield=0
 }
 if(o.chapter9){foes[0].name=current9().title;if(o.el!=null)foes[0].el=o.el}
 const units=[...allies,...foes];
 for(const u of units)Object.assign(u,{next:period(u),turns:0,shield:0,status:{},block:false});
 if(!o.demo)for(const u of allies){
  const worn=state.builds[u.id];
  if(worn.includes(looseStart+5))u.next*=.75;
  if(worn.includes(looseStart+6))u.mp=Math.min(u.cap,u.mp+12);
  if(worn.includes(looseStart+15)&&weather8()===1)shield(u,.18);
  if(worn.includes(looseStart+7))u.shield=Math.ceil(u.max*.15)
 }
 if(o.ambush)for(const u of allies)u.next*=.38;
 battle={o,boss,allies,foes,units,now:0,round:0,clock:0,auto:o.demo?false:state.auto,speed:o.demo?1:state.speed,focus:foes[0],fx:null,pops:[],combo:0,wait:0,
  before:{hp:state.hp,mp:state.mp,herb:state.herb,items:[...ensureItems4()]},banner:boss?foes[0].name:null};
 begin10(battle);prepare13(battle);initDuel14(battle);initRaid16(battle);initStar19(battle);teaching22(battle);hud();nextTurn();note(220,1,.1);note(330,.5,.08,.12)
}
function forecast(b,n=8){
 const times=b.units.filter(u=>living(u)&&!u.crystal).map(u=>({u,d:u.next})),out=[];
 while(times.length&&out.length<n){
  times.sort((a,b)=>a.d-b.d||a.u.id-b.u.id);const p=times[0];out.push(p.u);p.d+=period(p.u)
 }
 return out
}
function pop(u,text,color,crit=false){
 battle.pops.push({u,text,color,crit,t:battle.clock,offset:battle.pops.filter(p=>p.u===u&&battle.clock-p.t<.75).length%4})
}
function nextTurn(){
 const b=battle;
 stageCheck10(b);if(!b.foes.some(living))return victory();
 if(!b.allies.some(living)||b.route13?.timeout)return retreat(true);
 if(!living(b.focus))b.focus=weakest(b.foes.filter(living));
 const u=b.actor=forecast(b,1)[0];b.now=u.next;u.block=false;u.turns++;if(u.pierce)u.pierce--;u.counter=false;b.round++;b.pending=null;b.wait=0;b.fx=null;
 if(u.lotus22){u.lotus22--;healUnit(u,u.max*.08)}if(u.spring13)healUnit(u,0,5);if(b.o.stars19&&!u.foe)healUnit(u,has19(6)?u.max*.06:0,has19(3)?5:0);
 const s=u.status;
 if(s.atkUp)s.atkUp--;if(s.spdUp)s.spdUp--;
 if(s.burn){const n=Math.ceil(u.max*(u.king?.025:.08));hurt10(u,n);s.burn--;pop(u,'灼 −'+n,'#ffb066')}
 if(s.poison){
  const amt=state.god&&!u.foe?0:Math.min(u.hp,Math.ceil(u.max*(u.king?.04:.09)));
  hurt10(u,amt);s.poison--;pop(u,'毒 −'+amt,'#a7ff69')
 }
 if(!u.hp||s.ice||s.stun){
  b.log=u.name+' · '+(!u.hp?'毒发倒下':s.ice?'冰冻 · 无法行动':'眩晕 · 无法行动');
  s.ice=s.stun=0;b.fx={s:{name:'停顿'},targets:[],time:0,len:.7,hit:2,skip:true,hits:0}
 }else b.log=u.name+' · '+(u.foe?intent(u).name:b.auto?'自动出招':s.seal?'封印中 · 可普攻、防御或服丹':'请选择招式');
 fightUI()
}
function intent(u,next=false){
 const turn=u.turns+(next?1:0);if(u.star19!=null&&!u.status.seal)return intent19(u,turn);if(u.sea16!=null&&!u.status.seal)return plans16(u,turn);
 if(battle.route13?.id===9&&turn%3===0&&!u.status.seal)return spell("沧海潮生",u.el,0,"",1.8,{target:"all",hits:3,heavy:true});
 const unique=bossIntent10(u,turn);if(unique&&(!u.status.seal||u.dragon))return unique;
 if(u.status.seal)return spell('扑击',-1,0,'',.78);
 if(turn%3===0)return spell(u.king?'玄霄震怒':'蓄力重击',u.el,0,'',u.king?1.14:1.85,{target:u.king?'all':'foe',hits:2,heavy:true});
 if(turn%2)return spell(['霜爪','藤击','飞扑','震雷'][u.type-4],u.el,0,'',1);
 return [spell('寒息',2,0,'',.84,{bad:'ice',chance:.6}),spell('毒藤',1,0,'',.7,{bad:'poison'}),spell('封羽',3,0,'',.94,{bad:'seal'}),spell('落雷劫',0,0,'',1.17,{bad:'stun'})][u.type-4]
}
function candidates(s,u=battle.actor){
 const b=battle,own=u.foe?b.foes:b.allies,other=u.foe?b.allies:b.foes;
 switch(s.target){
  case 'dead':return own.filter(x=>!x.hp);
  case 'team':return own.filter(living);
  case 'revive':return own;
  case 'friend':
   if(s.itemId>=12)return own.filter(x=>x.hp&&(s.buff||s.healAmt&&x.hp<x.max||s.manaAmt&&x.mp<x.cap||s.clean&&['poison','burn','ice','seal','mud','stun'].some(k=>x.status[k])));
   return own.filter(x=>x.hp&&(!s.item||s.buff||x.hp<x.max||x.mp<x.cap));
  case 'other':return own.filter(x=>x!==u&&x.hp);
  case 'self':return [u];
  default:return other.filter(living)
 }
}
function blocked(s,u=battle.actor){
 if(s.art22!=null&&u.rest22>=u.turns&&!debug75("allSkills"))return "调息";if(s.season14!=null&&(s.season14!==u.id||battle.arts14.includes(u.id)))return '已施展';
 if(s.duo!=null)return jointReason(s);
 if(s.item&&!itemCount4(s.itemId??0))return '已用完';
 if(s.ult&&!battle.o.demo&&!debug75('allSkills')&&state.lv<3)return '三级领悟';
 if(s.cost&&u.status.seal)return '被封印';
 if(s.cost&&!battle.o.demo&&!state.mana&&u.mp<s.cost)return '神不足';
 if(!candidates(s,u).length)return s.item?'已满':'无目标';
 return ''
}
function cast(s,target){
 const b=battle,u=b.actor;if(b.fx||!u.hp||blocked(s))return;
 const options=candidates(s),multi=['team','all','revive'].includes(s.target);
 if(!target&&['friend','dead','other'].includes(s.target)){
  b.pending=s;b.log=s.name+' · 点选队友施放，再点技能取消';fightUI();return
 }
 if(!target)target=s.target==='self'?u:b.focus;
 if(!multi&&!options.includes(target))return;
 if(b.o.lesson15)$('coach15').hidden=true;
 if(s.item)addItem4(s.itemId??0,-1);
 if(s.art22!=null)u.rest22=u.turns+1;if(s.season14!=null)b.arts14.push(u.id);
 if(s.duo!=null)jointPay10(s);else if(!u.foe&&!b.o.demo&&!state.mana)u.mp-=s.cost;
 const hit=s.ult?1.38:s.cost?.62:s.heavy?.78:.39;
 b.fx={s,targets:multi?options:[target],time:0,hit,len:hit+(s.hits-1)*.16+.58,hits:0};
 b.pending=null;b.combo=0;b.log=u.name+'　·　'+s.name;
 if(s.ult&&s.duo==null)[294,440,587,880,1175].forEach((n,j)=>note(n,.92,.06,j*.12/b.speed));
 else note(370,.32,.05);
 fightUI()
}
function shield(u,v){u.shield=Math.min(u.max,u.shield+Math.ceil(u.max*v*(u.foe?1:1+trainee(u.id).veins[5]*.05)))}
function healUnit(u,h,m=0){
 const hp=u.hp,mp=u.mp;u.hp=Math.min(u.max,u.hp+Math.round(h*(u.foe?1:1+trainee(u.id).veins[0]*.05)));u.mp=Math.min(u.cap,u.mp+m);
 if(u.hp>hp)pop(u,'+'+(u.hp-hp),'#91ffd0');
 if(u.mp>mp)pop(u,'神 +'+(u.mp-mp),'#9feeff')
}
function impact(f){
 const b=battle,u=b.actor,s=f.s,first=!f.hits,last=++f.hits===s.hits;
 if(first){
  if(!u.foe&&(s===normal||s.guard))u.mp=Math.min(u.cap,u.mp+(s.guard?18:8));
  if(s.guard)u.block=true;if(s.counter)u.counter=true;
  if(s.taunt)u.status.taunt=s.taunt+1;
  if(s.selfShield)shield(u,s.selfShield);
  if(s.teamShield)b.allies.filter(living).forEach(x=>shield(x,s.teamShield));
  if(s.drain)healUnit(u,s.drain*u.max)
 }
 for(const x of f.targets){
  if(!s.power){
   if(!x.hp){x.next=b.now+period(x);x.status={}}
   if(s.clean)clean(x);
   if(s.healAmt||s.manaAmt)healUnit(x,s.healAmt||0,s.manaAmt||0);
   if(s.atkUp){x.status.atkUp=s.atkUp;pop(x,'攻 +35%','#ff9a76')}
   const wine=(s.itemId===22||s.itemId===33)&&!x.foe&&state.builds[x.id][0]===looseStart+12;
   if(s.spdUp||wine){x.status.spdUp=wine?Math.max(2,x.status.spdUp||0):s.spdUp;pop(x,'速 +30%','#8fffe0')}
   if(s.heal||s.mana)healUnit(x,(s.heal||0)*x.max,s.mana||0);
   if(s.shield){shield(x,s.shield);pop(x,'盾 '+x.shield,'#ffe295')}
   if(s.haste&&x!==u){x.next=Math.max(b.now+.01,x.next-.45*period(x));x.status.focus=2;pop(x,'乘风','#7fffe0')}
   continue
  }
  if(!x.hp)continue;
  if(!x.foe&&(state.god||Math.random()*100<x.v[7])){pop(x,state.god?'无敌':'闪避','#fff');continue}
  if(x.dragon&&b.drake.phase===1&&b.foes.some(v=>v.crystal&&v.hp)){if(first)pop(x,'冰障','#9bdcff');continue}
  if(first&&s.duo===0)x.status.ice=1;
  if(first&&!u.foe)chain10(u,x,s);
  if(!x.hp)continue;
  if(first&&s.breakShield)x.shield=0;if(first&&s.pierce)x.pierce=2;
  const mult=factor(s.el,x.el),crit=Math.random()*100<((u.foe?4:u.v[5])+(s.crit||0)+(u.status.focus?25:0));
  const scale=u.foe||s.el<0?1:1+u.v[8+s.el]/100;
  // 冰与毒提供一次跨角色追击窗口。消耗对应状态换取爆发。
  const link=!u.foe&&first&&(s.el===0&&x.status.ice?'破冰':s.el===3&&x.status.poison?'燃毒':'');
  if(link)x.status[link==='破冰'?'ice':'poison']=0;
  const weapon=u.foe?-1:state.builds[u.id][0]-looseStart;
  const edge=weapon===10&&(b.o.fog&&x===b.foes[0]||b.o.mirror)?1.35:weapon===13&&u.hp*2<u.max?1.25:1;
  const raw=edge*(weather8()===3&&s.el===0?1.35:weather8()===1&&s.el===2?1.15:weather8()===2&&s.el===2?1.1:weather8()===2&&s.el===3?.9:1)*(link?1.65:1)*(u.status.atkUp?1.35:1)*(Math.max(3,u.atk-x.def*(x.pierce?.45:1))*s.power+(s.flatDmg||0))*mult*scale*(crit?1.6:1)*(x.block?.15:1)*(s.execute&&x.hp*2<=x.max?2:1);
  const damage=Math.round(damage13(b,u,x,f,dragonDamage10(x,s,Math.max(1,Math.round(raw/s.hits))))),absorb=Math.min(damage,x.shield),taken=Math.min(x.hp,damage-absorb);
  x.shield-=absorb;hurt10(x,taken);
  if(!u.foe){b.combo++;const n=Math.round(taken*u.v[6]/100);if(n)u.hp=Math.min(u.max,u.hp+n)}
  pop(x,(link?link+' ':crit?'暴击 ':!first?'':mult>1?'克制 ':mult<1?'抵抗 ':'')+(taken?'−'+taken:'格挡'),crit?'#ffe27d':link?'#ffd166':mult>1?'#ffe9a8':x.foe?'#fff9d9':'#ffab93',crit||mult>1||!!link);
  x.hurt=b.clock;b.shake=b.clock;
  if(!x.foe&&x.counter&&x.hp&&(taken||absorb)&&last){let d=Math.min(u.hp,Math.ceil(x.atk*.85));hurt10(u,d);pop(u,'反击 −'+d,'#ffda7a')}
  if(!x.hp){x.status={};x.shield=0;continue}
  if(last){
   if(s.delay)x.next+=s.delay*period(x);
   if(s.bad&&Math.random()<Math.min(1,(s.chance??1)+(u.foe?0:trainee(u.id).veins[5]*.05))*(x.king&&s.bad!=='poison'?.45:1)){
    x.status[s.bad]={poison:3,seal:2,ice:1,stun:1}[s.bad]
   }
  }
 }
 if(last&&u.foe&&u.star19==null&&u.type===5&&u.turns%2===0)shield(u,.18);
 if(s.power){rushSound(true);note(s.ult?90:140,.4,.1)}else note(660,.42);
 fightUI()
}
function autoMove(){
 const b=battle,u=b.actor;
 if(u.foe){
  const mark=b.allies.filter(living),target=mark.find(x=>x.status.taunt)||mark[Math.floor(Math.random()*mark.length)];
  return cast(intent(u),target)
 }
 const pool=b.foes.filter(living),own=b.allies.filter(living),low=weakest(own),book=page9(u.id),dead=b.allies.find(x=>!x.hp);
 if(aiHeart22(u,book,low))return;if(ai14(b,u,low))return;
 const available=book.filter(s=>!blocked(s));
 if(dead){const revive=available.find(s=>s.target==='revive'||s.target==='dead');if(revive)return cast(revive,dead)}
 if(low.hp<low.max*.57){
  const heal=available.filter(s=>s.heal).sort((a,b)=>b.heal-a.heal)[0];if(heal)return cast(heal,low)
 }
 if(auto10(b,u,book,low))return;
 if(low.hp<low.max*.22&&!blocked(pill))return cast(pill,low);
 if(low.hp<low.max*.48&&!low.shield){
  const cover=available.find(s=>s.shield&&['team','friend'].includes(s.target));if(cover)return cast(cover,low)
 }
 let best={s:normal,x:weakest(pool),score:0};
 for(const s of [normal,...book]){
  if(!s.power||blocked(s))continue;
  for(const x of pool){
   const score=(s.target==='all'?pool:[x]).reduce((sum,v)=>{
    let d=damage13(b,u,v,{s,hits:0},s.power*u.atk*factor(s.el,v.el))*(s.execute&&v.hp*2<=v.max?2:1);
    return sum+Math.min(v.hp,d)+(d>=v.hp?10:0)+(s.bad&&!v.status[s.bad]?7:0)
   },0)-s.cost*.35;
   if(score>best.score)best={s,x,score}
  }
 }
 b.focus=best.x;cast(best.s,best.x)
}
function battleTick(dt){
 const b=battle;if(!b||b.guide||b.list10)return;
 if(b.interlude){b.interlude.left-=dt;if(b.interlude.left<=0){b.interlude=null;fightUI()}return}
 const d=dt*b.speed;b.clock+=d;b.pops=b.pops.filter(p=>b.clock-p.t<.83);
 const f=b.fx,u=b.actor;
 if(!f){if((u.foe||b.auto)&&(b.wait+=d)>.37)autoMove();return}
 f.time+=d;
 if(!f.skip){
  if(!f.rush&&f.time>=f.hit-.2){spellSound12(f.s);rushSound();f.rush=true}
  while(f.hits<f.s.hits&&f.time>=f.hit+f.hits*.16)impact(f)
 }
 if(f.time<f.len)return;
 dragonAfter10(b,u,f);assist11(b,u,f);after13(b,u,f);seasonTurn14(b,u,f);wake16(b,u,f);turn19(b,u,f);afterArt22(b,u,f);
 for(const k of ['focus','seal','taunt'])if(u.status[k])u.status[k]--;
 u.next=b.now+actionDelay13(b,u,f)*(u.advance22?.75:1);delete u.advance22;if(u.status.mud)u.status.mud--;nextTurn()
}

