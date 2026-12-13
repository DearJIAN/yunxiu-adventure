'use strict';
const boxes=[[40,0,260,361],[393,5,305,351],[760,4,281,352],[1115,0,298,360],[26,377,334,320],[395,377,290,313],[740,361,339,343],[1088,362,360,342],[32,782,310,253],[408,717,267,346],[773,720,297,343],[1109,738,329,319]];
const walkBoxes=[[61,0,292,326],[398,0,300,326],[760,0,314,326],[1123,0,279,326],[53,352,273,341],[411,348,254,317],[777,350,255,345],[1122,350,247,319],[44,711,302,358],[415,711,275,321],[758,715,281,354],[1120,715,294,334]];
const heightOf=o=>[84,80,80,80,57,49,66,102,44,73,54,48,54,49,40,48,44,60,50,34,36,64,59,64][o.type];
function sprite(i,x,y,h,flip=1,moving=false){
 let b=(moving?walkBoxes:boxes)[i],w=h*b[2]/b[3];ctx.save();ctx.translate(x,y);ctx.scale(flip,1);ctx.drawImage(moving?images.walk:images.sprites,...b,-w/2,-h,w,h);ctx.restore()
}
function ellipse(c,x,y,w,h,color,stroke,width=1){
 c.beginPath();c.ellipse(x,y,w,h,0,0,2*Math.PI);
 if(color){c.fillStyle=color;c.fill()}if(stroke){c.lineWidth=width;c.strokeStyle=stroke;c.stroke()}
}
function halo(x,y,r,color){
 const g=ctx.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,color);g.addColorStop(1,'transparent');ctx.fillStyle=g;ctx.fillRect(x-r,y-r,r*2,r*2)
}
function shadow(x,y,w){ellipse(ctx,x,y,w,w*.29,'#10261952');ellipse(ctx,x,y,w*.7,w*.175,'#1e252741')}
function ring(x,y,r,col){
 ctx.save();ctx.globalAlpha=.36+.14*Math.sin(t*3);
 ellipse(ctx,x,y,r,r*.34,null,col,1.8);
 ctx.globalAlpha=.72;
 ellipse(ctx,x,y,r*.84,r*.28,null,col,1);
 ctx.restore()
}
function tag(str,x,y,color){
 ctx.save();ctx.font='bold 13px KaiTi,serif';ctx.textAlign='center';ctx.textBaseline='middle';
 const w=ctx.measureText(str).width/2+11;
 if(!battle&&!street())x=clamp(x,cam.x+w+10,cam.x+W/zoom-w-10);
 ctx.fillStyle='#0a232adb';ctx.strokeStyle=color;ctx.lineWidth=.75;ctx.beginPath();ctx.moveTo(x-w-4,y);ctx.lineTo(x-w+2,y-10);ctx.lineTo(x+w-2,y-10);ctx.lineTo(x+w+4,y);ctx.lineTo(x+w-2,y+10);ctx.lineTo(x-w+2,y+10);ctx.closePath();ctx.fill();ctx.stroke();ctx.fillStyle=color;ctx.fillText(str,x,y+.6);ctx.restore()
}
function actor(o){
 let {type:i,x,y}=o,h=heightOf(o),b=Math.sin(t*2.6+x)*2;
 if(i===0){
  shadow(x,y,27);ring(x,y,30,'#fbffcb');ring(x,y,33,'#139988');
  tail11(x,y,h);walker(x,y,h);
  return
 }
 if(i===23)return realAnimal21(o);if(i===22)return wildPetDraw11(o);if(i===21){ring(x,y,31,'#ffec91');halo(x,y-25,49,'#ffe888a0');if(o.id===-81)villager8({x,y,who:1,size:78});else sprite(9,x,y,45);tag(label(o),x,y-96,'#ffeeaa');return}
 if(i>18)return resourceDraw(o);if(i>=13)return landmark(o,b);
 if(i===10||i===12){
  let col=i===12||opened()?'#9afff2':'#ffdc8b';ring(x,y,36,col);halo(x,y-8,49,col+'77');
  for(let k=0;k<9;k++){let f=(k/9+t*.52)%1;ellipse(ctx,x+Math.sin(k*5)*29,y-44*f,1,3,col)}
  tag(label(o),x,y+(Math.abs(x-state.p.x)<63&&Math.abs(y-state.p.y)<50?32:-53)+b,col);return
 }
 shadow(x,y,h*.4);
 if(i===9||i===11||i===8){let col=i===8?'#ffe372':'#90fcff';halo(x,y-h*.42,h,col+'af');ring(x,y,h*.54,col);
  for(let k=0;k<7;k++){let f=(k/7+.4*t)%1;ellipse(ctx,x+Math.cos(17*k)*h*.48,y-f*h*1.3,1.5,1.5,'#fffde2')}
 }
 let lift=i===6?8+b*2:0;
 sprite(i,x,y-lift,h+(enemy(o)?b:0),enemy(o)&&o.dx>0?-1:1);
 if(enemy(o)){
  alertMark(o,h);
  let u=(x-cam.x)*zoom,v=(y-h-13-lift-cam.y)*zoom;
  if(u>68*zoom&&u<W-68*zoom&&v>Math.min(110,H*.14)&&v<H-16&&dist(o,state.p)<370)
   tag((o.ai==='chase'?'追击 · ':behind(o)?'背袭 · ':'')+(weather8()===4&&i!==7?'雾灵':titles[i])+'  Lv.'+o.n,x,y-h-13-lift,i===7?'#ffae98':'#ffe9cc')
 }
 else if(i===9)tag('灵台',x,y-h-11,'#9dfff5')
}
function resize(){
 dirtyFrame=true;W=innerWidth;H=innerHeight;ratio=Math.min(devicePixelRatio||1,eco75?1:2,(eco75?1440:2400)/W);
 $('field').width=W*ratio;$('field').height=H*ratio;
 zoom=Math.max(W/1536,H/1024,Math.min(W/888,H/500),H/655);
 snap()
}
function targetCam(){return {x:clamp(state.p.x-W/zoom*.5,0,Math.max(0,1536-W/zoom)),y:clamp(state.p.y-H/zoom*.59,0,Math.max(0,1024-H/zoom))}}
function snap(){cam=targetCam()}
function scene(dt){
 camera12(dt);let q=targetCam(),a=1-Math.exp(-dt*10);cam.x+=(q.x-cam.x)*a;cam.y+=(q.y-cam.y)*a;
 ctx.save();ctx.scale(zoom,zoom);ctx.translate(-cam.x,-cam.y);ctx.drawImage(images[scenes[state.area]],0,0);surface12();landscape();ambience8(-1,state.p);lantern12(state.p,-1);printLayer12();
 if(path.length){
  ctx.beginPath();ctx.moveTo(state.p.x,state.p.y);for(let v of path)ctx.lineTo(v.x,v.y);
  ctx.setLineDash([3,8]);ctx.lineDashOffset=-t*24;ctx.lineWidth=3;ctx.strokeStyle='#fff6b5';ctx.shadowColor='#005552';ctx.shadowBlur=4;ctx.stroke();ctx.setLineDash([]);ctx.shadowBlur=0;
  let p=path.at(-1);ring(p.x,p.y,16+Math.sin(t*6)*3,'#fff9cc')
 }
 const visible=objects().filter(o=>o.x>cam.x-80&&o.x<cam.x+W/zoom+80&&o.y>=cam.y-10&&o.y<cam.y+H/zoom+150);
 visible.push({...state.p,type:0});
 for(const v of flora12[state.area])if(v.x>cam.x-40&&v.x<cam.x+W/zoom+40&&v.y>cam.y-30&&v.y<cam.y+H/zoom+50)visible.push(v);
 visible.sort((a,b)=>a.y-b.y).forEach(v=>v.grass?grass12(v):actor(v));
 canopies12(-1);atmosphere();
 ctx.restore();
}
function petals(){
 ctx.save();for(let i=0;i<66;i++){
  const f=(i*0.618+t*(.025+i%5*.006))%1,x=((i*.397+t*.02+Math.sin(f*8+i)*.025)%1)*W,y=H*f;
  ctx.globalAlpha=(.5+.4*Math.sin(t*2+i))*Math.sin(f*Math.PI);
  if(i%3){ellipse(ctx,x,y,2,2,'#fffac5')}
  else{ctx.save();ctx.translate(x,y);ctx.rotate(i+t*1.2);ellipse(ctx,0,0,2+Math.sin(t*3+i),5,['#ffcbdf','#ffac51','#d7caff','#8fe967','#8ee7ff','#ffffff','#ffd881'][state.area]);ctx.restore()}
 }ctx.restore()
}
const colors={4:'#ff7b65',5:'#ff7b65',6:'#ff7b65',7:'#ff4373',8:'#ffd567',9:'#52f6ff',10:'#fff0b0',11:'#8dfaa1',12:'#fff0b0'};
let radarAt=-1;
function render(dt){
 ctx.setTransform(ratio,0,0,ratio,0,0);
 if(!battle&&street())return drawTown8(dt);if(battle)combatDraw();else{scene(dt);climate8();if(t-radarAt>(eco75?.18:.09)){mapDraw();radarAt=t}}
 if(!eco75)petals();overlay75()
}
