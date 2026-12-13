'use strict';
// 编队两两积累默契，三人技取三对中最低值。灵力沿用原有“神”。
const pairs10=[[0,1],[0,2],[0,3],[1,2],[1,3],[2,3]];
const resonance=()=>state.union;
function init10(s){
 const a=s.union||{};
 s.union={bond:pairs10.map(([x,y],i)=>Math.min(99,lifeNum(a.bond?.[i],Math.min(10,Math.floor(s.life.fights/3))))),
  victories:lifeNum(a.victories),scale:lifeNum(a.scale),horn:lifeNum(a.horn),grade:['S','A','B','C'].includes(a.grade)?a.grade:'',uses:surveyed(a.uses,7),chain:surveyed(a.chain,6)}
}
const unitsFor10=(s,b=battle)=>s.party.map(h=>b.allies.find(u=>u.id===h));
const bond10=ids=>Math.min(...pairs10.map(([x,y],i)=>ids.includes(x)&&ids.includes(y)?Math.min(99,resonance().bond[i]+(!x&&y===1?tale().bond:0)):100));
const joint10=[
 ['冰火九重天',[2,3],3,18,3,4,4.2,'冰封全场，继而引爆烈焰',{bad:'ice'}],
 ['万剑归宗',[0,2],2,17,1,8,5.4,'八重剑雨，先击穿护盾',{breakShield:true}],
 ['九霄神雷',[0,3],4,19,0,5,5.1,'五道雷霆，震晕主敌',{bad:'stun',target:'foe'}],
 ['星河落九天',[1,2],3,18,4,5,4.3,'星辰坠地，群体破甲',{pierce:true}],
 ['青莲渡世',[0,1],2,20,2,1,0,'全员复苏，回复八成精并净化',{target:'revive',clean:true,heal:.8,shield:.2}],
 ['风雷天动',[1,3],4,19,1,5,4.6,'风雷交织，全体推迟半次行动',{delay:.5}],
 ['五灵镇魔阵',[0,1,2],5,22,4,5,6.6,'三人布阵，群体封印两次',{bad:'seal',teamShield:.2}]
].map(([name,party,need,cost,el,hits,power,desc,more],id)=>spell(name,el,cost,desc,power,{ult:true,duo:id,party,need,hits,icon:[13,5,17,16,11,15,19][id],target:'all',...more}));
function activeJoint10(s,b=battle){
 return s.duo===6?{...s,party:b.allies.map(x=>x.id)}:s
}
function jointReason(s,b=battle){
 if(!s.party.includes(b.actor.id))return '等待同伴回合';
 const group=unitsFor10(s,b);
 if(group.some(x=>!x))return '同伴未出战';
 if(!b.o.rehearse&&!debug75('allSkills')&&bond10(s.party)<s.need)return '好感不足';
 if(group.some(x=>!living(x)))return '同伴倒下';
 if(group.some(x=>x.status.seal||x.status.stun||x.status.ice))return '同伴受制';
 if(b.used10.includes(s.duo)&&!debug75('instant'))return '本场已用';
 if(!b.o.rehearse&&!state.mana&&group.some(x=>x.mp<s.cost))return '神不足';
 if(!onDuty(b)&&!b.auto)return '等待行动';
 return ''
}
function jointPay10(s){
 const b=battle;
 for(const p of unitsFor10(s)){
  if(!b.o.rehearse&&!state.mana)p.mp-=s.cost;
  if(p!==b.actor)p.next+=period(p)*.25
 }
 b.used10.push(s.duo);b.stats.joints++;b.list10=false;b.pending=null;
 const steps=[[0,7,10,15,19],[0,5,7,12,17],[0,3,7,10,15],[12,10,7,5,3],[0,4,7,11,14],[0,2,7,9,12],[0,7,12,16,19]][s.duo];
 steps.forEach((n,i)=>note(261.63*2**(n/12),.9,.056,i*.14/b.speed))
}
function useJoint10(i){
 if(!battle||!onDuty(battle)||battle.guide||battle.interlude||!joint10[i])return;
 const s=activeJoint10(joint10[i]);
 if(!jointReason(s))cast(s)
}
function record10(b){
 benefit11();
 const a=resonance();
 for(const [i,[x,y]] of pairs10.entries())if(state.party.includes(x)&&state.party.includes(y))a.bond[i]=Math.min(99,a.bond[i]+1);
 a.uses=[...new Set([...a.uses,...b.used10])];a.chain=[...new Set([...a.chain,...b.chains10])]
}
const chains10=[
 [2,0,'感电','向其他敌人传导雷伤'],[2,5,'冻结','冰术接水，跳过一次行动'],[3,1,'扩散','烈火蔓延，灼伤其他敌人'],[4,3,'熔岩','目标每次行动灼烧，持续三次'],[2,4,'泥沼','身法降低三成，持续两次行动'],[1,0,'雷暴','追加三次雷击']
];
function element10(s){return s.bad==='ice'&&s.el===2?5:s.el}
function chainId10(x,s){
 if(!s.power||!x.foe||s.el<0)return -1;
 const e=element10(s);
 return chains10.findIndex(([a,b])=>a===x.mark10&&b===e||b===x.mark10&&a===e)
}
function chain10(u,x,s){
 if(!x.foe||s.el<0||!s.power||x.crystal)return;
 const b=battle,id=chainId10(x,s);
 x.mark10=id<0?element10(s):undefined;
 if(id<0)return;
 b.chains10.push(id);b.stats.links++;
 const name=chains10[id][2];pop(x,name,'#9cfff0',true);
 b.trails10.push({x,id,at:b.clock});
 if(id===1)x.status.ice=1;
 if(id===3)x.status.burn=3;
 if(id===4){if(!x.status.mud)x.next=b.now+(x.next-b.now)/.7;x.status.mud=2}
 if(id===5)for(let i=0;i<3&&x.hp;i++)extra10(x,u.atk*.33,'雷');
 if(id===0||id===2)for(const v of b.foes.filter(living))if(v!==x){
  extra10(v,u.atk*(id===0?.68:.42),id===0?'电':'炎');
  if(id===2&&v.hp)v.status.burn=Math.max(1,v.status.burn||0)
 }
}
function extra10(x,n,label){
 const amt=Math.max(1,Math.round(n)),absorb=Math.min(amt,x.shield);x.shield-=absorb;
 const taken=Math.min(amt-absorb,x.hp);hurt10(x,taken);battle.combo++;
 pop(x,label+' −'+taken,'#ffd987');x.hurt=battle.clock
}
function begin10(b){
 Object.assign(b,{stats:{links:0,joints:0,breaks:0,outs:0,damage:0},chains10:[],trails10:[],used10:[],list10:false});
 if(b.o.dragon)spawnDragon10(b);
 if(b.o.rehearse){for(const a of b.allies){a.mp=a.cap=Math.max(70,a.cap);a.hp=a.max=Math.max(220,a.max);a.atk=Math.max(46,a.atk);a.def=Math.max(10,a.def)}}
 const x=b.foes[0];
 if(!b.o.dragon&&!b.o.demo&&!b.o.trial&&!b.o.mirror){
  const id=b.o.chapter9?current9()?.title:b.o.type===7?(state.area===6?'双龙镇守':'玄霄麟'):'';
  if(id&&bossCards10[id]){x.trait=id;x.name=id;x.badge=bossCards10[id][0];x.skill=bossCards10[id][1]}
 }
}
function hurt10(x,amt){
 if(!x.hp||amt<=0)return;
 const b=battle;
 if(x.dragon){
  const z=b.drake;
  if(z.phase===1&&b.foes.some(x=>x.crystal&&x.hp))return;
  const floor=Math.round(x.max*[.7,.4,.15,0][z.phase]);
  amt=Math.min(amt,Math.max(0,x.hp-floor));
  
 }
 x.hp=Math.max(0,x.hp-amt);
 if(x.foe)b.stats.damage+=amt;
 if(!x.hp){
  if(!x.foe)b.stats.outs++;
  x.status={};x.shield=0;
  if(x.crystal&&!b.foes.some(a=>a.crystal&&a.hp)){
   const d=b.foes[0];d.shield=0;b.focus=d;pop(d,'冰障破碎','#9bf9ff',true)
  }
 }
}
function grade10(b){
 const s=b.stats,points=88+Math.min(12,s.links*4+s.joints*5+s.breaks*6)-(s.outs*10)-Math.max(0,b.round-(b.o.dragon?44:20));
 return points>=95?'S':points>=80?'A':points>=60?'B':'C'
}
function summary10(b){
 const s=b.stats;return salute12(b)+'<div class="grade10"><strong>'+grade10(b)+'</strong><span>'+b.round+' 手　·　伤害 '+s.damage+'<small>连锁 '+s.links+'　合击 '+s.joints+'　打断 '+s.breaks+'　倒下 '+s.outs+'</small></span></div>'
}

