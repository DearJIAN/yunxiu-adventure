'use strict';
// 标准映射手柄。拔出、打开弹窗或切后台都要立即松开方向。
let held8=[],button8=[],padMode8='',focusPad8=null;
function pad8(pad){
 for(const k of held8)keys.delete(k);
 held8=[];
 if(!pad){button8=[];return}
 const now=pad.buttons.map(b=>b.pressed),hit=i=>now[i]&&!button8[i];
 const dirs=[12,13,14,15].map((b,i)=>now[b]||pad.axes[i<2?1:0]*(i%2?1:-1)>.38);
 const arrow=dirs.findIndex((v,i)=>v&&!button8[i+20]);
 if(padMode8!==mode){padMode8=mode;focusPad8=null}
 const emit=code=>document.body.dispatchEvent(new KeyboardEvent('keydown',{code,bubbles:true}));
 if(mode==='angle17'){if(hit(1))back17();else if(hit(2))emit('KeyX');else if(hit(3))emit('KeyF');else if(hit(0))emit('Space');else if(arrow>=0)emit(arrow===2||arrow===0?'ArrowLeft':'ArrowRight');if(!now[0]&&button8[0])pull17(false)}else if(mode==='sea16'){for(let i=0;i<4;i++)if(dirs[i])held8.push(['KeyW','KeyS','KeyA','KeyD'][i]);held8.forEach(k=>keys.add(k));if(hit(0))emit('Space');else if(hit(1))back16();else if(hit(2))routeBook16();else if(hit(3))chart16()}else if(mode==='field'&&guide15){
  for(let i=0;i<4;i++)if(dirs[i])held8.push(['KeyW','KeyS','KeyA','KeyD'][i]);held8.forEach(k=>keys.add(k));if(hit(0))guideMove15();if(hit(1))quitGuide15(false)
 }else if(mode==='field'){
  for(let i=0;i<4;i++)if(dirs[i])held8.push(['KeyW','KeyS','KeyA','KeyD'][i]);
  if(now[5])held8.push('ShiftLeft');
  held8.forEach(k=>keys.add(k));
  if(hit(0))emit('Space');else if(hit(1)&&street())back8();
  else if(hit(2))emit('KeyN');else if(hit(3))emit('KeyC');
  else if(hit(9))emit('Escape');else if(hit(8))emit('KeyM')
 }else if(mode==='fight'){
  if(hit(0))battleKey('Space');if(hit(1))battleKey('Escape');if(hit(2))battleKey('KeyA');if(hit(3))battleKey('KeyX');if(hit(5))battleKey('Tab');
  if(arrow>=0)useCommand(['skill','arts','attack','guard'][arrow]);if(hit(4))useCommand('item');if(hit(7))useCommand('joint')
 }else{
  const buttons=[...$('panel').querySelectorAll('button:enabled')].filter(b=>b.offsetWidth&&b.dataset.do!=='close');
  if(arrow>=0&&buttons.length){
   const i=buttons.indexOf(focusPad8);focusPad8?.classList.remove('padfocus8');
   focusPad8=buttons[i<0?0:(i+([1,3].includes(arrow)?1:-1)+buttons.length)%buttons.length];focusPad8.classList.add('padfocus8');focusPad8.scrollIntoView({block:'nearest'})
  }
  if(hit(1)){if(mode==='chat8')next8(true);else if(!back18()&&!back17()&&!back16())closePanel()}
  else if(hit(0)){
   if(buttons.includes(focusPad8))focusPad8.click();
   else if(mode==='chat8')next8();
   else if(!['slotConfirm','confirmSale','reset','restoreSave','lab'].includes(mode))$('panel').querySelector('button.primary')?.click()
  }
 }
 button8=now;dirs.forEach((v,i)=>button8[20+i]=v)
}
function pollPad8(){
 if(!navigator.getGamepads||!document.hasFocus())return;
 try{const p=Array.from(navigator.getGamepads()).find(p=>p?.mapping==='standard');if(p||held8.length||button8.length)pad8(p)}catch{}
}

