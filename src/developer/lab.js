'use strict';

const trialLimit = 5;
const placedLimit = 24;
const defaultTrial = [
 {type:4,level:3},{type:5,level:3}
];
const labInteger = (value, min, max, fallback = min) =>
 Number.isInteger(value) ? clamp(value, min, max) : fallback;

function labFoe(data = {}) {
 return {
  type:labInteger(data?.type,4,7),
  level:labInteger(data?.level,1,99,3),
  el:labInteger(data?.el,-1,4),
  stats:[0,1,2,3].map(i=>labInteger(data?.stats?.[i],0,999999))
 }
}

function initLabTools(data, workshopState) {
 const lineup = Array.isArray(data.lineup) && data.lineup.length ? data.lineup : defaultTrial;
 workshopState.lineup = lineup.slice(0,trialLimit).map(labFoe);
 workshopState.placed = (Array.isArray(data.placed) ? data.placed : [])
  .filter(mob=>Number.isInteger(mob?.area)&&!!levels[mob.area]&&
   [4,5,6].includes(mob.type)&&Number.isFinite(mob.x)&&Number.isFinite(mob.y))
  .slice(0,placedLimit)
  .map(mob=>({...labFoe(mob),area:mob.area,x:clamp(mob.x,0,1536),y:clamp(mob.y,0,1024)}));
}

function trialPanel() {
 const {lineup,placed}=workshop();
 const areaCount=placed.filter(mob=>mob.area===state.area).length;
 const rows=lineup.map((mob,i)=>`<fieldset class="labFoe"><legend>敌方 ${i+1}</legend>
  ${row75(pick75('type'+i,'怪物',titles.slice(4,8),mob.type-4),
   field75('level'+i,'等级',mob.level,99,1),
   pick75('el'+i,'灵属',['默认',...disciplines],mob.el+1),
   (lineup.length>1?btn('foeRemove'+i,'移除敌人'):''))}
  <details${mob.stats.some(Boolean)?' open':''}><summary>自定属性</summary>
  ${row75(...['精','攻击','防御','身法'].map((name,j)=>field75('foe'+i+'_'+j,name,mob.stats[j])))}</details>
 </fieldset>`).join('');
 return `<div class="actions"><button class="primary" type="submit">开始试战</button>${btn('hall10','玄霜蛟龙')}${btn('jointBook10','合击谱')}</div>
  <h4>试战编队 · ${lineup.length} / ${trialLimit}</h4>
  <p class="sub">逐只设置怪物、等级与属性。属性为 0 时，使用该怪物的等级默认值。</p>
  ${rows}<div class="actions">${lineup.length<trialLimit?btn('foeAdd','添加敌人'):''}${btn('foeReset','恢复默认编队')}</div>
  <div class="labCheats">${flag75('allSkills','全技能')}${flag75('instant','无冷却')}${flag75('mana','无限神')}${flag75('god','无敌')}</div>
  <p class="sub">试战结束后恢复战前的精、神与丹药。试战不更新普通进度。</p>
  <h4>场景放置 · ${names[state.area]} · ${areaCount} 只</h4>
  ${row75(pick75('placeType','小怪',titles.slice(4,7),0),
   field75('placeLevel','小怪等级',state.lv,99,1),btn('placeFoe','在附近道路放置'),
   areaCount?btn('clearPlaced','清除本场景测试怪'):'')}
  <p class="sub">放置的测试怪原地待命。回到地图后点击怪物或靠近按空格即可开战。</p>`;
}

function readTrialLineup() {
 return workshop().lineup.map((_,i)=>labFoe({
  type:val75('type'+i)+4,level:$('wlevel'+i).valueAsNumber,el:val75('el'+i)-1,
  stats:[0,1,2,3].map(j=>$('wfoe'+i+'_'+j).valueAsNumber)
 }))
}

function startLabTrial() {
 const lineup=workshop().lineup=readTrialLineup();
 const first=lineup[0];
 closePanel();
 beginFight({type:first.type,n:first.level,size:lineup.length,trial:true,lineup})
}

function labMapObjects() {
 if(!inLab)return [];
 return workshop().placed.flatMap((mob,i)=>mob.area===state.area ?
  [{...mob,id:-5000-i,n:mob.level,labPlaced:true}] : []);
}

function trialAction(key) {
 const w=workshop();
 if(key==='foeAdd'&&w.lineup.length<trialLimit){
  w.lineup=readTrialLineup();
  w.lineup.push(labFoe({level:state.lv}))
 }else if(/^foeRemove[0-4]$/.test(key)&&w.lineup.length>1){
  w.lineup=readTrialLineup();
  w.lineup.splice(+key.at(-1),1)
 }else if(key==='foeReset'){
  w.lineup=defaultTrial.map(labFoe)
 }else if(key==='placeFoe'){
  const level=$('wplaceLevel');
  if(!level.reportValidity())return true;
  if(street()){flash('请先前往野外，再放置测试怪');return true}
  if(w.placed.length>=placedLimit){flash('已达到测试档放置上限');return true}
  const occupied=objects();
  const spot=Array.from({length:16},(_,i)=>{
   const angle=i*Math.PI/4, radius=i<8?75:120;
   return confine({x:state.p.x+Math.cos(angle)*radius,y:state.p.y+Math.sin(angle)*radius})
  }).find(p=>dist(p,state.p)>37&&occupied.every(mob=>dist(p,mob)>34));
  if(!spot){flash('附近没有空位，请沿道路走一段后再试');return true}
  w.lineup=readTrialLineup();
  w.placed.push({...labFoe({type:val75('placeType')+4,level:level.valueAsNumber}),...spot,area:state.area});
 }else if(key==='clearPlaced'){
  w.lineup=readTrialLineup();
  w.placed=w.placed.filter(mob=>mob.area!==state.area)
 }else return false;
 radarAt=-1;
 save();labPanel();
 if(key==='placeFoe')flash('已在附近道路放置测试怪');
 return true
}
