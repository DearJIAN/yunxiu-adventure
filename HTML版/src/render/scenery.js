'use strict';
// 绘制在原画水道范围内。每个水段起止点、宽度均按各境独立标定。
const cascades=[
 [[713,5,659,135,25],[481,163,477,202,9],[715,311,697,361,9],[111,332,113,373,8],[212,475,223,503,9]],
 [[274,197,262,252,9],[552,251,544,292,10],[430,249,424,277,6]],
 [[186,125,184,164,8],[718,211,717,269,11],[286,187,280,210,8]],
 [[81,6,78,51,9],[110,118,122,212,13],[102,191,115,247,7],[544,149,526,185,6],[532,303,533,340,7]],
 [[545,334,550,404,12],[579,180,575,214,7],[272,301,264,352,6],[191,149,192,187,5]],
 [[519,155,527,228,10],[404,249,403,288,8],[242,184,243,213,6],[645,311,635,329,4]],
 [[248,308,262,388,10],[323,397,317,439,6],[557,1,538,57,6],[599,57,614,74,4]]
];
const pools=[[[136,269,64],[631,159,68],[602,333,53],[251,507,79]],[],[],[[130,282,58],[194,396,30],[530,232,14]],[[146,185,16],[169,213,26],[698,329,31],[555,403,22],[439,239,30]],[[474,237,42],[536,335,34]],[[265,406,32],[551,317,39],[379,414,17]]];
const currents=[
 [[732,126,681,159,593,149,558,220],[753,342,689,374,630,361,590,322],[79,345,121,363,152,355,191,431]],[],[],
 [[118,226,158,277,159,238,193,283],[537,146,513,196,549,213,528,291],[535,322,512,375,566,388,577,414]],
 [[552,332,558,397,542,418,524,454],[419,211,443,248,441,318,409,367]],
 [[509,209,488,259,428,221,437,252],[402,286,410,320,403,308,422,329]],
 [[265,388,278,406,267,430,305,424],[501,313,555,331,548,305,574,343]]
];
function runningWater(){
 for(const [x,y,a,b,u,v,w,h] of currents[state.area]){
  for(let i=0;i<32;i++){
   const d=(i*.618+t*(.16+i%4*.04))%1;
   const tx=Math.cos(i*37)*9,ty=Math.sin(3*i)*6;
   ctx.beginPath();ctx.globalAlpha=.48*Math.sin(d*Math.PI);ctx.lineWidth=.9;ctx.strokeStyle='#b9f8ff';
   for(let k=0;k<4;k++){
    const f=Math.min(1,d+.017*k),g=1-f;
    ctx.lineTo(tx+x*g*g*g+3*a*g*g*f+3*u*g*f*f+w*f*f*f,ty+y*g*g*g+3*b*g*g*f+3*v*g*f*f+h*f*f*f)
   }
   ctx.stroke()
  }
 }
}
function landscape(){
 ctx.save();ctx.scale(2,2);ctx.lineCap='round';ctx.globalCompositeOperation='screen';
 runningWater();
 for(const [x,y,u,v,w] of cascades[state.area]){
  for(let i=0;i<32;i++){
   const f=(t*(.43+(i%7)*.11)+i*.614)%1,k=(i%13-6)/12*w;
   const px=x+(u-x)*f+k+Math.sin(i+f*6)*w*.12,py=y+(v-y)*f;
   ctx.strokeStyle='#b6f8ff';ctx.globalAlpha=.47*Math.sin(f*Math.PI);ctx.lineWidth=.6+(i%4)*.32;
   ctx.beginPath();ctx.moveTo(px,py);ctx.lineTo(px+(u-x)*.09,py+(v-y)*.09);ctx.stroke()
  }
  for(let i=0;i<14;i++){
   const p=(t*1.2+i*.618)%1;
   ctx.globalAlpha=.44*(1-p);ellipse(ctx,u+(i%7-3)*p*w*.4,v-Math.sin(p*3.14)*5,1+p*2,1+p*1.6,'#d2ffff')
  }
 }
 for(const [x,y,w] of pools[state.area]){
  for(let i=0;i<14;i++){
   const f=(i*.381+t*.37)%1;ctx.globalAlpha=.72*Math.sin(f*Math.PI);
   const px=x+w*(Math.sin(321*i)*.62+f*.24),py=y+w*.26*Math.cos(i*2)+f*7;
   ctx.strokeStyle='#aefff5';ctx.lineWidth=.9;ctx.beginPath();ctx.moveTo(px,py);ctx.quadraticCurveTo(px+4,py+1,px+f*10,py);ctx.stroke()
  }
  let r=(t*.46+x*.02)%1;ctx.globalAlpha=.55*(1-r);ellipse(ctx,x,y,w*r,w*r*.29,null,'#ecffff',.9)
 }
 ctx.restore();
 if(level().open){
  ctx.save();ctx.lineWidth=2;ctx.strokeStyle='#a0ffc888';ctx.setLineDash([4,7]);ctx.lineDashOffset=-16*t;
  ctx.beginPath();
  for(const edge of level().lines.filter(e=>e.hidden)){
   const {a,b}=edge;ctx.moveTo(a.x,a.y);ctx.lineTo(b.x,b.y)
  }
  ctx.stroke();ctx.restore()
 }
 for(const o of level().things){
  if(o.type===13&&done(o)){ring(o.x,o.y,23,'#84ffe8');halo(o.x,o.y-5,29,'#85ffe26a')}
  if(o.type===16&&!done(o)&&!zone().found.includes(o.id)){
   const r=4+Math.sin(t*4)*2;halo(o.x,o.y-14,28,'#ffd449a9');
   ellipse(ctx,o.x,o.y-14,r,.9,'#fff3b4');ellipse(ctx,o.x,o.y-14,1,r*1.4,'#fff3b4')
  }
 }
}
function landmark(o,b){
 const {x,y,type:i}=o,c=colors[i];
 ctx.save();halo(x,y-10,50,c+'85');
 if(i===16||i===15){
  shadow(x,y,24);sprite(8,x,y,46);ring(x,y,28,c);
 }else if(i===13){
  shadow(x,y,21);ring(x,y,29,c);sprite(9,x,y-3,43);
  ctx.save();ctx.translate(x,y-45+b*2);ctx.rotate(t*.8);ctx.lineWidth=1.6;ctx.strokeStyle='#ffde94';ctx.strokeRect(-13,-13,26,26);ctx.restore()
 }else if(i===18){
  ctx.fillStyle='#1e2531';ctx.fillRect(x-28,y-32,56,32);ctx.strokeStyle='#d2b786';
  for(let i=-3;i<=3;i++)ctx.strokeRect(x+i*8-2,y-35,4,36);
  lettering('封',x,y-18,18,c)
 }else{
  magic(2,x,y,101,41,.93);ring(x,y,49,c);ring(x,y,39,c);
  for(let k=0;k<20;k++){
   const r=(t*.48+k*.63)%1;
   ellipse(ctx,x+Math.cos(k*2+t)*31,y-r*54,1,2.5,c)
  }
 }
 if(dist(state.p,o)<385)tag(wildLabel(o),x,y-(i===13?77:58)+b,c);
 ctx.restore()
}
function alertMark(o,h){
 if(o.type===7)return;
 const near=dist(o,state.p);
 if(near>284)return;
 const chase=o.ai==='chase',rear=behind(o);
 ctx.save();ctx.translate(o.x,o.y);ctx.rotate(Math.atan2(o.dy,o.dx));if(o.dy<-.7)ctx.translate(h-18,0);
 ctx.fillStyle=chase?'#ff8054':rear?'#7effd8':'#ffeca5';ctx.strokeStyle='#481b15';ctx.lineWidth=1;
 ctx.beginPath();ctx.moveTo(42,0);ctx.lineTo(28,-6);ctx.lineTo(31,0);ctx.lineTo(28,6);ctx.closePath();ctx.fill();ctx.stroke();ctx.restore();
 if(chase)lettering('!',o.x+24,o.y-h+2,27,'#ff8860');
 if(rear)ring(o.x,o.y,31,'#91ffda')
}
function atmosphere(){
 const progress=(t-arrivalFx)/.76;
 if(progress>=0&&progress<1){
  const {x,y}=state.p;
  ctx.save();ctx.globalAlpha=1-progress;
  ellipse(ctx,x,y,32+progress*64,11+progress*22,null,'#aeffea',2);
  for(let i=0;i<33;i++){
   const a=i*2.4+progress*3.2;ellipse(ctx,x+Math.cos(a)*(33+9*progress),y+Math.sin(a)*9-progress*(88+i%7*8),1.4,4,'#d6ffea')
  }
  ctx.restore()
 }

 ctx.save();
 const snow=state.area===5,underground=[4,6].includes(state.area);
 if(!underground){
  for(let i=0;i<6;i++){
   let p=(t*.036+i*.009)%1;
   const x=p*1870-120+Math.sin(i*3)*30,y=135+Math.cos(p*8)*68+i*14;
   ctx.save();ctx.translate(x,y);ctx.rotate(-.16+.1*Math.sin(t));ctx.scale(.65+i%3*.14,.65+i%3*.14);
   const flap=Math.cos(t*6+i*.7)*10;
   ctx.fillStyle='#1b3846cc';ctx.beginPath();ctx.moveTo(-9,3);ctx.quadraticCurveTo(-1,-3,8,0);
   ctx.lineTo(4,2);ctx.quadraticCurveTo(-1,flap,-15,flap);ctx.quadraticCurveTo(-1,flap*.4,1,2);ctx.quadraticCurveTo(-5,flap*-1.1,-12,-flap);ctx.closePath();ctx.fill();ctx.restore()
  }
 }
 const amount=snow?410:underground?160:107;
 for(let i=0;i<amount;i++){
  const x=(i*237.17+t*(snow?16:4)+Math.sin(t+i)*10)%1540,y=(i*125.36+(snow?t*(25+i%12):Math.cos(i+t*.9)*12))%1024;
  if(x<cam.x-10||x>cam.x+W/zoom+10||y<cam.y-15||y>cam.y+H/zoom+16)continue;
  ctx.globalAlpha=.53+.43*Math.sin(t*2.8+i*93);
  if(snow){ellipse(ctx,x,y,1+i%4*.34,1.7,'white');continue}
  const c=state.area===4?'#76efff':'#fff66c';
  halo(x,y,8,c+'9b');ellipse(ctx,x,y,1.3,1.9,c)
 }
 if(!underground&&!snow)for(let i=0;i<45;i++){
  let f=(t*(.05+.005*(i%4))+i*.67)%1;
  const x=(i*351+Math.sin(8*f)*40+f*125)%1550,y=(i*375+f*420)%1024;
  ctx.save();ctx.translate(x,y);ctx.rotate(f*14+i);ctx.globalAlpha=Math.sin(f*Math.PI)*.85;
  ellipse(ctx,0,0,6,1.7,['#8fbf52','#f4973b','#cd99ff','#79bb50'][state.area]);ctx.restore()
 }
 ctx.restore()
}

