'use strict';
// 固定原版编号。每一行对应一套，按武器、衣、佩、冠、履、披风排序。
const sets=[
 ['青竹',0,1,'#60ce96',[0,1,2,10,13,16]],
 ['流泉',2,2,'#57acff',[3,4,5,11,14,17]],
 ['栖霞',3,3,'#fc5744',[6,7,null,12,15,18]],
 ['月魄',4,0,'#c18aff',[8,null,9]],
 ['白鹭',0,0,'#b6d5d6'],['寒山',0,4,'#8896b1'],
 ['松风',1,1,'#a3cc52'],['绛雪',1,3,'#fa789c'],['碧海',1,2,'#37ddce'],
 ['惊蛰',2,4,'#deb156'],['飞霜',2,0,'#bcc5ff'],['扶桑',3,1,'#dc9545'],
 ['踏歌',3,2,'#5394e2'],['沉沙',4,4,'#dc8052'],['焚心',4,3,'#ff6633'],
 ['听雨',4,1,'#4de0aa'],['九曜',5,0,'#ffda66'],['应龙',5,2,'#637bff'],
 ['朱雀',5,3,'#ff3457'],['昆仑',5,4,'#dd74fc']
];
const ranks=['白','绿','蓝','紫','橙','红'],inks=['#edeade','#7be8a6','#81c7ff','#d7a1ff','#ffba63','#ff8080'];
const disciplines=['雷','风','水','火','土'];
const arts=[
 ['流风诀','对单体造成 200% 攻击伤害',2,'#88fff3'],
 ['花间露','造成 150% 伤害，回复 16% 精',1.5,'#ffadda'],
 ['霜河引','造成 165% 伤害，自身获得护盾',1.65,'#9ecaff'],
 ['烬羽斩','造成 170% 伤害，暴击率增加 40%',1.7,'#ff8766']
];
const marks=['攻击','防御','精上限','神上限','移速','暴击','吸血','闪避',...disciplines.map(n=>n+'伤')];
const unit=k=>k>=4?'%':'',statText=(k,v)=>marks[k]+' +'+v+unit(k);
const relic=[],suits=[];
sets.forEach(([name,q,el,color,old=[]],s)=>{
 const ids=Array.from({length:6},(_,j)=>{
  let id=old[j];
  if(id==null){
   id=gear.length;
   gear.push([name+['剑','袍','佩','冠','靴','氅'][j],j,[[2,5,8,12,18,22],[1,2,4,7,9,11],[8,16,27,39,60,78],[5,10,16,22,32,40],[3,6,10,15,21,26],[1,2,3,4,6,8]][j][q]+s%3])
  }
  let type=s<4?Math.min(s,2):(s+el)%3;
  if(s===3&&j===0)type=3;
  let fx=[[5+(j+s)%3,1+Math.floor(q/2)]];
  if(q>0)fx.push([8+el,1+Math.floor((q+j%2)/2)]);
  if(q>=4)fx.push([5+(j+s+1)%3,1]);
  relic[id]={s,q,el,color,fx,type,turn:id<19?0:([145,205,6,273,164,225,83,342,176,42,233,30,212,20,8,150,45,226,350,286][s]-[[81,198,9,266],[126,212,5],[100,23,275],[105,207,7],[113,208,7],[116,213,4]][j][type])};
  return id
 });
 suits.push({name,q,el,color,ids,perks:[[2,[0,1,2,3,0][el],[2,2,12,6,2][el]+q],[4,5+s%3,3+q],[6,8+el,5+q*2]]})
});
const up=i=>state.forge[i]||0,stage=i=>Math.floor(up(i)/5),quality=i=>inks[relic[i].q];
const upCost=i=>2+up(i)+relic[i].q,price=i=>[6,10,16,24,36,50][relic[i].q];
const value=(i,n=up(i))=>gear[i][2]+Math.round(n*[1,1,3,1.6,1,1][gear[i][1]]+n*gear[i][2]*.025);
function counts(ids){let a=sets.map(()=>0);ids.forEach(i=>a[relic[i].s]++);return a}
function totals(ids=state.wear){
 const v=[21+(state.lv-1)*5+boost(0),4+(state.lv-1)*2+boost(1),120+(state.lv-1)*24+boost(2),42+(state.lv-1)*6+boost(3),100,3,0,0,0,0,0,0,0];
 augment9(v,ids);
 for(const i of ids){
  let j=gear[i][1];v[j===5?1:j]+=value(i);
  for(let [k,a] of relic[i].fx)v[k]+=a
 }
 counts(ids).forEach((n,s)=>{for(let [min,k,a] of suits[s].perks)if(n>=min)v[k]+=a});
 apply11(ids,v);v[7]=Math.min(45,v[7]);return v
}
function equipChange(fn){
 let h=hpMax()-state.hp,m=mpMax()-state.mp;
 fn();state.hp=Math.max(1,hpMax()-h);state.mp=Math.max(0,mpMax()-m);
 save();hud();chime()
}
function pay(n){if(inLab)return true;if(state.dust<n){flash('星砂不足 · 可在行囊挑战镜像');return false}state.dust-=n;return true}
function craft(i){
 if(!state.owned.includes(i)&&pay(price(i))){gainGear(i);save();chime();bag(tab,i);flash('打造完成 · '+gear[i][0])}
}
function temper(i){
 if(state.owned.includes(i)&&up(i)<15&&pay(upCost(i))){
  equipChange(()=>state.forge[i]=up(i)+1);bag(tab,i);
  if(up(i)%5===0)flash(gear[i][0]+' +'+up(i)+' · '+['','凝光','流萤','星辉'][stage(i)]+'已开启')
 }
}
function prepareParty(s){
 prepareWorld(s);
 let mix=s.hero===1;
 s.hero=Number.isInteger(s.hero)&&people[s.hero]?s.hero:0;s.heading??=3;
 const starter=[...suits[6].ids,...suits[7].ids];
 s.owned=[...new Set([...baseWear,...starter,...s.owned])].filter(i=>Number.isInteger(i)&&!!gear[i]);
 levels.forEach((l,j)=>l.things.forEach(o=>{let i=extraDrops[o.n];if(o.type===8&&s.done[j].includes(o.id)&&i&&!s.owned.includes(i))s.owned.push(i)}));
 const old=s.builds||[mix?s.other:s.wear,mix?s.wear:s.other,suits[6].ids,suits[7].ids];
 s.builds=people.map((_,n)=>baseWear.map((def,j)=>{
  const id=old[n]?.[j];return Number.isInteger(id)&&s.owned.includes(id)&&gear[id][1]===j?id:def
 }));
 s.wear=s.builds[s.hero];delete s.other;
 s.plus??=[0,0,0,0];s.pace??=100;s.forge??={};s.dust??=160;s.version=25;initLife(s);init75(s);initStory8(s);initGrowth9(s);initBook9(s);init10(s);init11(s);init13(s);init14(s);init16(s);init17(s);init18(s);init19(s);init20(s);init21(s);init22(s);init23(s);init25(s);initProgress(s);
 s.party=[...new Set([s.hero,...(Array.isArray(s.party)?s.party:[]),0,1,2,3])].filter(h=>Number.isInteger(h)&&people[h]).slice(0,3);
 s.loss=people.map((_,i)=>[0,1].map(j=>Number.isSafeInteger(s.loss?.[i]?.[j])?clamp(s.loss[i][j],0,1e7):0));
 s.speed=[1,2,4].includes(s.speed)?s.speed:1;
 s.auto=s.auto===true;
 return s
}
function mirror(){
 closePanel();let type=4+Math.min(3,Math.floor(state.lv/2));
 beginFight({type,n:state.lv,mirror:true})
}
