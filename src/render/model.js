'use strict';
// 立绘以 512×1024 为坐标系。眼线、头饰、腰饰与衣料边界按各原画标定。
const faces=[],tiles=new Map();
const canvasOf=(w,h)=>Object.assign(document.createElement('canvas'),{width:w,height:h});
const rgb=i=>relic[i].color.match(/\w\w/g).map(x=>parseInt(x,16));
function trimInfo(i){
 let j=gear[i][1],a=relic[i].type,idx=j===0?a:j<3?j*4+Math.min(2,a):(j-3)*3+Math.min(2,a);
 return {idx,kind:j>2?'finery':'items',cols:j>2?3:4}
}
function gearIcon(i){
 let {idx,kind,cols}=trimInfo(i);
 return '<span aria-hidden="true" class="tile '+kind+'" style="background-position:'+idx%cols*100/(cols-1)+'% '+Math.floor(idx/cols)*50+'%;filter:hue-rotate('+relic[i].turn+'deg)"></span>'
}
function jewel(i){
 if(!tiles.has(i)){
  let {idx,kind,cols}=trimInfo(i),img=images[kind],size=img.width/cols,cv=canvasOf(320,320),c=cv.getContext('2d');
  c.filter='hue-rotate('+relic[i].turn+'deg)';c.drawImage(img,idx%cols*size,Math.floor(idx/cols)*size,size,size,0,0,320,320);tiles.set(i,cv)
 }
 return tiles.get(i)
}
function initWard(){
 faces.push(assets.face);
 for(let j=1;j<4;j++){
  const cv=canvasOf(192,192),c=cv.getContext('2d');c.fillStyle=['','#3e394c','#28435a','#613329'][j];c.fillRect(0,0,192,192);
  c.drawImage(j===1?images.lin:images.pair,...[null,[188,2,212,212],[245,6,258,258],[819,37,267,267]][j],0,0,192,192);faces.push(cv.toDataURL())
 }
}
function shadeSprite(c,cv,action,hero=state.hero,wear=state.wear){
 let px=c.getImageData(0,0,cv.width,cv.height),a=px.data,inks=wear.map(rgb);
 for(let i=0;i<a.length;i+=4){
  if(a[i+3]<34)continue;
  let r=a[i],g=a[i+1],b=a[i+2],l=.3*r+.47*g+.23*b,y=Math.floor(i/4/cv.width)/cv.height;
  let col=null,f=.85,v=l;
  if(hero>=2){
   if(y>.43&&(hero===2?b-r>7&&g-r>0:r>g*1.75&&g>b*.82&&g<114)){
    col=inks[1];f=wear[1]===suits[hero===2?6:7].ids[1]?.09:.49;v*=1.08
   }else if(y>.84&&l<86){col=inks[4];f=.22}
  }else if(g>r+15&&g>b+15&&g>110&&action){col=inks[0];v*=1.25}
  else if(r>g*1.55&&r>b*1.4&&r>95&&y<.77){col=inks[5];v*=1.7}
  else if(y<.2&&(g>r+12||r>b*1.35&&g>b*1.13)){col=inks[3];v*=1.3}
  else if(!action&&y>.81&&l<145){col=inks[4];v*=1.6}
  else if(hero>1&&y<.58&&l<112&&b>=r*.9&&g<r*1.18){
   col=hero===2?[206,223,255]:[246,88,45];v=(l*1.45+44);f=.93
  }else if(y>.33&&(g>r+12&&g>=b-10||l>103&&Math.abs(r-g)<20&&Math.abs(g-b)<33)){
   col=y>.54&&y<.64&&g>r+15?inks[2]:inks[1];f=wear[1]===1?.15:.8
  }
  if(col)for(let k=0;k<3;k++)a[i+k]=a[i+k]*(1-f)+v*(.16+col[k]/250)*f
 }
 c.putImageData(px,0,0)
}
function floatingBlade(c,x,y,h,angle){
 const i=state.wear[0];c.save();c.translate(x,y);c.rotate(angle);
 if(stage(i)||relic[i].q>3||piece11(i)?.star){
 c.shadowBlur=6+stage(i)*5;c.shadowColor=piece11(i)?.star?'#ffdb5e':relic[i].color;
 if(piece11(i)?.star)for(let a=0;a<6;a++)ellipse(c,Math.cos(t*2+a*1.047)*h*.43,Math.sin(t*2+a*1.047)*h*.43,1.7,2.6,'#ffe38d')
 }
 c.drawImage(jewel(i),-h*.42,-h*.42,h*.84,h*.84);c.restore()
}
let mannequin;
function rig(){
 let hero=state.hero,[sword,dress,gem,hat,shoe,cape]=state.wear;
 let key=[hero,...state.wear].join(':');
 if(mannequin?.key===key)return mannequin;
 let variant=Math.min(relic[dress].type,2),dx=hero===1?[0,-8,-11][variant]:hero===0?[0,3,6][variant]:0;
 let cv=canvasOf(512,1024),c=cv.getContext('2d');
 if(hero===1){
  const start=[0,480,978][variant],w=[479,498,558][variant];
  c.drawImage(images.lin,start,0,w,1024,0,0,Math.min(512,w),1024)
 }else if(hero===0){
  const start=[0,504,1022][variant],w=[503,516,514][variant];
  c.drawImage(images.outfits,start,0,w,1024,start-variant*512,0,w,1024)
 }
 else c.drawImage(images.pair,(hero-2)*627,0,627,1254,0,0,512,1024);
 let eyes=[[[301,121,21],[331,126,13]],[[313,119,19],[342,123,12]],[[329,121*.816,17],[350,103,10]],[[304,121,18],[327,127,11]]][hero];
 let crown=[[277,43],[247,55],[284,43],[244,92]][hero],pendant=[[348,393],[368,373],[371,365],[352,358]][hero];
 let data=c.getImageData(0,0,512,1024),a=data.data;
 let cloth=rgb(dress),boot=rgb(shoe),mantle=rgb(cape),strong=dress>=19||hero>=2;
 for(let j=0;j<a.length;j+=4){
  if(a[j+3]<20)continue;
  const x=j/4%512-dx,y=Math.floor(j/2048),r=a[j],g=a[j+1],b=a[j+2],light=(r*.29+g*.51+b*.2);
  let color=null,m=.8,l=light;
  const gold=r>b*1.32&&g>b*1.12&&g>90,skin=r>g&&g>b&&r-g<85&&r>154;
  if(y>=(hero<2?846:815)&&((x>=(hero===1?114:hero<2?130:147)&&x<(hero===1?236:hero<2?212:218))||(x>=(hero===1?293:hero<2?306:335)&&x<465))&&(y>921||light<102)){
   color=boot;l=light*1.36+21;m=gold?.18:.87
  }else if(hero===0&&r>g*1.65&&r>b*1.5&&(y<221||x<200&&y<710)||hero===1&&x<211&&r>g*1.14&&b>g*1.04&&r>140&&y<760){
   color=mantle;l=light*1.35;m=.87
  }else if(strong&&y>174&&!(skin&&y<237&&x>259&&x<380)&&!(skin&&y>443&&y<549&&(x<260||x>383))&&!gold){
   if(y<436&&x<(hero===3?202:212)-Math.max(0,y-221)*.28||hero===1&&y<435&&x<202&&r>b*.73&&b>g&&light<114)continue;
   color=cloth;m=.84;
   if(dress===1)color=[224,235,218];
   l=light*(hero===3||variant===2&&hero<2?1.47:1.03);
   if(hero===3&&light<50)m=.5
  }
  if(color)for(let k=0;k<3;k++)a[j+k]=a[j+k]*(1-m)+m*(l*(.1+color[k]/247)+Math.max(0,l-193)*.54)
 }
 c.putImageData(data,0,0);
 mannequin={key,cv,dx,eyes,crown,pendant};return mannequin
}
function cloak(c,i,wave){
 // 随风摆动的外层披帛。多条绲边与同一组曲线共用锚点。
 let col=relic[i].color,tail=700+relic[i].type*44;
 c.save();
 let g=c.createLinearGradient(-90,250,300,590);
 for(let [x,v] of [[0,'#142239'],[.18,col],[.32,'#182635'],[.52,col],[.88,'#142434']])g.addColorStop(x,v);
 let shape=(d)=>{let p=new Path2D();p.moveTo(292,200);p.bezierCurveTo(115,214,140,414,-28+wave+d,523);p.bezierCurveTo(-98+wave+d,579,-25+wave+d,642,-105+wave+d,tail);p.bezierCurveTo(72,tail-108,127,tail+24,329,464);p.lineTo(365,235);p.closePath();return p};
 let p=shape(0);c.fillStyle=g;c.fill(p);c.clip(p);c.strokeStyle='#ffe6a7';c.lineWidth=6;c.stroke(p);c.lineWidth=2;c.stroke(shape(12));
 for(let a=1;a<7;a++){c.globalAlpha=.17;c.strokeStyle=a%2?col:'#080d1c';c.lineWidth=6+a*2;c.stroke(shape(a*23))}
 c.restore()
}
function drawModel(){
 let el=$('figure');if(!el)return;
 const c=el.getContext('2d'),{cv,dx,eyes,crown,pendant}=rig(),[weapon,dress,gem,hat,shoe,cape]=state.wear;
 c.clearRect(0,0,el.width,el.height);c.save();c.translate(173,42);
 const breath=Math.sin(t*2.1),wind=Math.sin(t*1.75),shift=breath*5;
 ellipse(c,275,995,196,19,'#071c22a0');
 for(let i=0;i<2;i++)ellipse(c,275,995,226+i*15,29+i*7,null,i?'#ffebb398':'#f4e4c25e',2);
 cloak(c,cape,wind*20);
 // 头部和上身缓慢起伏，发丝、衣摆各用独立风相，足底保持固定。
 c.save();c.translate(0,shift);c.scale(1,1-shift/1000);
 for(let y=0;y<1024;y+=4){
  let hair=windowFx(y,48,493,130),skirt=windowFx(y,478,932,138);
  let sway=hair*(13*Math.sin(t*2.4-y*.011)+6*wind)+skirt*15*Math.sin(t*2-y*.008);
  const split=204+dx;
  c.drawImage(cv,0,y,split,4,sway,y,split-sway,4);
  c.drawImage(cv,split,y,512-split,4,split,y,512-split+skirt*6*wind,4)
 }
 const blink=Math.max(0,1-Math.abs((t+.9)%3.85-1.65)/.126);
 if(blink>0)for(let [x,y,w] of eyes){
  x+=dx;c.save();c.translate(x,y);c.rotate(.14);c.beginPath();c.ellipse(0,0,w*.66,6.4,0,0,7);c.clip();
  c.fillStyle='#f6c9b0';c.fillRect(-w,-8,w*2,17);
  if(blink<.88)c.drawImage(cv,x-w*.64,y-6,w*1.28,13,-w*.64,-6+blink*7,w*1.28,13*(1-blink));
  c.strokeStyle='#432333';c.lineWidth=1.9;c.beginPath();c.moveTo(-w*.59,-3+blink*4);c.quadraticCurveTo(0,-9+blink*16,w*.5,-2+blink*4);c.stroke();c.restore()
 }
 for(let [i,[x,y],w,h,turn] of [[hat,crown,112,88,-.17],[gem,pendant,70,98,.08*wind]]){
  c.save();c.translate(x+dx,y);c.rotate(turn);c.shadowBlur=6;c.shadowColor='#221914';c.drawImage(jewel(i),-w*.5,i===hat?-h*.5:-21,w,h);c.restore()
 }
 c.restore();
 floatingBlade(c,551,467+wind*14,473,-.642+.032*breath);
 const anchors=[[550,472,62,260],[288,503,176,321],[pendant[0]+dx,pendant[1]+26,46,63],[crown[0]+dx,crown[1],73,52],[268,966,151,39],[46,539,98,182]];
 state.wear.forEach((i,j)=>{
  let star=piece11(i)?.star,n=Math.max(stage(i),star||0,relic[i].q>=4?1:0);if(!n)return;
  let [x,y,w,h]=anchors[j],color=star?'#ffcb65':relic[i].q>=4?relic[i].color:['','#90fff4','#ce9aff','#ffd169'][n];
  c.save();c.translate(x,y);c.globalCompositeOperation='lighter';
  c.shadowColor=color;c.shadowBlur=12;c.strokeStyle=color;c.fillStyle='#fff4b6';c.globalAlpha=.48+.15*Math.sin(t*3+j);
  if(j===0)c.rotate(.15);if(j===3){c.translate(-9,-18);h=43}
  for(let b=0;b<n;b++){
   c.lineWidth=2+b;c.beginPath();c.ellipse(0,0,w+b*9,h+b*8,0,t*2+b*2,t*2+b*2+1.7);c.stroke()
  }
  c.shadowBlur=0;
  for(let b=0;b<n*9;b++){let a=t*(.7+b%3*.3)+b*2.4;let X=(w+15*Math.sin(a*5))*Math.cos(a),Y=h*Math.sin(a);ellipse(c,X,Y,2.3,4,color);if(n===3&&b%3===0){ellipse(c,X,Y,9,1.7,'#fffbe4');ellipse(c,X,Y,1.7,11,'#fffbe4')}}
  c.restore()
 });
 c.restore()
}
