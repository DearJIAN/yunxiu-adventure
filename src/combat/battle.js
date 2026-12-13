'use strict';
function endBattle(){
 if(battle?.o.outing14!=null||battle?.o.test13!=null||battle?.o.trial||battle?.o.mirror){state.hp=battle.before.hp;state.mp=battle.before.mp;state.herb=battle.before.herb;if(battle.before.items)state.items=[...battle.before.items]}
 $('fight').className='';battle=null;mode='field';$('fight').innerHTML='';grace=1.5;stop();save();hud()}
function retreat(lost){
 if(academy22())return classEnd22(false);if(battle?.o.stars19)return doneStar19(false,lost);if(battle?.o.sea16!=null)return finish16(false,lost);if(battle?.o.lesson15)return quitGuide15(false);
 if(battle?.o.outing14!=null)return settle14(false,lost);
 if(battle?.route13)return result13(false,lost);
 if(battle?.o.dragon)return dragonResult10(lost,!lost);
 if(battle?.o.ascend!=null){const h=battle.o.ascend;endBattle();cultivation(h);flash('试炼中止 · 材料保留');return}
 if(battle?.o.demo){endBattle();teamPanel();flash(lost?'试玩结束 · 已还原':'已退出试玩');return}
 if(battle?.o.mirror){endBattle();bag();flash(lost?'挑战失败 · 状态已还原':'已离开镜像');return}
 if(battle?.o.trial){endBattle();labPanel();flash(lost?'试战结束 · 本次未胜':'已离开试战');return}
 endBattle();travel(state.area);
 if(lost)modal('lost','暂避锋芒','<p>已在本境入口恢复。保留已获经验与装备。</p><p class="sub">敌人每三次行动发动重击，防御可减伤并恢复神。<br>还可以先去支路找宝箱，换上更强的装备。</p>'+btn('close','重新出发',true))
}
function victory(){
 if(academy22())return classEnd22(true);if(battle.o.stars19)return doneStar19(true);if(battle.o.sea16!=null)return finish16(true);if(battle.o.lesson15)return quitGuide15(true);
 if(battle.o.outing14!=null)return settle14(true);
 if(battle.route13)return result13(true);
 if(battle.o.dragon)return dragonResult10();
 if(battle.o.ascend!=null){const h=battle.o.ascend;endBattle();promote9(h);return}
 if(battle.o.demo){endBattle();teamPanel();chime();flash('试玩胜利 · 已还原');return}
 if(battle.o.mirror){
  const prize=24+Math.min(40,state.lv*4);state.dust+=prize;endBattle();chime();bag();flash('镜像已破 · 星砂 +'+prize);return
 }
 if(battle.o.trial){endBattle();labPanel();chime();flash('试战胜利 · 已恢复战前状态');return}
 const {o,boss,foes,allies}=battle;const grade=summary10(battle);record10(battle);mastery22(battle);
 for(const a of allies){
  const hp=a.hp||Math.ceil(a.max*.2),mp=Math.min(a.cap,a.mp+12);
  state.loss[a.id]=[a.max-hp,a.cap-mp];
  if(a.id===state.hero){state.hp=hp;state.mp=mp}
 }if(!o.rescue&&!o.chapter9)recordDefeat(o);const story=tale();if(o.fog){story.fog=true;state.dust+=20}if(story.hunting&&story.hunt<3){story.hunt++;if(story.hunt===3){stock().cash+=125;story.hunting=false}}
 for(const a of allies){state.affinity4[a.id]=Math.min(99,state.affinity4[a.id]+1);state.sword4[a.id]+=boss?6:2}
 state.life.cash+=boss?180:18+o.n*4;state.life.fights++;state.life.kills[o.type-4]++;
 state.dust+=boss?120:30;let xp=boss?200:32+o.n*14,prev=state.lv;state.xp+=xp;gain9(xp);
 while(state.xp>=need()&&state.lv<99){state.xp-=need();state.lv++;restore()}
 state.xp=Math.min(need()-1,state.xp);if(!o.chapter9&&boss&&state.area===2)state.won=true;
 const reward=o.type===4||o.type===6;if(reward)state.herb++;
 
 endBattle();chime();if(o.rescue)return rescue8();if(o.chapter9)return finish9()
 const rows=[['经验','+'+xp],['铜钱','+'+(boss?180:18+o.n*4)],['星砂','+'+(boss?120:30)]];
 if(o.fog)rows.push(['雾灵星砂','+20']);
 if(story.hunt===3&&!story.paid){story.paid=true;rows.push(['悬赏达成','+125 钱'])}
 if(reward)rows.push(['凝露丹','× 1']);
 rows.push(['同行好感','+1'],['剑意','+'+(boss?6:2)]);
 modal('win',boss?state.area===2?'天门重开':'镇守已破':'战斗胜利',grade
  +'<p>'+(o.ambush?'背袭先手 · ':'')+'击败 '+titles[o.type]+(foes.length>1?'等 '+foes.length+' 只':'')+'</p>'
  +'<div class="settle4">'+rows.map(([k,v])=>'<div><span>'+k+'</span><b>'+v+'</b></div>').join('')+'</div>'
  +(prev<state.lv?'<h3 class="mint">境界提升　Lv. '+prev+' → Lv. '+state.lv+'</h3><div class="sub">精、神已回满　·　攻击 '+atk()+'　防御 '+def()+'</div>':'<div class="sub">距离升级还需 '+(need()-state.xp)+' 点经验</div>')
  +(!boss?'<div class="sub">普通怪物将在野外探索 75 秒后重现</div>':'')
  +(prev<3&&state.lv>=3?'<p class="gold">全员领悟绝技 · 天河落等</p>':'')
  +'<div class="actions">'+btn(boss&&state.area===2?'finish':'close',boss&&state.area===2?'查看结局':'继续探索',true)+'</div>')
}
function rushSound(low=false){
 if(!musicOn||!ac||ac.state!=='running')return;
 const length=low?.34:.25,n=Math.round(ac.sampleRate*length),buffer=ac.createBuffer(1,n,ac.sampleRate),data=buffer.getChannelData(0);
 for(let i=0;i<n;i++)data[i]=(Math.random()*2-1)*Math.sin(Math.PI*i/n);
 const noise=ac.createBufferSource(),filter=ac.createBiquadFilter(),gain=ac.createGain();
 noise.buffer=buffer;filter.type='bandpass';filter.frequency.setValueAtTime(low?850:4100,ac.currentTime);filter.frequency.exponentialRampToValueAtTime(low?80:350,ac.currentTime+length);gain.gain.value=low?.4:.14;
 noise.connect(filter);filter.connect(gain);gain.connect(fx12());noise.start()
}
// 逐姿态标定角色中心和脚底，单位为图集像素。
const heroRects=[[19,0,337,371,193],[368,70,419,296,630],[829,30,427,322,1085],[10,381,330,363,214],[392,445,480,314,601],[883,466,376,286,1049],[13,744,363,479,211],[403,880,382,343,610],[800,871,448,332,1012]];
const monsterRects=[[28,57,354,275],[410,70,278,263],[699,105,361,219],[1066,68,378,253],[10,382,376,270],[388,388,284,269],[685,359,365,328],[1053,368,390,305],[29,716,333,315],[391,701,310,285],[705,705,351,320],[1063,692,370,338]];
const spellRects=[[0,0,410,366],[412,0,420,371],[839,0,415,375],[1,399,389,323],[391,397,438,321],[831,384,423,346],[30,742,319,446],[365,751,470,441],[844,742,410,445]];
const sat=n=>clamp(n,0,1),smooth=n=>sat(n)**2*(3-2*sat(n)),phase=(a,l,r)=>smooth((a-l)/(r-l)),windowFx=(a,l,r,d=.15)=>phase(a,l,l+d)*(1-phase(a,r-d,r));
function stamp(img,r,x,y,w,h,opacity=1,angle=0,add=false){
 if(opacity<=0)return;
 ctx.save();ctx.translate(x,y);ctx.rotate(angle);ctx.globalAlpha=sat(opacity);
 if(add)ctx.globalCompositeOperation='screen';
 ctx.drawImage(img,r[0],r[1],r[2],r[3],-w/2,-h/2,w,h);ctx.restore()
}
function magic(i,x,y,w,h,opacity=1,rot=0){stamp(images.spells,spellRects[i],x,y,w,h,opacity,rot,true)}
// 同一八方向索引驱动静止姿态、步行动画和两张地图。
// 运行时调色只作用于精灵衣料与剑光，缓存每套穿戴的渲染帧。
const frameBank=new Map();
const ladyRects=[[13,0,343,375,193],[356,77,408,289,620],[800,26,439,330,1071],[8,379,336,361,212],[351,442,498,314,599],[852,456,405,314,1034],[11,740,352,482,204],[387,870,391,354,607],[792,862,451,343,1009]];
function avatarFrame(i,action,hero=state.hero,wear=state.wear){
 const fem=hero%2,key=[hero,...wear,action,i].join('/');
 if(frameBank.has(key))return frameBank.get(key);
 let img=images[(action?['hero','linhero','hanfight','zhaofight']:['steps','girlwalk','hanwalk','zhaowalk'])[hero]];
 const w=img.width/3,h=img.height/5,r=action?[heroRects,ladyRects,mageRects12,emberRects12][hero][i]:[Math.round(i%3*w),Math.round(Math.floor(i/3)*h),Math.floor(w),Math.floor(h)];
 const cv=document.createElement('canvas');cv.width=r[2];cv.height=r[3];
 const c=cv.getContext('2d');c.drawImage(img,r[0],r[1],r[2],r[3],0,0,cv.width,cv.height);
 shadeSprite(c,cv,action,hero,wear)
 if(frameBank.size>=72)frameBank.delete(frameBank.keys().next().value);
 const result={cv,r};frameBank.set(key,result);return result
}
function walker(x,y,h){
 const heading=turning12(),row=Math.abs(4-heading),flip=heading>4?-1:1,cycle=Math.floor(walkTime*(walkingFast12()?15:10))%4;
 const i=row*3+(walking?[1,0,2,0][cycle]:0);
 const {cv}=avatarFrame(i,false);
 ctx.save();ctx.translate(x,y+3-(walking?cycle%2?0:3:Math.sin(t*2)*.95));ctx.scale(flip,walking?1:1+Math.sin(t*2.7)*.009);
 cape12(ctx,h,state.hero,row,walkingFast12());
 if(walkingFast12())ctx.rotate(row!==0&&row!==4?.069:0);
 const shift=[.012,.066,.105,.085,.018][row];
 if(heading<=2||heading>=6)floatingBlade(ctx,-h*.38,-h*.51,h*.49,-.9);
 ctx.drawImage(cv,-h*(.5+shift),-h,h,h);
 if(heading>2&&heading<6)floatingBlade(ctx,-h*.38,-h*.51,h*.49,-.9);ctx.restore()
}
function fighter(i,x,y,u,alpha=1,hero=state.hero){
 const {cv,r}=avatarFrame(i,true,hero,state.builds[hero]),s=u/366;
 stamp(cv,[0,0,cv.width,cv.height],x+(r[0]+r[2]*.5-r[4])*s,y-r[3]*s*.5,s*r[2],s*r[3],alpha)
}
function beast(i,kind,x,y,h,alpha=1){
 if(i<0){sprite(kind,x,y,h);return}
 let r=monsterRects[4*i+kind-4],size=h*[.79,1,1.02][i];
 stamp(images.beasts,r,x,y-size*.5,size*r[2]/r[3],size,alpha)
}
function bursts(x,y,u,d,col){
 if(d<0||d>.52)return;
 ctx.save();ctx.globalCompositeOperation='lighter';ctx.fillStyle=col;
 for(let i=0;i<38;i++){
  const a=2.39996*i,r=u*(.4+.8*((i*13)%37)/37)*(1-Math.exp(-d*6)),k=1-sat(d/.52);
  ctx.globalAlpha=k;ctx.beginPath();ctx.ellipse(x+Math.cos(a)*r,y+Math.sin(a)*r*.75+d*d*u,u*.033*k,u*.007,a,0,Math.PI*2);ctx.fill()
 }ctx.restore()
}
