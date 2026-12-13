'use strict';
// 经线和灯阵全由可逆操作生成。提示根据当前局面重算，不依赖预录的答案。
const doors20=()=>state.invites,joined20=()=>doors20().rows.filter(x=>x.end>=0).length;
let guest20=0,mark20=-1,assist20=-1,table20=-1;
const space20=()=>doors20().rows[guest20],visit20=()=>tales20[guest20];
const can20=i=>i===0||tale().phase===7&&book9().step>vows13[i];
const hallModes20=['home20','place20','frame20','choose20','letter20','feast20','ask20','skip20'];
const atHome20=()=>hallModes20.includes(mode);
const paths20=[
 [0,1,4,3,6,7,8,5,2],
 [3,0,1,2,5,4,7,8],
 null,null,
 [0,3,6,7,4,1,2,5,8],
 [6,3,0,1,4,7,8,5,2],null];
const switches20=[0,0,21,112,0,0,371];
const circuit20=i=>!!paths20[i];
const shift20=(i,d)=>{const x=i%3+[0,1,0,-1][d],y=Math.floor(i/3)+[-1,0,1,0][d];return x>=0&&x<3&&y>=0&&y<3?y*3+x:-1};
const rotate20=mask=>(mask*2%16)+(mask>>3);
function toggle20(mask,n){
 mask^=1<<n;
 for(let d=0;d<4;d++){const j=shift20(n,d);if(j>=0)mask^=1<<j}
 return mask
}
function design20(i,answer=false){
 const grid=Array(9).fill(0),path=paths20[i];
 if(!path){
  let m=511;for(let j=0;j<9;j++)if(switches20[i]&(1<<j))m=toggle20(m,j);
  return grid.map((_,n)=>m>>n&1)
 }
 for(let j=0;j<path.length;j++){
  const n=path[j];
  for(const k of [path[j-1],path[j+1]])if(k!=null){
   const d=[-3,1,3,-1].indexOf(k-n);grid[n]|=1<<d
  }
 }
 if(answer)return grid;
 return grid.map((v,n)=>{for(let j=(n*5+i*3+1)%4;j>0;j--)v=rotate20(v);return v})
}
function init20(s){
 const a=s.invites||{};
 s.invites={rows:tales20.map((v,i)=>{
  const row=a.rows?.[i],grid=design20(i);
  if(row?.grid?.length===9&&Array.isArray(row.grid))row.grid.forEach((k,n)=>{
   const m=grid[n],q=rotate20(m);
   if((circuit20(i)?[m,q,rotate20(q),rotate20(rotate20(q))]:[0,1]).includes(k))grid[n]=k
  });
  const end=[0,1].includes(row?.end)?row.end:-1,solved=!!row?.solved||end>=0;
  return {seen:solved?7:Number.isInteger(row?.seen)?row.seen&7:0,grid,solved,end,help:!!row?.help,moves:Math.min(99999,lifeNum(row?.moves))}
 }),served:!!a.served}
}
function glow20(grid){
 if(!circuit20(guest20))return grid.reduce((a,v,i)=>a|(v<<i),0);
 let on=0;const todo=[paths20[guest20][0]];
 while(todo.length){
  const a=todo.pop();if(on&(1<<a))continue;on|=1<<a;
  for(let d=0;d<4;d++)if(grid[a]&(1<<d)){
   const k=shift20(a,d);if(k>=0&&grid[k]&(1<<((d+2)%4)))todo.push(k)
  }
 }
 return on
}
function full20(){return (paths20[guest20]||[0,1,2,3,4,5,6,7,8]).reduce((a,b)=>a|1<<b,0)}
function nudge20(){
 const grid=space20().grid,p=paths20[guest20],bits=glow20(grid);
 if(p){
  const goal=design20(guest20,true);
  return p.find(a=>grid[a]!==goal[a])??-1
 }else{
  for(let k=1;k<=511;k++){
   let s=bits;for(let n=0;n<9;n++)if(k&(1<<n))s=toggle20(s,n);
   if(s===511)return Math.log2(k&-k)
  }
 }
 return -1
}
function move20(n){
 const r=space20();if(r.solved||n<0||n>8||!Number.isInteger(n))return;
 if(circuit20(guest20)){if(!r.grid[n])return;r.grid[n]=rotate20(r.grid[n])}
 else{const m=toggle20(glow20(r.grid),n);r.grid=r.grid.map((_,i)=>m>>i&1)}
 r.moves++;note(320+n*43,.23);assist20=-1;
 r.solved=glow20(r.grid)===full20();save();if(r.solved)chime();frame20()
}
function frame20(){
 const q=visit20(),r=space20(),on=glow20(r.grid),path=paths20[guest20];
 if(r.seen!==7)return place20(guest20);
 const grid=r.grid.map((v,n)=>{
  if(path&&!v)return '<span class="empty20"></span>';
  const label=path?(n===path[0]?'起':n===path.at(-1)?'终':''):(v?'明':'暗');
  const lines=!path?'':[0,1,2,3].map(d=>v&(1<<d)?'<i style="--angle:'+90*d+'deg"></i>':'').join('');
  return '<button aria-label="第 '+(n+1)+' 格 '+label+'" data-do="cell20_'+n+'" class="'+(on&(1<<n)?' lit20':'')+(assist20===n?' help20':'')+'" '+(r.solved?'disabled':'')+'>'+lines+'<b>'+label+'</b></button>'
 }).join('');
 const hint=path?'转动线段，让起点、终点和沿途所有格子连成一条金线。':'按下一盏灯，自己与上下左右的灯一同明暗翻转。点亮全部九盏。';
 modal('frame20',q.task,'<div class="work20"><div class="grid20 '+(path?'':'lamps20')+'">'+grid+'</div><div><small>第 '+(guest20+1)+' 席　·　已经动了 '+r.moves+' 步</small><h3 class="gold">'+(r.solved?'光已经传到彼岸':assist20>=0?'请碰一碰亮框的那格':path?'一线穿云':'明暗相生')+'</h3><p>'+hint+'</p><p class="sub">点击格子或按数字 1～9，按从左到右、从上到下排序。</p></div></div><div class="actions">'+(r.solved?btn('decision20','和'+cast8[q.who]+'商量',true):btn('hint20','提示一步',true)+btn('reset20','重来')+btn('ask20','请同伴代劳'))+btn('place20_'+guest20,'回到现场')+'</div>')
}
