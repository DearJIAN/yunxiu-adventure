'use strict';
// 立绘以 512×1024 为坐标系。眼线、头饰、腰饰与衣料边界按各原画标定。
const faces=[];
const canvasOf=(w,h)=>Object.assign(document.createElement('canvas'),{width:w,height:h});
const rgb=i=>relic[i].color.match(/\w\w/g).map(x=>parseInt(x,16));
function folkIcon(n){
 return '<span aria-hidden="true" class="tile folk" style="background-position:'+n%4*100/3+'% '+Math.floor(n/4)*20+'%"></span>'
}
function marketIcon28(n){
 return '<span aria-hidden="true" class="tile market28" style="background-position:'+n%4*100/3+'% '+Math.floor(n/4)*100/3+'%"></span>'
}
function gearIcon(i){
 if(relic[i].loose&&relic[i].art>=24)return marketIcon28(relic[i].art-24);
 if(relic[i].loose)return folkIcon(relic[i].art);
 const n=relic[i].art;
 return '<span aria-hidden="true" class="tile wardrobe" style="background-position:'+n%12*100/11+'% '+Math.floor(n/12)*100/11+'%"></span>'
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
