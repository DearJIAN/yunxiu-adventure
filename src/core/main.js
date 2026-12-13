'use strict';
const moveCodes=['KeyW','KeyS','KeyA','KeyD','ArrowUp','ArrowDown','ArrowLeft','ArrowRight','ShiftLeft','ShiftRight'];
addEventListener('keydown',e=>{
 if(!gameReady||e.altKey||e.metaKey||e.ctrlKey)return;
 soundStart();const c=e.code;
 if(mode==='sysMenu'&&navigate27(e))return;
 if(mode==='sysMenu'&&['Escape','KeyB','KeyT','KeyP','KeyQ'].includes(c)){
  e.preventDefault();if(e.repeat)return;
  const page={KeyB:2,KeyP:6,KeyT:0}[c];
  if(c==='KeyQ'){
   if([2,3,4].includes(book26.page))action26('c26_next');
   else if(!book26.page){const a=joinedHeroes();action26('c26_lead_'+a[(a.indexOf(state.hero)+1)%a.length])}
  }else if(c==='Escape'||page===book26.page)back26();
  else open26(page)
  return
 }
 if(mode==='field'&&!e.repeat&&gateKeys[c]&&!(street()&&c==='KeyJ')&&!gateOpen(gateKeys[c])){e.preventDefault();gateFlash(gateKeys[c]);return}if(titleKeys15(e,c)||key25(e,c)||key23(e,c)||key22(e,c)||key21(e,c)||keys20(e,c)||key19(e,c)||key18(e,c)||key17(e,c)||pilot16(e,c))return;
 if(mode==='listen12'&&e.target.matches('input[type=range]')&&['ArrowLeft','ArrowRight','ArrowUp','ArrowDown','Home','End'].includes(c))return;
 if(!e.repeat&&seasonKey14(c)){e.preventDefault();return}
 if(!e.repeat&&c==='KeyK'&&['field','tides13'].includes(mode)){mode==='field'?hall13():closePanel();return}
 if(!e.repeat&&c==='KeyI'&&['field','listen12','settings'].includes(mode)){mode==='listen12'?closePanel():soundMenu12();return}
 if(!e.repeat&&c==='KeyF'&&['field','house11','pets11','forge11'].includes(mode)){mode==='field'?cottage11():closePanel();return}
 if(!e.repeat&&c==='KeyR'&&['field','frost10'].includes(mode)){mode==='field'?frostHall10():closePanel();return}
 if(!e.repeat&&c==='KeyY'&&mode==='field'){showBook9();return}
 if(c==='F2'&&mode!=='fight'&&!e.repeat){e.preventDefault();if(mode==='lab')closePanel();else if(['field','bag','settings','chat8'].includes(mode)){if(mode==='chat8')chat8=null;labPanel()}return}
 if(mode==='chat8'){
  if(['Space','Enter','Escape'].includes(c)){e.preventDefault();if(!e.repeat){if(chat8.done){if(e.target.closest('[data-do^=pick8]'))e.target.click()}else next8(c==='Escape')}}
  return
 }
 if(!e.repeat&&c==='KeyU'&&['field','grow9'].includes(mode)){mode==='field'?growAction('grow9'):closePanel();return}
 if(!e.repeat&&c==='KeyN'&&['field','log8'].includes(mode)){if(mode==='log8')closePanel();else log8();return}
 if(mode==='lab'){if(c==='Escape')closePanel();return}
 if(['bag','field'].includes(mode)&&c==='KeyQ'&&!e.repeat){const joined=joinedHeroes();if(joined.length<2){flash('尚无同行伙伴');return}changeLead(joined[(joined.indexOf(state.hero)+1)%joined.length]);if(mode==='bag')bag();else flash('出战 · '+people[state.hero]);return}
 if(mode==='bag'&&['Space','Enter'].includes(c)){e.preventDefault();if(!e.repeat)(document.activeElement.closest('#panel button')||$('don'))?.click();return}
 if(mode!=='field'&&mode!=='fight'&&['Enter','Space'].includes(c)&&e.target.closest('#panel button')){e.preventDefault();if(!e.repeat)e.target.closest('button').click();return}
 if(mode!=='field'&&mode!=='fight'&&mode!=='chat8'&&['ArrowUp','ArrowDown','ArrowLeft','ArrowRight'].includes(c)){
  e.preventDefault();
  const btns=[...document.querySelectorAll('#panel button:enabled')].filter(b=>b.offsetWidth&&!b.classList.contains('close'));
  if(btns.length){
   let i=btns.findIndex(b=>b.classList.contains('kbFocus'));
   btns.forEach(b=>b.classList.remove('kbFocus'));
   i=i<0?0:(i+(['ArrowDown','ArrowRight'].includes(c)?1:-1)+btns.length)%btns.length;
   btns[i].classList.add('kbFocus');btns[i].focus({preventScroll:true});btns[i].scrollIntoView({block:'nearest'})
  }
  return
 }
 if(mode!=='field'&&mode!=='fight'&&['Enter','Space'].includes(c)&&document.querySelector('#panel button.kbFocus')){
  e.preventDefault();if(!e.repeat)document.querySelector('#panel button.kbFocus').click();return
 }
 if(['Space',...moveCodes].includes(c))e.preventDefault();
 if(mode==='field'&&moveCodes.includes(c)){keys.add(c);return}
 if(e.repeat)return;
 if(mode==='fight'){e.preventDefault();battleKey(c);return}
 if(mode==='field'&&['KeyH','KeyC','KeyL','KeyP','F1'].includes(c)){e.preventDefault();({KeyH:manual,F1:manual,KeyC:()=>street()?town():enter8(),KeyL:codexBook,KeyP:()=>open26(6,true)})[c]();return}
 if(mode==='manual'&&['ArrowLeft','ArrowRight'].includes(c)){const open=lessons.map((_,i)=>i).filter(lessonOpen),pos=open.indexOf(page7);manual(open[(pos+(c==='ArrowRight'?1:open.length-1))%open.length]);return}
 if((mode==='manual'&&c==='KeyH')||(mode==='slots7'&&c==='KeyP')||(mode==='town'&&c==='KeyC')||(mode==='codex7'&&c==='KeyL')){closePanel();return}
 if(c==='Escape'&&menuOrigin&&book26.child){closePanel();return}
 if(c==='Escape'&&['shop','talk','ledger','confirmSale'].includes(mode)){town();return}
 if(mode==='field'&&street()&&['Space','KeyG','KeyM','KeyJ'].includes(c)){
  if(c==='Space')use8(near8);else if(c==='KeyG')guide8('follow8');else map8();return
 }
 if(c==='KeyJ'&&['field','realm'].includes(mode)){mode==='realm'?closePanel():realmMenu();return}
 if(mode==='field'&&c==='KeyG'){trackNext();return}
 if(mode==='field'&&['Minus','Equal','NumpadAdd','NumpadSubtract'].includes(c)){zoomRadar(c==='Minus'||c==='NumpadSubtract'?-1:1);return}
 if(c==='KeyT'&&['field','team'].includes(mode)){if(mode==='team')closePanel();else teamPanel();return}
 if(mode!=='field'){
  if(c==='Escape'||mode==='map'&&c==='KeyM'||mode==='bag'&&c==='KeyB')closePanel();
  else if(!['reset','slotConfirm','confirmSale','restoreSave','swap13','pact13','rewind13'].includes(mode)&&(c==='Space'||c==='Enter')){e.preventDefault();$('panel').querySelector('.primary')?.click()}
  return
 }
 if(c==='Escape')systemMenu();
 if(c==='KeyB')open26(2,true);
 if(c==='KeyM')worldMap();
 if(c==='Space')interact(nearby)
});
// 短时间内先后松开组合键时保留斜向站姿。
let diagonalRelease=null;
addEventListener('keyup',e=>{
 if(e.code==='Space')pull17(false);if(!keys.delete(e.code)||!moveCodes.includes(e.code)||e.code.startsWith('Shift'))return;
 const held=[...keys].some(k=>!k.startsWith('Shift')),now=performance.now();
 if(held)diagonalRelease=state.heading%2?{heading:state.heading,at:now}:null;
 else{
  if(diagonalRelease&&now-diagonalRelease.at<65&&mode==='field'){
   state.heading=diagonalRelease.heading;radarAt=-1;dirty=true
  }
  diagonalRelease=null
 }
});
addEventListener('blur',()=>{pull17(false);keys.clear();if(mode==='field'||mode==='sea16')save()});
addEventListener('pagehide',()=>{if(mode==='field'||mode==='sea16')save()});
addEventListener('pointerdown',soundStart);
$('field').onpointerdown=e=>{
 if(!gameReady||mode!=='field'||e.button!==0)return;
 if(guide15)return guideWalk15({x:cam.x+e.clientX/zoom,y:cam.y+e.clientY/zoom});
 if(street())return tap8(e);destination({x:cam.x+e.clientX/zoom,y:cam.y+e.clientY/zoom})
};
addEventListener('resize',()=>{resize();if(battle)fightUI()});
let dirtyFrame=true;loadParty();setupField();state.p=confine(state.p);
let last=0,autosave=0;
function loop(now){
 if(document.hidden||eco75&&now-last<32){requestAnimationFrame(loop);return}
 const start75=performance.now();
 const dt=clamp((now-last)/1000,0,.055);last=now;t+=dt;
 pollPad8();chatTick8(dt);tickBell14(dt);step(dt);battleTick(dt);tide16(dt);waterTick17(dt);wildlifeTick21(dt);if(mode!=='bag'&&(mode==='field'||mode==='fight'||dirtyFrame)){render(dt);if(guide15)guideDraw15();dirtyFrame=false}music();
 if(now>toastEnd)$('toast').hidden=true;
 if(now-autosave>600){autosave=now;if(dirty&&mode==='field')save()}
 const coords=facingText[state.heading]+' · '+Math.round(state.p.x)+' , '+Math.round(state.p.y);
 if($('coords').textContent!==coords)$('coords').textContent=coords;
 const live=debug75('monitor')&&(mode==='field'||mode==='fight');if($('perf75').hidden===!!live)$('perf75').hidden=!live;
 if(mode==='field'||mode==='fight')sample75(now,performance.now()-start75);
 requestAnimationFrame(loop)
}
if(location.protocol==='file:'){
 $('loading').textContent='请从工程目录运行「启动游戏.cmd」或 node start.cjs，再从浏览器打开本地地址。'
}else Promise.all(Object.entries(assets).map(async([name,src])=>{let img=new Image();img.src=src;images[name]=img;await img.decode()})).then(()=>{
 for(const n of ['items','outfits','stage','skills','hall','lin','finery','face','tactics','sky26','icons26','jade26','folk','jadeDesk','wardrobe','consumables','artsIcons','sprites','bamboo','grotto','glacier','vault','town','demoField','demoBag','demoTeam','demoFight','demoMap','bridge','portraits','guideCult','guideQuest','guideRaid','home','salute','furniture','pets','lake','dragon','valley','night','autumn','tides','guide13','guardians','seasons','locals14','dawn','logo15','learn15','ships16','ocean16','ports16','faces16','water17','fish17','pool17','inn18','street18','stage18','gate18','folk18','tower19','guard19','loom20','wish20','feast20','wild21','forest21','ruin21','arts22','court22','scroll23'])document.documentElement.style.setProperty('--'+n,'url("'+assets[n]+'")');
 petAtlas11();initWard();resize();hud();gameReady=true;$('loading').hidden=true;grace=1.3;if(tale().recover)rescue8();else if(!inLab&&!hasRun15())welcome15();requestAnimationFrame(loop)
}).catch(err=>{$('loading').textContent='场景读取失败，请使用新版 Edge 或 Chrome 打开。';console.error(err)});



