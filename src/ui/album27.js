'use strict';
// 每次打开仙册时重建，避免跨存档残留。
const rows27=new Map();
function dose27(it){
 if(!it)return '';
 const id=it.id;
 if(recipes28[id])return '配制后可得 '+bagItems[recipes28[id]].name+' × 1';
 const amount=[[90,24],[160,0],[0,65],[95,0]][id]||
  (it.battle&&(it.battle.healAmt||it.battle.manaAmt)?[it.battle.healAmt||0,it.battle.manaAmt||0]:null);
 if(!amount)return '';
 return '<div class="dose27">'+(id===3?joinedHeroes():[state.hero]).map(h=>{
  const v=totals(state.builds[h]),now=vitals(h);
  return people[h]+'　'+amount.map((x,j)=>x?['精','神'][j]+now[j]+' → '+Math.min(v[j+2],now[j]+x):'').filter(Boolean).join('　')
 }).join('<br>')+'</div>'
}
function status27(h){
 const [hp,mp]=vitals(h),v=totals(state.builds[h]);
 return hp<v[2]*.3?'重伤待治':hp<v[2]?'负伤':mp<v[3]?'神耗':'安好'
}
function travel27(s){
 const step=s.chronicle?.step||0,q=scenes9[step];
 return (s.story?.phase!==7?'序章 · '+(aims8[s.story?.phase||0]||'云桥旧梦'):q?'第'+(q.chapter+1)+'章 · '+q.title:'正传终章')
}
function slotInfo27(s){
 return streetName26(s)+'　'+travel27(s)+'　'+stamp26(s.elapsed||0)
}
function journal27(){
 const tab=book26.cat,phase=tale().phase,step=phase===7?book9().step:0;
 const team=joinedHeroes();
 const pages=[
  [[travel27(state),streetName26(state)+' · 探索 '+percent(state.area)+'%']],
  team.map(h=>[people[h],roles[h]+' · '+disciplines[affinity[h]]+'系　'+(h===state.hero?'领队':state.party.includes(h)?'同行':'候补')+(h?'　好感 '+state.affinity4[h]:'')]),
  [...aims8.slice(0,phase).map(t=>['序章',t]),...scenes9.slice(0,step).map((q,i)=>{
   const choice=book9().decisions[i],answer=q.choice?.[choice]||(choice===3?'把七只燕子放回河上':choice===2?'万家同守':'');
   return [q.name+' · '+q.title,(q.lines.at(-1)||'')+(answer?'　当时选择了「'+answer+'」':'')]
  })].reverse()
 ][tab];
 return '<div class="folio27"><h4>'+['此行所向','同行之人','旧事回望'][tab]+'</h4><div>'+
 (pages.map(([title,line],i)=>'<section>'+(tab===1?'<img src="'+faces[team[i]]+'">':'')+'<b>'+escape8(title)+'</b><p>'+escape8(line)+'</p></section>').join('')||'初入山中，尚无往事。')+
 '</div><aside>'+['眼下','相识','往事'].map((t,i)=>key26('cat_'+i,t,i===tab)).join('')+'</aside></div>'
}
function practice27(a){
 if(!gateOpen('grow'))return '<p>随旅途推进，方可踏入修行之门。</p>';
 if(a.stage>=29)return title9(a)+'　已臻圆满';
 const c=cost9(a),l=stock();
 return '<b>'+title9(a)+' → '+title9({stage:a.stage+1})+'</b>'+bar4('修为',Math.min(c.xp,a.xp),c.xp,'#258b80')+
 '<p>月露草 '+l.leaf+'/'+c.leaf+'　青晶矿 '+l.ore+'/'+c.ore+(a.stage%3===2?'　需挑战心魔':'')+'</p>攻 +2　防 +1　精 +9　神 +2'
}
function spellInfo27(s){
 const range={foe:'敌方单体',all:'敌方全体',friend:'友方单体',team:'我方全体',other:'另一名队友',revive:'我方全体',dead:'倒下的队友',self:'自身'};
 return '<strong>'+s.name+'</strong>　'+(range[s.target]||'')+'<p>'+s.desc+'</p>'
}
// 演示在法阵内播放，不进入战斗，也不改变人物资源。
function demo27(){
 const c=book26,s=(c.cat?arts4[c.cat-1]:learnedSkills(c.h).exclusive)[c.row];
 const ring=document.querySelector('.body26>.circle26');
 if(!ring)return;
 ring.querySelector('.demo27')?.remove();
 const layer=document.createElement('div');
 layer.className='demo27';layer.style.setProperty('--ink',spiritColors[s.el]||'#ffe497');
 const element=s.el??affinity[c.h];
 const still=matchMedia('(prefers-reduced-motion:reduce)').matches;
 const many=['team','all','revive'].includes(s.target);
 for(let i=0;i<18;i++){
  const dot=document.createElement('i'),angle=i*Math.PI/9;
  dot.className='trail27 el'+element;layer.append(dot);
  if(still){dot.remove();continue}
  const x=Math.cos(angle)*7,y=Math.sin(angle)*7;
  const from=['translate('+x+'em,-10em)','rotate('+i*20+'deg) translateX(10em)','translate('+x+'em,-8em)','translate('+x+'em,9em) rotate('+(-x*3)+'deg)','translate('+x+'em,11em)'][element];
  dot.animate([{transform:from,opacity:0},{opacity:1,offset:.32},{transform:'translate('+(many?x:x*.22)+'em,'+(many?y:y*.22)+'em) scale(1.6)',opacity:0}],{duration:950,easing:'ease-out',delay:i*27,fill:'both',iterations:Math.min(s.hits||1,3)})
 }
 const name=document.createElement('b');name.innerHTML=glyph(s.icon)+'<span>'+s.name+'</span>';layer.append(name);ring.append(layer);
 setTimeout(()=>layer.remove(),still?1100:1450+950*(Math.min(s.hits||1,3)-1))
}
const corner27=`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 180 180">
<defs>
<linearGradient id="jade" x2=".6" y2="1"><stop stop-color="#edffff"/><stop offset=".26" stop-color="#6fddd1"/><stop offset=".6" stop-color="#157a86"/><stop offset="1" stop-color="#074656"/></linearGradient>
<path id="curl" d="M0 0H180L143 5H89Q77 6 71 14C55 32 40 24 46 15Q50 10 55 15Q51 15 53 18C65 20 64 5 47 9Q39 11 38 23L26 36H0Z"/>
<g id="twig" fill="url(#jade)" stroke="#ffefb0" stroke-width=".8"><path d="M10 12Q64 14 98 56Q47 17 10 16Z"/><path d="M36 21Q72 11 108 29Q57 26 36 21M58 29Q73 53 78 70Q55 46 58 29M75 38Q97 29 140 49Q91 49 75 38M87 46Q108 51 116 79Q91 60 87 46"/></g>
</defs>
<g fill="url(#jade)" stroke="#f5e6ae" stroke-width="1.1"><use href="#curl"/><use href="#curl" transform="matrix(0 1 1 0 0 0)"/></g>
<use href="#twig"/><use href="#twig" transform="matrix(0 1 1 0 0 0)"/>
<path fill="url(#jade)" stroke="#ffe4a6" stroke-width="2" d="M20 3L37 20 20 37 3 20Z"/><circle cx="20" cy="20" r="6" fill="#ffe49a" stroke="#a16c33"/>
</svg>`;

function navigate27(e){
 const c=book26;
 if(![1,2,3].includes(c.page)||!e.code.startsWith('Arrow'))return false;
 const side=e.code==='ArrowLeft'||e.code==='ArrowRight';
 const size=document.querySelectorAll(side?'.rail26 button':'.rows26 button').length;
 const delta=['ArrowRight','ArrowDown'].includes(e.code)?1:-1;
 e.preventDefault();
 if(size)action26('c26_'+(side?'cat_':'row_')+((side?c.cat:c.row)+size+delta)%size);
 return true
}
