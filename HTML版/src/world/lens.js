'use strict';
// 保存镜头参数，按完全相同的时刻重绘照片，不把图像数据写进存档。
function pose21(f){
 const i=f.i,j=species21[i][1],k=f.clock,phase=k*(.91+(i%4)*.11)+i,flight=j===1||j===2;
 const beat=Math.sin(phase*2.1),show=Math.max(0,beat),a=i>>1;
 const x=480+(flight?202:145)*Math.sin(phase)+28*Math.sin(phase*2.4);
 const floor=[461,442,464,474,439,438,471][a];
 const h=[204,201,191,233,260,216][j];
 const y=floor-h/2-(flight?72+48*beat:Math.pow(show,2)*[58,0,0,13,24,42][j]);
 return {x,y,h,j,phase,show,flight}
}
function grade21(f){
 const q=pose21(f),d=Math.hypot(q.x-f.x,q.y-f.y)*f.zoom;
 const aim=Math.round(45*clamp(1-Math.max(0,d-24)/250,0,1));
 const size=Math.round(20*clamp(1-Math.abs(q.h*f.zoom-292)/200,.12,1));
 const pose=Math.round(25*q.show),light=f.hour===species21[f.i][2]?10:4;
 return {aim,size,pose,light,value:Math.min(100,aim+size+pose+light)}
}
function patina21(c,f){
 const a=f.i>>1;
 c.fillStyle=['#ffe7aa15','#ededa108','#ff815225','#22266466'][f.hour];
 if(a!==2&&a!==4&&a!==6)c.fillRect(0,0,960,600);
 if(a===4||a===6)return;
 const snow=f.sky===2,rain=f.sky===1||f.sky===3,mist=f.sky===4;
 if(mist){const g=c.createLinearGradient(0,180,0,600);g.addColorStop(0,'#ddeeff46');g.addColorStop(1,'#ffffff09');c.fillStyle=g;c.fillRect(0,0,960,600)}
 if(rain){c.fillStyle='#23557424';c.fillRect(0,0,960,600)}
 for(let k=0;k<(rain?99:snow?68:32);k++){
  const x=(k*327.2+f.clock*(rain?155:25))%960,y=(k*137.2+f.clock*(rain?720:snow?65:20))%600;
  c.fillStyle=snow||rain?'#effbffb3':k%3?'#ffdf88a0':'#fffbdab8';
  c.beginPath();c.ellipse(x,y,rain?.8:1+k%3,rain?10:2+k%2,-.2,0,7);c.fill()
 }
}
function paint21(canvas,f,live){
 if(!canvas||!f)return;
 const c=canvas.getContext('2d'),a=f.i>>1,src=a<4?images.forest21:images.ruin21,q=pose21(f),z=f.zoom;
 c.save();c.fillStyle='#123a38';c.fillRect(0,0,960,600);
 const px=clamp(f.x,480/z,960-480/z),py=clamp(f.y,300/z,600-300/z);
 c.translate(480,300);c.scale(z,z);c.translate(-px,-py);
 c.drawImage(src,(a%2)*768+3,(Math.floor(a/2)%2)*512+6,762,498,0,0,960,600);

 const rect=crops21[q.j],h=q.h,w=h*rect[2]/rect[3];
 const floor=[461,442,464,474,439,438,471][a];
 c.fillStyle=q.flight?'#11293130':'#25170d55';
 c.beginPath();c.ellipse(q.x,floor-9,w*.38,w*.061,0,0,7);c.fill();
 c.translate(q.x,q.y);
 const flip=Math.cos(q.phase)>0;c.scale(flip?-1:1,1);
 c.rotate(q.flight?Math.cos(q.phase*2.1)*.18:Math.cos(q.phase*2.1)*.049);
 c.drawImage(images.wild21,...rect,-w/2,-h/2,w,h);c.restore();
 patina21(c,f);
 if(!live)return;
 const g=grade21(f),x=480+(f.x-px)*z,y=300+(f.y-py)*z;
 c.save();c.strokeStyle='#fff4ce66';c.lineWidth=1.4;
 for(const k of [1,2]){c.beginPath();c.moveTo(320*k,0);c.lineTo(320*k,600);c.moveTo(0,200*k);c.lineTo(960,200*k);c.stroke()}
 c.lineWidth=3;c.shadowBlur=6;c.shadowColor='#0b1837';c.strokeStyle=g.aim>=40?'#80ffcb':'#fff9cd';
 for(const j of [-1,1])for(const k of [-1,1]){
  c.beginPath();c.moveTo(x+68*j,y+98*k);c.lineTo(x+98*j,y+98*k);c.lineTo(x+98*j,y+68*k);c.stroke()
 }
 c.beginPath();c.arc(x,y,10,0,7);c.stroke();
 c.fillStyle='#051e26ba';c.fillRect(22,22,300,50);c.fillStyle='#fff0cb';c.font='24px serif';c.fillText(f.assist?'跟焦中　·　等它起身':g.value>=90?'此刻传神　·　快拍':g.aim<39?'点灵兽　·　移动焦框':'已对焦　·　留意姿态',35,55);
 c.fillStyle='#051e26bb';c.fillRect(732,22,205,50);c.fillStyle='#ffe8c3';c.fillText('姿态',745,55);c.fillStyle='#f3e6bf33';c.fillRect(809,41,110,10);c.fillStyle=q.show>.8?'#ffdc76':'#aedcc8';c.fillRect(809,41,110*q.show,10);
 c.restore()
}
function follow21(f){
 const p=pose21(f);f.x=p.x;f.y=p.y
}
function wildlifeTick21(dt){
 if(mode!=='lens21'||!focus21)return;
 const f=focus21;f.clock+=dt*(f.slow?.36:1);
 if(f.assist)follow21(f);
 paint21($('lens21'),f,true)
}
function reticle21(e){
 const cv=$('lens21');if(!cv||mode!=='lens21')return;
 const r=cv.getBoundingClientRect(),f=focus21,z=f.zoom,px=clamp(f.x,480/z,960-480/z),py=clamp(f.y,300/z,600-300/z);
 f.x=clamp(px+((e.clientX-r.left)*960/r.width-480)/z,40,920);f.y=clamp(py+((e.clientY-r.top)*600/r.height-300)/z,36,564);
 f.assist=false;buttons21()
}
function buttons21(){
 const f=focus21;
 for(const [name,label] of [['assist21',f.assist?'跟焦中':'自动跟焦'],['slow21',f.slow?'慢镜中':'慢镜'],['zoom21',f.zoom.toFixed(1)+'× 焦距']]){
  const b=document.querySelector('#panel [data-do="'+name+'"]');
  if(b){b.textContent=label;b.classList.toggle('green21',name==='assist21'?f.assist:name==='slow21'?f.slow:f.zoom>1)}
 }
}
function lens21(i){
 if(!species21[i])return;
 const q=species21[i];spread21=i>>1;
 focus21={i,clock:0,hour:light8(),sky:weather8(),x:480,y:300,zoom:1,assist:false,slow:false};
 modal('lens21','留影 · '+q[0],'<div class="lead14"><span>'+names[spread21]+' · '+hours8[light8()]+' · '+skies8[weather8()]+'</span><span>宜在'+hours8[q[2]]+'</span></div><canvas id="lens21" width="960" height="600"></canvas><p class="sub">点灵兽移动焦框，等姿态条变金时拍下。也可用方向键、空格或跟焦。</p><div class="actions">'+btn('zoom21','焦距')+btn('slow21','慢镜')+btn('assist21','自动跟焦')+btn('shutter21','拍下 · 空格',true)+btn('album21_'+spread21,'图册')+'</div>');
 const cv=$('lens21');cv.onpointerdown=e=>{cv.setPointerCapture(e.pointerId);reticle21(e)};
 cv.onpointermove=e=>{if(cv.hasPointerCapture(e.pointerId))reticle21(e)};
 buttons21();wildlifeTick21(0)
}
function shoot21(){
 const f=focus21;if(!f||mode!=='lens21')return;
 const g=grade21(f);if(g.aim<13){flash('焦点离得太远，点灵兽或试试自动跟焦');return}
 const i=f.i,l=photos21(),best=l.best[i];
 l.count++;f.score=g.value;
 const better=!best||best.score<f.score;
 if(better)l.best[i]={...f};
 photo21={...f};save();chime();page21(photo21,true,better)
}
function page21(f,latest=false,better=false){
 if(!f)return;
 photo21=f;spread21=f.i>>1;
 const q=species21[f.i],g=grade21(f),p=photos21().best[f.i];
 modal(latest?'taken21':'page21',q[0]+' · '+rating21(f.score)+' '+f.score+' 分','<canvas id="still21" width="960" height="600"></canvas><div class="eval21"><span>对焦 '+g.aim+'/45</span><span>大小 '+g.size+'/20</span><span>姿态 '+g.pose+'/25</span><span>时辰 '+g.light+'/10</span></div><p>'+(g.pose>=19?q[4]:g.aim<40?'试着对准灵兽身体中央。':g.size<16?'切换焦距，让它占画面高度的一半。':'等右上角姿态条变金再拍一次。')+'</p><p class="sub">'+(latest?(better?'已更新图册':'原片得分更高或相同，图册仍保留 '+p.score+' 分。可单独保存本张。'):names[spread21]+' · '+hours8[f.hour]+' · '+skies8[f.sky])+'</p><div class="actions">'+btn('savePic21','保存 PNG')+(latest?btn('retry21','再拍一次'):btn('depart21_'+f.i,'前往原地'))+btn('album21_'+spread21,'图册',true)+btn('close','回到旅途')+'</div>');
 paint21($('still21'),f,false)
}
function export21(){
 const f=photo21,cv=$('still21');if(!cv||!f)return;
 const a=document.createElement('a');a.download='云岫寻踪-'+names[f.i>>1]+'-'+species21[f.i][0]+'-'+f.score+'.png';a.href=cv.toDataURL('image/png');a.click()
}
