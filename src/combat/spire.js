'use strict';
// 星阙是可暂停的九层远征。关卡保留出发队伍和体力比例，临时药品独立结算。
const starMobs19=[
 ['提灯兔',2,'携灯轻跃，替最虚弱的同伴疗伤。','月白灯'],
 ['风牙',1,'每两次出手时会让一名队员中毒。','疾风绕'],
 ['朱雀雏',3,'每三次出手掀起全体火雨。','炽羽'],
 ['镇钟傀',4,'开战自带厚盾。每三次行动重铸护盾。','震钟'],
 ['霜冠鹿',2,'发出冰息。每两次行动治疗仍在场的同伴。','雪落无声'],
 ['蚀月天虎',0,'每三次行动落下群雷。精力降到一半以下，身法与攻击提升。','黑夜行']
];
const stars19=[
 ['锋芒','全队攻击提高 20%。',2],['地脉','防御提高 28%。',8],['流云','身法提高 25%。',5],
 ['余烬','每次出手前回 5 神。',4],['雪衣','每战开场有 22% 精力的护盾。',1],['破晓','暴击率提高 28 个百分点。',7],
 ['灵泉','每人行动前回复 6% 精力。',6],['飞星','每人第一回合，造成伤害提高 75%。',12],['归元','击伤敌人时吸取 13% 伤害。',21],
 ['石心','所有队员精力上限提高 28%。',19],['先声','行动序首次提前 45%。',3],['薄暮','每战胜利多得 18 星铢。',15],
 ['双辉','攻击提高 14%，身法提高 12%。',11],['星火','对精力低于一半的敌人多造成 48% 伤害。',14],['凌虚','单体攻击伤害提高 27%。',10],
 ['磐石','受击伤害降低 15%。',22],['无涯','每战开始恢复 18 神。',16],['回梦','每战胜利后全队额外回复 16% 精力。',17]
];
const floors19=['云根','栖松','暮鼓','朝霞','过客','霜华','别月','临风','蚀夜'],ranks19=['问星','夺曜','逆命'];
const spire19=()=>state.starlit,climb19=()=>state.starlit.run,has19=i=>!!climb19()?.stars.includes(i);
const paths19=[['road','risk'],['altar','road'],['king'],['road','risk'],['dream','shop'],['king'],['road','risk'],['spring','shop'],['king']];
const pathInfo19={road:['巡星','迎战两至三名星灵，胜后领取一枚星印。'],risk:['摘宿','增加一名敌人，胜后额外获得星铢，星印四选一。'],king:['镇守','战胜守星者，继续向塔顶进发。'],altar:['古坛','点燃旧灯，选取一枚星印。'],shop:['星市','用本次星铢换取星印、丹药和补给。'],spring:['灵泉','恢复 50% 精力与全部神，补充两枚丹药。'],dream:['旧梦','一封来自未来的书信，付出代价或接受援助。']};
const skyModes19=['spire19','steps19','pick19','dream19','shop19','bestiary19','ended19','leave19','retry19','log19','detail19','info19'];
const inSky19=()=>skyModes19.includes(mode);
function init19(s){
 const a=s.starlit||{},num=(v,cap,base=0)=>Number.isInteger(v)?clamp(v,0,cap):base;
 const arr=(v,n)=>Array.isArray(v)?[...new Set(v.filter(i=>Number.isInteger(i)&&i>=0&&i<n))]:[];
 const d=s.starlit={run:null,record:[0,1,2].map(i=>num(a.record?.[i],9)),wins:[0,1,2].map(i=>num(a.wins?.[i],9999)),gallery:arr(a.gallery,18),bestiary:arr(a.bestiary,6),attempts:num(a.attempts,99999),high:num(a.high,999999)};
 const r=a.run;if(!r||!r.seed||r.floor>=9||!Number.isInteger(r.floor)||r.floor<0)return;
 const ids=arr(r.team,4);if(ids.length!==3)return;
 const health=ids.map((v,i)=>[0,1].map(j=>num(r.health?.[i]?.[j],1000,1000)));
 d.run={team:ids,seed:Math.max(1,num(r.seed,2147483646,1)),rank:num(r.rank,2),floor:num(r.floor,8),stars:arr(r.stars,18),health,
  gold:num(r.gold,10000),herb:num(r.herb,9),score:num(r.score,999999),grace:!!r.grace,
  pending:['pick','bonus','shop','dream','retry'].includes(r.pending)?r.pending:'',offered:arr(r.offered,18),bought:arr(r.bought,18),reroll:!!r.reroll,
  path:Array.isArray(r.path)?r.path.slice(0,9).filter(n=>Object.hasOwn(pathInfo19,n)):[],healed:!!r.healed}
}
function random19(r){
 r.seed=r.seed*48271%2147483647;return r.seed/2147483647
}
function makeOffer19(r,n,ignore=[]){
 const bag=stars19.map((v,i)=>i).filter(i=>!r.stars.includes(i)&&!ignore.includes(i)),a=[];
 while(a.length<n&&bag.length)a.push(bag.splice(Math.floor(random19(r)*bag.length),1)[0]);
 r.offered=a
}
function start19(rank,seed=1+Math.floor(Math.random()*2147483645)){
 const d=spire19();if(d.run||![0,1,2].includes(rank))return;
 const team=state.party.slice();
 if(team.length!==3)return flash('请先在队伍中选三名同伴');
 d.attempts++;
 d.run={team,seed,rank,floor:0,gold:48,stars:[],path:[],score:0,herb:3,health:team.map(()=>[1000,1000]),grace:true,
  pending:'pick',offered:[0,4,6],bought:[],healed:false,reroll:true};
 save();pick19()
}
function spireHome19(){
 if(climb19())return resume19();
 const d=spire19(),list=ranks19.map((v,i)=>'<button data-do="start19_'+i+'"><b>'+v+'</b><span>'+['寻路初体验','强敌与消耗','留给精修队伍'][i]+'</span><small>最佳 '+d.record[i]+' 层　登顶 '+d.wins[i]+' 次</small></button>').join('');
 modal('spire19','九重星阙','<div class="banner19"><p>“走到塔顶的人，能看到自己从未走过的那条路。”</p><span>星印 '+d.gallery.length+'/18　星灵 '+d.bestiary.length+'/6　最高 '+d.high+' 分</span></div><div class="ranks19">'+list+'</div><div class="lineup19">'+state.party.map(i=>'<span><img src="'+faces[i]+'">'+people[i]+'</span>').join('')+'</div><div class="actions">'+btn('info19','玩法')+btn('log19','星图册')+btn('team','调整队伍')+btn('close','返回')+'</div>')
}
function resume19(){
 const r=climb19();if(!r)return spireHome19();
 if(r.pending==='retry')return retry19();
 if(r.pending==='shop')return shop19();
 if(r.pending==='pick'||r.pending==='bonus')return pick19();
 if(r.pending==='dream')return dream19();
 steps19()
}
function skyStats19(r){
 return '<div class="lead14"><span>'+ranks19[r.rank]+'　·　'+r.score+' 分</span><span>星铢 '+r.gold+'　丹药 '+r.herb+'　续命 '+(r.grace?'壹':'无')+'</span></div>'
}
function sequence19(r,key){
 const n=r.floor,j=Math.floor(n/3);
 if(key==='king')return j===0?[3,0]:j===1?[4,1,0]:[5,2,1];
 const pool=[(r.seed+n)%3,(r.seed+1+2*n)%3,(r.seed+2+n)%3];
 return pool.slice(0,j?3:2).concat(key==='risk'?[j===2?4:3]:[])
}
function logo19(i){return '<i class="mob19 m19_'+i+'" style="background-position:'+i%3*50+'% '+(i>2?100:0)+'%"></i>'}
function mapLine19(r){
 return '<div class="trail19">'+floors19.map((v,i)=>'<div class="'+(i<r.floor?'done19':i===r.floor?'here19':'')+'"><i>'+(i<r.floor?'✓':(i+1)%3?'·':'✦')+'</i><small>'+v+'</small></div>').join('')+'</div>'
}
function preview19(r,key){
 if(['king','risk','road'].includes(key)){
  const seq=sequence19(r,key),m=seq.map(i=>starMobs19[i][0]);
  return '<div class="crew19">'+seq.map(logo19).join('')+'</div><small>'+m.join('　')+'</small>'
 }
 return '<div class="symbol19">'+({spring:'泉',altar:'灯',dream:'信',shop:'市'})[key]+'</div>'
}
function steps19(){
 const r=climb19();if(!r||r.pending)return resume19();
 const paths=paths19[r.floor],bar=r.team.map((id,i)=>'<div><img src="'+faces[id]+'"><span>'+people[id]+'　'+Math.ceil(r.health[i][0]/10)+'%<i><b style="width:'+r.health[i][0]/10+'%"></b></i><i><b style="width:'+r.health[i][1]/10+'%"></b></i></span></div>').join('');
 const gates=paths.map(key=>'<button data-do="step19_'+key+'"><strong>'+pathInfo19[key][0]+'</strong>'+preview19(r,key)+'<p>'+pathInfo19[key][1]+'</p></button>').join('');
 modal('steps19','第 '+(r.floor+1)+' 重　·　'+floors19[r.floor],skyStats19(r)+mapLine19(r)+'<div class="fork19">'+gates+'</div><div class="party19">'+bar+'</div><div class="actions">'+btn('log19','星印 '+r.stars.length)+btn('info19','玩法')+btn('leave19','放弃本次')+btn('close','暂离',true)+'</div>')
}
function chooseStep19(key){
 const r=climb19();if(!r||r.pending||!paths19[r.floor].includes(key)||mode!=='steps19')return;
 if(['king','risk','road'].includes(key)){
  const foes=sequence19(r,key);
  closePanel();beginFight({type:5,n:state.lv,size:foes.length,trial:true,stars19:key,creatures:foes});return
 }
 r.path.push(key);
 r.bought=[];r.healed=false;
 if(key==='shop'){r.pending='shop';makeOffer19(r,3)}
 if(key==='altar'){r.pending='pick';makeOffer19(r,3)}
 if(key==='dream')r.pending='dream';
 if(key==='spring'){rest19(500,1000);r.herb=Math.min(9,r.herb+2);return up19()}
 save();resume19()
}
function rest19(h,m){
 for(const p of climb19().health){p[0]=Math.min(1000,p[0]+h);p[1]=Math.min(1000,p[1]+m)}
}
function receive19(i){
 const r=climb19(),d=spire19();
 if(!stars19[i]||r.stars.includes(i))return;
 r.stars.push(i);if(!d.gallery.includes(i))d.gallery.push(i);chime()
}
function up19(){
 const d=spire19(),r=d.run,prior=d.record[r.rank];
 r.floor++;r.pending='';r.score+=50*(r.rank+1);r.offered=[];r.reroll=true;r.bought=[];r.healed=false;
 if(r.floor>prior){d.record[r.rank]=r.floor;state.dust+=5*(r.rank+1)}
 if(r.floor>=9||!Number.isInteger(r.floor)||r.floor<0)return end19(true);
 save();steps19()
}
function end19(win){
 const d=spire19(),r=d.run;if(!r)return;
 const floor=r.floor,bonus=win?(d.wins[r.rank]?45:155)*(r.rank+1):0;
 if(win){d.wins[r.rank]++;r.score+=500*(r.rank+1);state.dust+=bonus;stock().cash+=320*(r.rank+1)}
 d.high=Math.max(d.high,r.score);d.run=null;save();
 modal('ended19',win?'星河在手':'归来仍是少年','<div class="banner19"><p>'+ranks19[r.rank]+'　·　抵达 '+floor+' 层　·　'+r.score+' 分</p><span>'+r.path.map(v=>pathInfo19[v][0]).join('　›　')+'</span></div><p>'+(win?'登顶得 '+bonus+' 星砂、'+320*(r.rank+1)+' 铜钱。':'已记录到达的层数，星印收录保留。')+'</p><div class="actions">'+btn('close','回到旅途')+btn('log19','星图册')+btn('spire19','再赴星阙',true)+'</div>');
 if(win)chime()
}
