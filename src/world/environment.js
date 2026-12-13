'use strict';
// 各簇单独按根部位置、风幅和人物距离摆动。遮挡次序与角色共用脚点。
const flora12=levels.map((l,area)=>{
 const patches=[];
 for(const [i,line] of l.lines.entries()){
  const {a,b}=line,dx=b.x-a.x,dy=b.y-a.y,size=Math.hypot(dx,dy);
  if(size<60||line.hidden)continue;
  const step=Math.ceil(size/126);
  for(let k=0;k<step;k++){
   const u=(k+.27+(Math.sin(123*i+k)+1)*.18)/step;
   const sign=(i+k)%2?1:-1,di=sign*(19+6*Math.cos(i*15+k));
   const x=a.x+dx*u-dy*di/size,y=a.y+dy*u+dx*di/size;
   if(!patches.some(v=>Math.hypot(v.x-x,v.y-y)<39)&&!l.things.some(v=>dist(v,{x,y})<46))patches.push({x,y,grass:true,seed:i*37+k+area*232})
  }
 }
 return patches
});
const grassTintCache12={};
function grassSheet12(area){
 if(grassTintCache12[area])return grassTintCache12[area];
 const src=images.grass;if(!src)return null;
 if(area===0||area===3)return grassTintCache12[area]=src;
 const cv=document.createElement('canvas');cv.width=src.naturalWidth||768;cv.height=src.naturalHeight||384;
 const g=cv.getContext('2d');
 g.filter=['none','hue-rotate(-72deg) saturate(1.2) brightness(.96)','hue-rotate(155deg) saturate(.75) brightness(.86)','none','hue-rotate(60deg) saturate(.85) brightness(.9)','saturate(.38) brightness(1.24)','hue-rotate(24deg) saturate(.7) brightness(.88)'][area]||'none';
 g.drawImage(src,0,0);
 return grassTintCache12[area]=cv;
}
function grass12(o){
 const {x,y,seed}=o,c=ctx,p=state.p,reach=Math.max(0,1-dist(p,o)/45);
 const push=clamp((x-p.x)*.1,-1,1)*reach*.48;
 const bright=['#a0cf5a','#ffd165','#b78fc5','#86c56a','#86cceb','#ebfcff','#b5d18d'][state.area];
 c.save();c.translate(x,y);
 ellipse(c,0,0,16,3.6,'#0c35272f');
 const sheet=grassSheet12(state.area);
 if(sheet){
  const row=seed%2,frame=Math.floor(t*3.8+(seed%13)*.37+x*.012)%4;
  const size=44+(seed%5)*4,flip=seed%3===0?-1:1;
  c.save();c.transform(flip,0,push,1-reach*.14,0,0);
  c.drawImage(sheet,frame*192,row*192,192,192,-size/2,-size+5,size,size);
  c.restore();
 }
 if(reach&&walking)for(let a=0;a<3;a++){
  const f=(t*2+a/3)%1;c.globalAlpha=(1-f)*reach;
  c.save();c.translate(push*f*42+Math.cos(seed+a)*16,-16-Math.sin(f*Math.PI)*27);c.rotate(f*4+a);ellipse(c,0,0,4,1.7,bright);c.restore()
 }
 c.restore()
}
function canopies12(room){
 if(eco75||room>0)return;
 const c=ctx;
 const sites=room===0?[[91,452],[1450,451],[480,92],[1488,95],[352,644]]:state.area===3?[[155,163],[420,298],[1080,632],[900,304],[514,694]]:[];
 for(const [x,y] of sites){
  c.save();c.translate(x,y);
  for(let i=0;i<15;i++){
   const a=i*42.13,b=Math.cos(a)*49,l=39+53*(.5+.5*Math.sin(a)),gust=13*Math.sin(t*1.9+x+.11*i);
   c.beginPath();c.moveTo(b*.68,-45);c.quadraticCurveTo(b,-7,b+gust,l-28);c.lineWidth=1.2;c.strokeStyle='#54762ac9';c.stroke();
   for(let j=1;j<=9;j++){
    const n=j/9;const dx=b*(.68+n*.32)+gust*n*n,dy=-44+(l+16)*n;
    c.save();c.translate(dx,dy);c.rotate(.41+(j%2?-.89:.26)-gust*.02);ellipse(c,0,1,1.6,5.6,j%3?'#8cad37c9':'#d4db55c9');c.restore()
   }
  }
  c.restore()
 }
}
function surface12(){
 const p=state.p,c=ctx;if(eco75)return;
 c.save();
 for(const [a,b,r] of pools[state.area]){
  const x=2*a,y=2*b,rad=2*r;
  if(Math.abs(x-p.x)>W/zoom+rad||Math.abs(y-p.y)>H/zoom+rad)continue;
  c.save();c.beginPath();c.ellipse(x,y,rad*.78,rad*.22,0,0,Math.PI*2);c.clip();
  c.globalAlpha=.27;c.translate(x,y);c.scale(1,-.46);
  for(let j=0;j<rad*.86;j+=5){
   const w=rad*1.7;
   c.drawImage(images[scenes[state.area]],x-w*.5,y-j-6,w,5,-w*.5+Math.sin(t*3+j*.21)*4,-j-6,w,5)
  }
  c.restore()
 }
 c.restore()
}
function shore12(){
 const c=ctx;c.save();c.globalAlpha=.24;
 for(const [sx,w] of [[5,653],[896,625]]){
  c.save();c.translate(sx,550);c.scale(1,-.47);
  for(let j=0;j<152;j+=4)c.drawImage(images.bridge,sx,521-j,w,4,4*Math.sin(j*.37+t*3),-j-4,w,4);
  c.restore()
 }
 c.globalAlpha=1;
 if([1,3].includes(weather8()))for(let i=0;i<23;i++){
  const u=(i*19.429+t*.74)%1;c.globalAlpha=1-u;
  const x=i*167%1516;if(x>650&&x<900)continue;
  ellipse(c,x,574+i*41%60,26*u,7*u,null,'#c9faff',1.3)
 }
 c.restore()
}
const ledges12=[[91,126,333],[533,134,478],[1111,169,358],[81,729,257],[390,736,255],[1040,728,405]];
function eaves12(){
 if(![1,3].includes(weather8()))return;
 const c=ctx;c.save();
 for(const [x,y,w] of ledges12){
  for(let i=0;i<15;i++){
   const l=((t*(1.2+i%3*.15)+i*23.73+x)%1),sx=x+w*(i+.44)/15,sy=y+(i===0||i===14?-14:0);
   if(l<.87){const d=(l/.87)**2;ellipse(c,sx+7*d,sy+d*143,1.18,2+4*d,'#e2faffca')}
   else{const r=(l-.87)/.13;ellipse(c,sx+7,sy+143,14*r,5*r,null,'#cceeffcc',1.5)}
  }
 }
 c.restore()
}
function lantern12(p,room){
 const c=ctx;if(eco75)return;
 c.save();c.globalCompositeOperation='screen';
 if(room>0){
  const flame=room===5?[204,143]:room===7?[582,110]:[150+39*room,196];
  halo(...flame,172+11*Math.sin(t*4.6),room===7?'#a4ffce57':'#ffac5766')
 }
 if(light8()===3||room<0&&[4,6].includes(state.area)){
  halo(p.x,p.y-34,128+Math.sin(t*2.4)*6,'#fdd17971');
  const x=p.x+38*Math.sin(t*1.54),y=p.y-79+7*Math.cos(t*2.8);
  halo(x,y,26,'#ffd07ded');ellipse(c,x,y,3.3,3.3,'#fffcd4')
 }
 c.restore()
}
function cutaway12(room){
 const elapsed=t-lastRoom12;
 if(room<=0||elapsed>.68||eco75)return;
 const map={1:[64,0],4:[525,0],5:[1045,65],6:[44,625],7:[1010,620],8:[311,631]};
 const v=map[room];if(!v)return;
 const c=ctx,a=1-phase(elapsed,0,.66);
 c.save();c.globalAlpha=a;c.drawImage(images.bridge,v[0],v[1],425,238,0,-512*(1-a),768,512);c.restore()
}
function camera12(dt){
 const base=Math.max(W/1536,H/1024,Math.min(W/888,H/500),H/655);
 const target=Math.max(W/1536,H/1024,base*(walkingFast12()?.935:walking?1:1.036));
 zoom+=(target-zoom)*(1-Math.exp(-dt*4))
}
