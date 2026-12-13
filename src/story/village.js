'use strict';
// 云桥镇保留野外位置。地图独立坐标，室内按原画 768 × 512 标定。
const places8=['云桥镇','临水客栈 · 大堂','临水客栈 · 二楼','听雨客房','镇务堂','铁匠铺','桥头市集','回春药铺','织户小院'];
const doors8=[[278,322,1],[769,320,4],[1288,325,5],[210,884,6],[1245,879,7],[551,870,8]];
const inn8=[null,['rooms',0,0],['halls',0,0],['rooms',1,0],['halls',0,1],['rooms',0,1],['halls',1,1],['rooms',1,1],['halls',1,0]];
const parent8=[-1,0,1,2,0,0,0,0,0],person8=[-1,2,-1,-1,3,4,5,6,-1];
const walkAreas8=[
 [[94,323,1442,461],[724,420,822,970],[686,750,858,989],[130,879,1394,911],[516,857,666,904],[1190,849,1310,901],[230,300,316,335],[708,250,830,340],[1248,285,1330,337]],
 [[160,226,619,422],[555,245,704,254]],[[120,199,642,378],[325,345,445,433]],[[125,240,575,420],[289,176,548,272],[495,315,690,413]],[[164,198,599,413]],[[150,217,608,426]],[[188,204,585,420]],[[135,217,632,421]],[[134,219,598,425]]
];
const tale=()=>state.story,street=()=>tale().room>=0;
let road8=[],aim8='',near8=null,view8={},locals8=[],step8=0;
function project8(p,r=tale().room){
 let q,best=Infinity;for(const [l,u,x,y] of walkAreas8[r]){
  let v={x:clamp(p.x,l,x),y:clamp(p.y,u,y)},d=dist(v,p);
  if(d<best){best=d;q=v}
 }return q
}
function line8(a,b){
 let n=Math.ceil(dist(a,b)/5);
 for(let i=1;i<n;i++){const p={x:a.x+(b.x-a.x)*i/n,y:a.y+(b.y-a.y)*i/n};if(dist(p,project8(p))>.2)return false}
 return true
}
// 以可通行矩形相交处为门户，视线相通即合并路径。
function route8(a,b){
 const rects=walkAreas8[tale().room],points=[a,b];
 if(line8(a,b))return [b];
 for(let i=0;i<rects.length;i++)for(let j=0;j<i;j++){
  let [x,y,r,s]=rects[i],[X,Y,R,S]=rects[j];
  let l=Math.max(x,X),u=Math.max(y,Y),h=Math.min(r,R),v=Math.min(s,S);
  if(l<=h&&u<=v)points.push({x:(l+h)/2,y:(u+v)/2})
 }
 let queue=[[a]],seen=new Set([a]);
 while(queue.length){
  const chain=queue.shift();
  for(const p of points)if(!seen.has(p)&&line8(chain.at(-1),p)){
   if(p===b)return [...chain.slice(1),p];
   seen.add(p);queue.push([...chain,p])
  }
 }
 return []
}
function populate8(){
 const r=tale().room,h=workshop().hour/60,night=h>=19||h<5;
 locals8=[];
 const npc=(who,x,y,X=x,Y=y,tag='',size=80,period=10)=>{let f=(1-Math.cos(t*Math.PI*2/period+who))/2;locals8.push({id:'npc'+who,who,x:x+(X-x)*f,y:y+(Y-y)*f,tag,size,move:x!==X,flip:(X-x)*Math.sin(t*Math.PI*2/period+who)>0?1:-1})};
 if(!r){
  if(!night&&h>=16.5){npc(7,663,440,420,520,'阿满 · 归家',58,11);npc(5,477,902,360,860,'阿锦 · 收摊',77,15);npc(1,1116,355,890,399,'林月棠',82,13)}
  else if(!night){npc(7,344,440,663,440,'阿满',58,9);npc(5,335,905,477,902,'阿锦',77,17);npc(1,890,399,1116,355,'林月棠',82,13)}
  else npc(3,632,405,921,405,'顾伯 · 夜巡',89,22);
  npc(6,994,899,1177,899,'',78,17);
  npc(4,1206,439,1356,398,'',86,10)
 }else if(person8[r]>0){
  const n=person8[r],p=[[226,251],[390,216],[395,221],[300,235],[477,248]][n-2];npc(n,...p,...p,npcNames[n-2].split(' · ')[1],96)
 }
}
function sites8(){
 const r=tale().room,arr=[];
 const add=(id,x,y,tag)=>arr.push({id,x,y,tag});
 if(!r){
  for(const [x,y,i] of doors8)add('door'+i,x,y,places8[i].split(' · ')[0]);
  add('out',771,966,'出城');if(weather8()===4&&!tale().mist)add('mist',771,630,'桥下微光')
 }else{
  add('back',385,r===2?411:408,r===1?'回到街上':r===2?'下楼':r===3?'回廊':'出门');
  if(r===1)add('door2',678,250,'上二楼');
  if(r===2)add('door3',390,202,'听雨客房');
  if(r===3)add('sleep',189,252,'歇息换时辰');
  if(r===8&&!tale().box&&dist(tale().pos,{x:151,y:288})<175)add('box',151,288,'旧木匣');
  if(r===5)add('forge',518,243,'锻造');
  if(r===7)add('brew',603,247,'炼药')
 }
 return arr.concat(locals8)
}
function clearWalk8(){road8=[];aim8='';near8=null;stop()}
function enter8(r=0,spawn){
 clearWalk8();if(mode!=='field')closePanel();
 const a=tale();lastRoom12=a.room===0&&r>0?t:-9;a.room=r;
 tracks8=[];tracks8=[];if(r>=0){a.pos=project8(spawn||point(r?[384,354]:[767,799]));populate8();state.heading=0}
 else{grace=2;snap()}
 view8={};hud();save();dirtyFrame=true;chime()
}
function back8(){
 const r=tale().room,to=parent8[r],d=doors8.find(x=>x[2]===r);
 enter8(to,d?{x:d[0],y:d[1]+40}:r===2?{x:592,y:260}:r===3?{x:383,y:278}:undefined)
}
function aimFor8(o){
 aim8=o.id;road8=route8(tale().pos,project8(o));keys.clear();step8=t+.38
}
function use8(o){
 if(!o||mode!=='field')return;
 clearWalk8();const r=tale().room,a=tale();
 if(o.id.startsWith('door'))return enter8(+o.id.slice(4));
 if(o.id==='out'||o.id==='back')return back8();
 if(o.id==='sleep')return waitMenu8();
 if(o.id==='box'){a.box=true;return reward8('织机下的旧信','在匣底找到半张河灯图样，落款是母亲的名字。',45,30)}
 if(o.id==='mist'){a.mist=true;return reward8('雾中拾珠','桥下的水珠凝成星砂，掌心还留着凉意。',20,55)}
 if(o.id==='forge'||o.id==='brew')return shop(r===5?2:4);
 if(o.who!=null)return speak8(o.who,r)
}
function tap8(e){
 const p={x:view8.x+e.clientX/view8.z,y:view8.y+e.clientY/view8.z};
 if(!Number.isFinite(p.x))return;
 const targets=sites8().map(o=>({o,d:Math.min(dist(o,p),dist({x:o.x,y:o.y-(o.size||50)*.72},p))})).sort((a,b)=>a.d-b.d);
 if(targets[0].d<46)return aimFor8(targets[0].o);
 const dest=project8(p);if(dist(dest,p)>105)return flash('点选石路或金色地名自动寻路');
 aim8='';keys.clear();road8=route8(tale().pos,dest)
}
function townStep8(dt){
 const a=tale(),p=a.pos;populate8();
 const all=sites8(),goal=all.find(o=>o.id===aim8);
 if(goal&&goal.move&&t>step8)aimFor8(goal);
 let x=+(keys.has('KeyD')||keys.has('ArrowRight'))-+(keys.has('KeyA')||keys.has('ArrowLeft')),y=+(keys.has('KeyS')||keys.has('ArrowDown'))-+(keys.has('KeyW')||keys.has('ArrowUp'));
 const d=Math.hypot(x,y),step=dt*(a.room?151:212)*(keys.has('ShiftLeft')||keys.has('ShiftRight')?1.55:1);
 if(d){road8=[];aim8='';a.pos=project8({x:p.x+x*step/d,y:p.y+y*step/d})}
 else if(road8.length){
  const q=road8[0],l=dist(p,q);a.pos=l<=step?road8.shift():{x:p.x+(q.x-p.x)*step/l,y:p.y+(q.y-p.y)*step/l}
 }
 walking=dist(a.pos,p)>.05;
 if(walking){walkTime+=dt;dirty=true;state.heading=(Math.round(Math.atan2(a.pos.x-p.x,p.y-a.pos.y)*4/Math.PI)+8)%8;tread12(a.pos,dist(a.pos,p))}
 if(aim8&&goal&&dist(a.pos,goal)<(goal.who?49:16))return use8(goal);
 near8=all.filter(o=>dist(o,a.pos)<80).sort((u,v)=>dist(u,a.pos)-dist(v,a.pos))[0];
 $('touch8').hidden=!near8;if(near8)$('touch8').textContent=(near8.tag||'交谈')+' · 空格'
}
function villager8(o){
 const {who,x,y,size:h,move,flip}=o,c=ctx;
 const hero=[0,1,1,2,0,3,1,0][who],idx=move?6+[1,0,2,0][Math.floor(t*8)%4]:0;
 const {cv}=avatarFrame(idx,false,hero,suits[[0,7,13,5,14,3,0,9][who]].ids);
 shadow(x,y,h*.29);c.save();c.translate(x,y+Math.sin(t*(move?12:2))*1.5);c.scale(move?flip:1,1);
 c.drawImage(cv,-h*(move?.6:.51),-h,h,h);c.restore()
}
function drawTown8(dt){
 const a=tale(),r=a.room,c=ctx,p=a.pos,U=r?768:1536,V=r?512:1024;
 const z=Math.max(W/U,H/V,Math.min(W/(r?768:1520),H/(r?512:1008)));
 const x=clamp(p.x-W/z/2,0,Math.max(0,U-W/z)),y=clamp(p.y-H/z*.56,0,Math.max(0,V-H/z)),f=view8.z===z?1-Math.exp(-dt*13):1;
 view8={x:(view8.x??x)*(1-f)+x*f,y:(view8.y??y)*(1-f)+y*f,z};
 c.save();c.scale(z,z);c.translate(-view8.x,-view8.y);
 if(!r){
  c.drawImage(images.bridge,0,0,U,V);
  for(const [x,w] of [[0,680],[895,641]])for(let i=0;i<99;i+=3){
   const shift=2*Math.sin(i*.43+t*3.2)+1.5*Math.sin(i*.27-t*2.2);
   c.drawImage(images.bridge,x,540+i,w,3,x+shift,540+i,w,3)
  }
  shore12();for(let i=0;i<44;i++){let x=(i*173+t*21)%1536;if(x>660&&x<900)continue;ellipse(c,x,551+i*67%79,2+Math.sin(t*4+i)*2,.85,'#fff9cda8')}
 }else{let [key,col,row]=inn8[r];c.drawImage(images[key],col*768+2,row*512+2,764,508,0,0,U,V)}
 if(r===5||r===7){
  let x=r===5?204:578,y=r===5?136:87;halo(x,y,70+8*Math.sin(t*14),r===5?'#ff8e258a':'#8effdd8a');
  for(let i=0;i<25;i++){const v=(i*.173+t*(.4+i%5*.12))%1;ellipse(c,x+Math.sin(v*6+i)*28,y-78*v,1.2,2.4,r===5?'#ffde61':'#ddffeeaa')}
  if(r===5){c.save();c.translate(485,74);c.rotate(-.85+.75*Math.sin(t*5));c.fillStyle='#774024';c.fillRect(-56,-4,58,8);c.fillStyle='#37404c';c.fillRect(-62,-12,16,24);c.restore();if(Math.sin(t*5)<-.9)halo(434,104,26,'#fff6c1')}
 }
 ambience8(r,p);lantern12(p,r);printLayer12();if(road8.length){c.save();c.setLineDash([4,8]);c.lineDashOffset=-t*34;c.beginPath();c.moveTo(p.x,p.y);for(let q of road8)c.lineTo(q.x,q.y);c.lineWidth=4;c.strokeStyle='#fff2a6';c.shadowColor='#143c38';c.shadowBlur=3;c.stroke();c.restore()}
 for(const o of [...locals8,p].sort((u,v)=>u.y-v.y))if(o===p){shadow(p.x,p.y,26);ring(p.x,p.y,29,'#faffc8');tail11(p.x,p.y,r?103:89);walker(p.x,p.y,r?103:89)}else villager8(o);
 if(!r){canopies12(0);eaves12()}
 for(const o of sites8())if(o.tag){
  if(o.id==='box')halo(o.x-45,o.y-30,44,'#ffe778b0');
  c.save();c.translate(o.x,o.y-(o.size||32)-15);c.scale(1.25,1.25);tag(o.tag,0,0,o.who?'#a8fff1':'#ffe7a1');c.restore()
 }
 if(debug75('collide')){c.strokeStyle='#77ffbb';c.lineWidth=2;for(const [x,y,r,b] of walkAreas8[a.room])c.strokeRect(x,y,r-x,b-y)}
 if(debug75('triggers'))for(const o of sites8())ellipse(c,o.x,o.y,80,80,null,'#ffbc40',2);
 cutaway12(r);c.restore();if(!r)climate8()
}
$('touch8').onclick=()=>use8(near8);
$('leave8').onclick=()=>enter8(-1);
$('back8').onclick=()=>tale().room===0?manual():back8();
$('shops8').onclick=town;
$('day8').onclick=()=>waitMenu8();




function map8(){
 modal('townMap8','云桥 · 街巷图','<div class="streetsMap">'+doors8.map(([x,y,r])=>'<button data-do="gps8_'+r+'" style="left:'+x/15.36+'%;top:'+y/10.24+'%">'+places8[r].split(' · ')[0]+'</button>').join('')+'</div><p class="sub">点选地名，从桥上自动走到门内。方向键可随时中止。</p>'+btn('close','返回'))
}
$('atlas8').onclick=map8;

