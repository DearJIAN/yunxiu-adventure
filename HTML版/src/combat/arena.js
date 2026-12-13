'use strict';
const onDuty=b=>!b.actor.foe&&!b.fx&&!b.auto;
const portraitOf=u=>u.star19!=null?logo19(u.star19):u.sea16!=null?fig16(u.sea16+3):u.local14!=null?companionIcon14(u.local14):u.guardian13?'<i class="mobFace" style="background-image:var(--guardians);background-position:'+(u.guardian13===4?'0':'100')+'% 46%;background-size:200% auto"></i>':u.dragon?'<i class="mobFace drake10"></i>':u.foe?'<i class="mobFace" style="background-position:'+(u.type-4)*100/3+'% 50%"></i>':'<img src="'+faces[u.id]+'">';
const badges=u=>[u.mark10!=null?['雷','风','水','火','土','冰'][u.mark10]+'印':'',u.block?'守':'',u.pierce?'破甲':'',u.counter?'反击':'',u.shield?'盾'+u.shield:'',...Object.keys(namesFx).map(k=>u.status[k]?namesFx[k]+u.status[k]:'')].filter(Boolean).join(' ');
function arenaSize(){
 const small=W<680&&H>W,short=H<510;
 const floor=small?H-Math.min(305,H*.39):H-Math.min(235,H*.265);
 const top=small?135:Math.min(H*.19,164),span=floor-top;
 const unit=Math.min(span*.36,W*(small?.233:.166));
 const pt=u=>{
  if(battle.drake&&u.foe){
   if(u.dragon)return {x:W*(small?.704:.73),y:top+span*(small?.66:.83),h:Math.min(span*(small?.48:.73),W*(small?.51:.38))};
   return {x:W*(u.i===1?(small?.51:.545):(small?.83:.89)),y:top+span*.99,h:unit*.67}
  }
  let n=battle.foes.length;
  const groups=[[],[[.75,.76]],[[.69,.60],[.84,.90]],[[.63,.77],[.844,.55],[.83,.975]],[[.63,.55],[.86,.55],[.58,.97],[.81,.97]],[[.724,.96],[.62,.53],[.85,.53],[.538,.96],[.91,.96]]];
  let [x,y]=(u.foe?groups[n]:[[.31,.76],[.126,.57],[.15,.98]])[u.i];
  if(small&&u.foe&&n===5){
   [x,y]=[[.72,.69],[.55,.39],[.87,.39],[.55,.99],[.87,.99]][u.i]
  }
  if(small&&!u.foe){[x,y]=[[.333,.69],[.16,.42],[.16,.98]][u.i]}
  const h=unit*(u.foe?(n===1?1.25:n===5?.77:.86)*(u.king?1.16:1):1.04);
  return {x:x*W,y:top+span*y,h}
 };
 return {small,short,pt,unit,floor,top}
}
function fightUI(){
 const b=battle;if(!b)return;
 const u=b.actor,enabled=onDuty(b),order=forecast(b),{pt,small,unit}=arenaSize(),el=$('fight');
 const line=order.map((x,i)=>'<span class="'+(x.foe?'hostile':'friendly')+'" title="'+x.name+' · 身法 '+x.spd+'">'+portraitOf(x)+'</span>').join('');
 const enemies=b.foes.filter(living).map(x=>{
  const p=pt(x),heavy=intent(x,x!==u||!!b.fx).heavy;
  return '<button data-enemy="'+x.id+'" class="target '+(b.focus===x?'aim':'')+'" style="left:'+p.x+'px;top:'+(p.y-p.h*(x.star19!=null||x.sea16!=null||x.guardian13||x.local14!=null?1.19:1))+'px;height:'+(p.h*(x.star19!=null||x.sea16!=null||x.guardian13||x.local14!=null?1.19:1))+'px;width:'+Math.max(p.h*.94,small?65:82)+'px"><span class="tag">'+elText(x.el)+' '+x.name+'<small> '+x.n+'</small><i><i style="width:'+x.hp/x.max*100+'%"></i></i><em>'+(heavy?'蓄力 ': '')+badges(x)+'</em></span></button>'
 }).join('');
 const friends=b.allies.map(x=>'<button data-friend="'+x.id+'" class="member '+(x===u?'acting ':'')+(b.pending&&candidates(b.pending).includes(x)?'assist':'')+'"><img src="'+faces[x.id]+'"><span>'+x.name+' '+elText(x.el)+'<small>'+(x.hp?roles[x.id]:'倒下')+'</small><i><i style="width:'+x.hp/x.max*100+'%"></i></i><i class="spirit"><i style="width:'+x.mp/x.cap*100+'%"></i></i><em>'+x.hp+'/'+x.max+'　<span>'+x.mp+'/'+x.cap+'</span></em></span><b>'+badges(x)+'</b></button>').join('');
 const caster=u.foe?order.find(x=>!x.foe)||b.allies[0]:u;
 const pool=learnedSkills(caster.id);
 const menu=enabled?b.menu:null;
 const row=(s,ref)=>{
  const reason=blocked(s,caster),mult=s.power&&s.target!=='all'?factor(s.el,b.focus.el):1;
  const tag=mult>1?' · <b class="gold">克制</b>':mult<1?' · <small style="color:#ff9e8a">受阻</small>':'';
  return '<button data-skill="'+ref+'" '+(!enabled||reason?'disabled':'')+' class="skillRow'+(s.ult?' ult':'')+(b.pending===s?' casting':'')+'" style="--light:'+spiritColors[s.el]+'">'+glyph(s.icon)
   +'<span><b>'+s.name+(s.ult?' <small>绝技</small>':'')+'</b><small>'+s.desc+'</small></span>'
   +'<em>'+(reason||(powerVal(s)?'威力 '+powerVal(s):'辅助')+'<br>'+elText(s.el)+' '+(state.mana||b.o.demo?'∞':s.cost)+' 神'+tag)+'</em></button>'
 };
 let menuHtml='';
 if(menu==='skill'){
  menuHtml='<div class="skillMenu"><h3>'+people[caster.id]+' · 专属技能</h3>'+pool.exclusive.map((s,i)=>row(s,'x'+i)).join('')+'</div>'
 }else if(menu==='arts'){
  const el=b.menuEl??affinity[caster.id];
  const tabs=disciplines.map((n,i)=>'<button data-el="'+i+'" class="'+(i===el?'sel':'')+'" style="--el:'+spiritColors[i]+'">'+n+'系<small>'+pool.arts.filter(s=>s.el===i).length+'/4</small></button>').join('');
  const list=pool.arts.filter(s=>s.el===el);
  menuHtml='<div class="skillMenu"><h3>五行仙术</h3><div class="elTabs">'+tabs+'</div>'
   +(list.length?list.map(s=>row(s,'a'+s.art4)).join(''):'<p class="sub">尚未领悟'+disciplines[el]+'系仙术 · 在队伍面板的五行仙术中领悟</p>')+'</div>'
 }else if(menu==='item'){
  const cat=b.itemCat4||'all',tabs=[['all','全部'],['heal','回复'],['buff','辅助'],['throw','投掷'],['food','吃食'],['odd','奇门']].map(([k,n])=>'<button data-icat="'+k+'" class="'+(k===cat?'sel':'')+'">'+n+'</button>').join('');
  const bList=battleItems4(),list=bagItems.filter(it=>bList[it.id]&&(cat==='all'||it.cat===cat)&&itemCount4(it.id)>0);
  const rows=list.map(it=>{
   const sp=bList[it.id],reason=blocked(sp,caster),mult=sp.power&&sp.target!=='all'?factor(sp.el,b.focus.el):1;
   return '<button data-item="'+it.id+'" '+(!enabled||reason?'disabled':'')+' class="skillRow'+(b.pending===sp?' casting':'')+'" style="--light:'+spiritColors[sp.el]+'">'+itemIcon4(it.id)
    +'<span><b>'+it.name+' <small>×'+itemCount4(it.id)+'</small></b><small>'+it.desc+'</small></span>'
    +'<em>'+itemCats4[it.cat]+'<br>'+(reason||elText(sp.el)+(mult>1?' · 克制':''))+'</em></button>'
  }).join('');
  menuHtml='<div class="skillMenu"><h3>行囊物品</h3><div class="elTabs">'+tabs+'</div>'+(rows||'<p class="sub">此类物品已用完 · 可在云桥镇药铺或市集补给</p>')+'</div>'
 }
 const totalItems=bagItems.reduce((n,it)=>n+(it.id<12||it.battle?itemCount4(it.id):0),0);
 const items=[['attack','普攻','+8神',blocked(normal,caster)],['skill','技能',pool.exclusive.length+'式',0],['arts','仙术',pool.arts.length+'式',0],
  ...(b.o.demo?[]:[['joint','合击','V',!joint10.some(s=>!jointReason(activeJoint10(s)))]]),
  ['item','物品','×'+totalItems,!totalItems],['guard','防御','+18神',blocked(guard,caster)],['retreat','撤离','Esc',0]];
 const cmdbar='<div class="wheel"><div class="wheelRing"></div><img class="wheelFace" src="'+faces[caster.id]+'">'
  +items.map(([k,label,sub,dis],i)=>{
    const a=(-90+i*360/items.length)*Math.PI/180;
    const x=50+37*Math.cos(a),y=50+37*Math.sin(a);
    const attr=k==='retreat'?'data-ui="retreat"':'data-cmd="'+k+'"';
    const mark={attack:'攻',skill:'技',arts:'术',joint:'合',item:'物',guard:'防',retreat:'退'}[k];
    return '<button '+attr+' '+(!enabled||dis?'disabled':'')+' class="wheelBtn '+(menu===k?'sel':'')+'" style="left:'+x+'%;top:'+y+'%" title="'+label+' '+sub+'"><i>'+mark+'</i><b>'+label+'</b><small>'+sub+'</small></button>'
  }).join('')+'</div>';
 const summary=b.pending?'请选择高亮队友 · '+b.pending.name:b.fx||u.foe||b.auto?b.log:academy22()&&!b.artsUsed22?'先施展心诀 · '+tests22[b.o.class22]:caster.name+'　·　'+roles[caster.id]+'　<span>身法 '+caster.spd+'</span>'+(['','　·　雨天水系 +15%','　·　雪天水系 +10% 火系 −10%','　·　雷暴雷系 +35%','　·　雾'][weather8()]||'');
 el.className=b.fx?.s.ult?'cinematic':'';
 el.innerHTML='<header><div class="bout"><strong>'+(academy22()?"演武 · "+heart22[b.o.class22].name:b.o.stars19?floors19[climb19().floor]+" · 星阙":b.o.sea16!=null?foe16[b.o.sea16]:b.o.outing14!=null?seasons14[b.o.outing14].site:b.route13?stages13[+(b.route13.id>=5)]:b.o.dragon?(b.o.rehearse?'寒渊 · 演练':'寒渊湖'):b.o.ambush&&b.round<=3?'背袭 · 先手':b.o.demo?'三打五 · 试玩':b.o.ascend!=null?'问心劫':b.o.trial?'试炼场':b.o.mirror?'镜像挑战':names[state.area])+'</strong><small>第 '+b.round+' 手　·　敌方 '+b.foes.filter(living).length+' / '+b.foes.length+'</small></div><div class="queue">'+line+'</div><div class="controls"><button data-ui="guide">战诀</button><button data-ui="auto" class="'+(b.auto?'on':'')+'">'+(b.auto?'自动中':'自动')+'</button><button data-ui="speed">'+b.speed+'×</button></div></header>'+
 overlayFight10(b)+status13(b)+'<div class="marked">'+elText(b.focus.el)+' '+b.focus.name+'　'+b.focus.hp+' / '+b.focus.max+'　<span>身法 '+b.focus.spd+'</span></div>'+
 enemies+menuHtml+'<div class="belt"><div class="members">'+friends+'</div><section><div class="castline">'+sideMove14(b,caster,enabled)+summary+'</div>'+cmdbar+'</section></div>'+
 (b.guide?'<div class="manual"><article><h2>战　诀</h2>'+(b.o.stars19?'<p class="gold">'+[...new Set(b.foes.map(x=>x.name+"　"+starMobs19[x.star19][2]))].join("<br>")+"</p>":"")+(b.o.sea16!=null?'<p class="gold">'+tips16[b.o.sea16]+'</p>':'')+(b.route13?'<p class="gold">'+trials13[b.route13.id][1]+'</p>':'')+(unique14(caster.id)?'<p class="gold">Z · '+unique14(caster.id).name+'　'+unique14(caster.id).desc+'</p>':'')+guideFight10(b)+'<p>'+circleText+'　顺克 +40%　逆克 −25%</p><p>头像从左至右为行动顺序，身法越高，间隔越短。已学的专属技能与五行仙术全部可用，威力值越大伤害越高。点击敌人锁定，选招后立即施放。治疗、复苏和凝露丹需再点队友头像。</p><p>中毒每次行动前扣精，冰冻和眩晕跳过行动，封印禁用仙术，护盾先抵消伤害。雷击冰冻目标可破冰，火击中毒目标可燃毒，消耗状态使首段伤害提高 65%。普通敌人每三次行动重击，首领有几率抵抗控制。</p><p>数字 1 普攻、2 专属技能、3 五行仙术、4 合击、5 物品、6 防御，空格普攻，D 防御，R 用药，Tab 切敌，A 自动，X 倍速，Esc 关闭菜单或查看战诀。</p><div class="guidebook">'+battlePool(caster.id).map(s=>'<div>'+elText(s.el)+' '+s.name+' · 威力 '+powerVal(s)+' · '+s.desc+'</div>').join('')+'</div><button class="primary" data-ui="guide">返回战斗</button></article></div>':'');
 el.dataset.hero=caster.id
}
function useCommand(k){
 const b=battle;if(!onDuty(b)||b.list10||b.guide||b.interlude)return;
 if(k==='joint')return toggleBattle('joint10');
 if(k==='skill'||k==='arts'||k==='item'){b.menu=b.menu===k?null:k;if(k==='arts')b.menuEl??=affinity[b.actor.id];fightUI();return}
 b.menu=null;
 const s={attack:normal,guard}[k];
 if(s&&!blocked(s))cast(s);else fightUI()
}
function useSkill(ref){
 const b=battle;if(!onDuty(b)||b.list10||b.guide||b.interlude)return;
 const pool=learnedSkills(b.actor.id);
 const s=ref[0]==='x'?pool.exclusive[+ref.slice(1)]:artsList4[+ref.slice(1)];
 if(!s||blocked(s))return;
 if(b.pending===s){b.pending=null;fightUI();return}
 b.menu=null;cast(s)
}
function storePrefs(){
 try{
  const key=inLab?labKey:saveKey,prior=JSON.parse(localStorage.getItem(key));
  if(prior)localStorage.setItem(key,JSON.stringify({...prior,auto:state.auto,speed:state.speed}))
 }catch{saveOK=false}
}
function toggleBattle(k){
 const b=battle;if(!b)return;
 if(popMenu10(k,b))return;
 if(k==='move14')return launch14(b);
 if(k==='guide'){b.guide=!b.guide;if(b.o.lesson15)$('coach15').hidden=b.guide||b.auto}
 else if(b.guide)return;
 else if(k==='retreat')return retreat(false);
 else if(k==='auto'){b.pending=null;b.auto=!b.auto;if(!b.o.demo&&!academy22()){state.auto=b.auto;storePrefs()}}
 else if(k==='speed'){b.speed=b.speed===4?1:b.speed*2;if(!b.o.demo&&!academy22()){state.speed=b.speed;storePrefs()}}
 fightUI()
}
function chooseUnit(id){
 const b=battle,x=b.units.find(a=>a.id===id);if(!x||b.guide||b.interlude||b.list10)return;
 if(x.foe&&x.hp&&!b.fx){b.focus=x;b.pending=null;fightUI()}
 if(!x.foe&&b.pending&&onDuty(b)&&candidates(b.pending).includes(x))cast(b.pending,x)
}
$('fight').onclick=e=>{
 const v=e.target.closest('button')?.dataset;if(!v||!battle)return;
 if(v.joint!=null)useJoint10(+v.joint);else if(v.ui)toggleBattle(v.ui);
 else if(v.cmd)useCommand(v.cmd);
 else if(v.skill)useSkill(v.skill);
 else if(v.el!=null){battle.menuEl=+v.el;fightUI()}
 else if(v.icat){battle.itemCat4=v.icat;fightUI()}
 else if(v.item!=null){
  const s=battleItems4()[+v.item];
  if(s&&!blocked(s)){battle.menu=null;if(battle.pending===s){battle.pending=null;fightUI()}else cast(s)}
 }
 else chooseUnit(+(v.friend??v.enemy))
};
$('fight').onpointerover=e=>{
 if(!battle||!onDuty(battle)||e.pointerType==='touch')return;
 const code=e.target.closest('[data-skill]')?.dataset.skill,bar=$('fight').querySelector('.castline');
 if(code==null){if(bar?.dataset.orig)bar.innerHTML=bar.dataset.orig;return}
 const pool=learnedSkills(battle.actor.id),s=code[0]==='x'?pool.exclusive[+code.slice(1)]:artsList4[+code.slice(1)];if(!s)return;
 bar.dataset.orig??=bar.innerHTML;bar.innerHTML='威力 '+powerVal(s)+' · '+s.desc+(s.el===0&&battle.focus.status.ice?' · 可破冰':s.el===3&&battle.focus.status.poison?' · 可燃毒':'')
};
function battleKey(c){
 const b=battle;if(b.interlude){if(['Space','Enter','Escape'].includes(c))toggleBattle('resume10');return}
 if(c==='KeyV'||b.list10&&c==='Escape'){toggleBattle('joint10');return}
 if(b.list10){if(/^Digit[1-7]$/.test(c))useJoint10(+c.at(-1)-1);return}
 if(c==='Escape'){if(b.menu){b.menu=null;fightUI()}else if(b.pending){b.pending=null;fightUI()}else toggleBattle('guide');return}
 if(b.guide)return;
 if(c==='KeyZ')return launch14(b);
 if(c==='KeyA'||c==='KeyX')return toggleBattle(c==='KeyA'?'auto':'speed');
 if(c==='Tab'){let list=b.foes.filter(living);if(list.length)chooseUnit(list[(list.indexOf(b.focus)+1)%list.length].id);return}
 if(/^Digit[1-6]$/.test(c))useCommand(['attack','skill','arts','joint','item','guard'][+c.at(-1)-1]);
 else if(['Space','KeyD','KeyR'].includes(c))useCommand(['attack','guard','item'][['Space','KeyD','KeyR'].indexOf(c)])
}



// 每次命中均与技能分段共享战斗时钟。镜头只移动场景，按钮始终保留在固定位置。
function lettering(text,x,y,size,color,align='center'){
 ctx.save();ctx.font='bold '+size+'px Georgia,KaiTi,serif';ctx.textAlign=align;ctx.textBaseline='middle';ctx.strokeStyle='#13212fe6';ctx.lineWidth=Math.max(2,size*.11);ctx.lineJoin='round';ctx.strokeText(text,x,y);ctx.fillStyle=color;ctx.fillText(text,x,y);ctx.restore()
}
const auras=new Map();
function aura(j){
 if(!auras.has(j)){
  const pic=canvasOf(256,256),c=pic.getContext('2d');
  if(j>=24&&j<36)c.drawImage(images.arts22,j%4*362,Math.floor((j-24)/4)*362,362,362,0,0,256,256);else c.drawImage(images.tactics,j%6*256,Math.floor(j/6)*256,256,256,0,0,256,256);
  c.globalCompositeOperation='destination-in';
  const fade=c.createRadialGradient(128,128,50,128,128,128);fade.addColorStop(0,'white');fade.addColorStop(1,'transparent');
  c.fillStyle=fade;c.fillRect(0,0,256,256);auras.set(j,pic)
 }
 return auras.get(j)
}
function cutIn(f,h,unit){
 const a=f.time,alpha=windowFx(a,0,1.13,.2);if(!alpha)return;
 const size=Math.min(H*.52,W*.56),cy=H*.43,c=spiritColors[f.s.el];
 ctx.save();ctx.globalAlpha=alpha;
 ctx.beginPath();ctx.moveTo(0,cy-size*.31);ctx.lineTo(W,cy-size*.59);ctx.lineTo(W,cy+size*.29);ctx.lineTo(0,cy+size*.55);ctx.closePath();
 const g=ctx.createLinearGradient(0,0,W,0);
 g.addColorStop(0,'#061c28');g.addColorStop(.46,'#183446');g.addColorStop(1,'#060f21');
 ctx.fillStyle=g;ctx.fill();ctx.lineWidth=3;ctx.strokeStyle=c;ctx.stroke();ctx.clip();
 const x=W*.29-size*.35*(1-phase(a,0,.33))+a*size*.08;
 halo(x,cy,size,c+'98');
 ctx.save();ctx.globalCompositeOperation='screen';ctx.globalAlpha=.34*alpha;
 const j=f.s.icon;ctx.drawImage(aura(j),W*.69-size*.76,cy-size*.75,size*1.5,size*1.5);
 for(let i=0;i<62;i++){
  const px=W*((i*.618+a*1.8)%1),py=cy+size*(Math.sin(i*75)*.54);
  ctx.strokeStyle=c;ctx.lineWidth=1+i%3;ctx.beginPath();ctx.moveTo(px,py);ctx.lineTo(px-W*(.05+i%7*.02),py+size*.03);ctx.stroke()
 }
 ctx.restore();
 const img=h===0?images.outfits:h===1?images.lin:images.pair;
 const r=[[0,0,501,550],[0,0,479,526],[0,0,627,688],[627,0,627,688]][h];
 ctx.drawImage(img,...r,x-size*.97,cy-size*.52,size*1.68,size*1.85);
 const px=W*.695+size*.18*(1-phase(a,.04,.36))-size*.035*a;
 lettering(people[h]+'  ·  '+disciplines[f.s.el]+'系绝技',px,cy-size*.23,size*.076,c);
 lettering(f.s.name.split('').join(' '),px,cy-.016*size,Math.min(size*.225,W*.079),'#fff2c5');
 ctx.restore()
}
// 绘画贴图技能特效：fxA（雷/风/水）与 fxB（火/土/治疗）图集，黑底滤色混合，靠缩放/位移/闪烁做动画。
const fxRects4=[[0,0,512,512],[512,0,512,512],[1024,0,512,512]];
const fxTex=(sheet,cell,x,y,w,h,alpha=1,rot=0)=>stamp(images[sheet],fxRects4[cell],x,y,w,h,alpha,rot,true);
// 六系法阵光环：雷/风/水/火/土/治疗，每人每招按属性各用其阵。
const auraRects4=[[0,0],[512,0],[1024,0],[0,512],[512,512],[1024,512]];
const fxAuraTex=(el,x,y,w,h,alpha=1,rot=0)=>stamp(images.fxAura,[...auraRects4[el],512,512],x,y,w,h,alpha,rot,true);
function groundAura4(el,x,y,size,alpha=1,rot=0){
 ctx.save();ctx.translate(x,y);ctx.scale(1,.34);fxAuraTex(el,0,0,size,size,alpha,rot);ctx.restore()
}
function fxBolt(X,Y,k,d){
 const a=windowFx(d,-.18,.48,.07);if(!a)return;
 const jitter=Math.sin(Math.floor((d+.2)*26)*7.3)*k*.05;
 fxTex('fxA',0,X+jitter,Y-k*.55,k*1.75,k*2.45,a);
 fxTex('fxA',0,X-jitter*1.6,Y-k*.5,-k*1.3,k*2.1,a*.55);
 halo(X,Y+k*.35,k*.85,'#b07fff88')
}
function fxWind(source,X,Y,k,d){
 for(let i=0;i<2;i++){
  const t=phase(d,-.42+i*.16,.28+i*.16);if(t<=0||t>=1)continue;
  const x=source.x+(X-source.x)*t,w=k*(1.5+1.35*t);
  fxTex('fxA',1,x,Y-k*.12+(i?k*.22:0),w,w*.6,Math.sin(t*Math.PI)*(i?.5:.95),-.06)
 }
}
function fxWater(X,Y,k,d,ice){
 const rise=phase(d,-.15,.35),a=windowFx(d,-.15,.62,.16);if(!a)return;
 const h=k*(1.45+1.15*rise);
 fxTex('fxA',2,X,Y+k*.48-h/2+(1-rise)*k*.3,h*1.05,h,a);
 if(ice)magic(7,X,Y+k*.05,k*1.5,k*1.35,a)
}
function fxFire(source,X,Y,k,d,p){
 if(p<1){
  const x0=source.x+(X-source.x)*p,y0=source.y-source.h*.5+(Y-source.y+source.h*.5)*p-Math.sin(p*Math.PI)*k*.55;
  magic(1,x0,y0,k*.95,k*.95,.95,d*3)
 }
 const grow=phase(d,-.1,.3),a=windowFx(d,-.1,.68,.18);if(!a)return;
 const h=k*(1.35+1.35*grow);
 fxTex('fxB',0,X,Y+k*.5-h/2,h*.92,h,a);
 magic(1,X,Y,k*1.7,k*1.7,windowFx(d,-.06,.3,.08),d*2)
}
function fxEarth(X,Y,k,d){
 const rise=phase(d,-.08,.3),a=windowFx(d,-.08,.72,.16);if(!a)return;
 const h=k*2.0;
 fxTex('fxB',1,X,Y+k*.52-h/2+(1-rise)*k*.6,h*1.12,h,a);
 halo(X,Y+k*.4,k*.9,'#d9a84f55')
}
function fxHeal(X,Y,k,d,shield){
 const bloom=phase(d,-.1,.42),a=windowFx(d,-.1,.78,.2);if(!a)return;
 if(shield)fxAuraTex(5,X,Y-k*.1,k*1.85,k*1.85,a*.85,d*.9);
 const size=k*(1.05+.95*bloom);
 fxTex('fxB',2,X,Y+k*.12,size,size,a)
}
function summon(f,q,unit){
 const s=f.s,d=f.time-f.hit,v=windowFx(f.time,s.ult?.88:.03,f.len,.21),color=spiritColors[s.el]||'#ffe5a6';
 if(!v)return;
 const k=unit*(s.ult?1.6:1),p=phase(d,-.47,.03),source=q(battle.actor);
 if(s.ult){
  const j=s.icon,w=Math.max(W*.65,H*.78);
  ctx.save();ctx.globalCompositeOperation='screen';ctx.globalAlpha=v*.74;
  ctx.drawImage(aura(j),W*.5-w*.5,H*.425-w*.5,w,w);ctx.restore()
 }
 for(const x of f.targets){
  const dst=q(x),X=dst.x,Y=dst.y-dst.h*.51;
  if(!s.power){
   fxHeal(X,Y,k,d,!!(s.shield||s.teamShield||s.selfShield))
  }else if(s===normal||s.el===-1||s.icon===0||s.icon===3){
   magic(0,X,Y,k*1.4,k,windowFx(d,-.2,.48,.15),-.9+2*p+d*2.4)
  }else if(s.el===0){
   fxBolt(X,Y,k,d)
  }else if(s.el===2){
   if(s.ult){
    for(let i=-2;i<3;i++){
     const l=phase(d,-.48+.067*Math.abs(i),.07+.06*Math.abs(i));
     magic(6,X+k*i*.158,Y-dst.h*(1-l)-k*.32,k*.5,k*1.17,v,i*.11)
    }
   }
   fxWater(X,Y,k,d,s.bad==='ice')
  }else if(s.el===3){
   fxFire(source,X,Y,k,d,p)
  }else if(s.el===1){
   fxWind(source,X,Y,k,d)
  }else{
   fxEarth(X,Y,k,d)
  }
  if(s.power)for(let i=0;i<f.hits;i++)bursts(X,Y,k*.78,d-i*.16,color)
 }
}
function combatDraw(){
 const b=battle,{pt,unit,small}=arenaSize(),f=b.fx,a=f?.time||0,s=f?.s,d=f?a-f.hit:-10;
 const c=b.clock,flashTime=c-(b.shake??-3),actor=b.actor,ult=s?.ult;
 const strength=shake24()*(ult?.055:.03)*unit*Math.exp(-flashTime*14);
 const fade=f&&!f.skip?windowFx(a,0,f.len,.23):0;
 
 ctx.save();ctx.translate(W*.5+strength*Math.sin(flashTime*144),H*.5+strength*Math.cos(flashTime*125));const z=1+shake24()*(.018+fade*(ult?.06:.017));ctx.scale(z,z);ctx.translate(-W*.5,-H*.5);
 const horizon=(small?.31:.409)*H,pan=Math.max(W,horizon*2.75);
 if(academy22())clouds22(b);else if(b.o.stars19)dome19(b);else if(b.o.sea16!=null)deck16(b);else if(b.o.outing14!=null)field14(b);else if(b.drake)iceStage10(b);else if(b.route13)stage13(b);else{ctx.drawImage(images.stage,0,0,1672,580,(W-pan)/2,0,pan,horizon+1);
 ctx.drawImage(images.stage,0,580,1672,361,(W-pan)/2,horizon,pan,H-horizon)}
 ctx.fillStyle='rgba(4,18,34,'+(.065+fade*(ult?.81:s?.power?.32:.22))+')';ctx.fillRect(0,0,W,H);
 if(ult){
  halo(W*.56,H*.64,H*.89,spiritColors[s.el]+Math.floor(fade*82).toString(16).padStart(2,'0'));
  magic(2,W*.52,H*.7,W*.95,H*.6,fade*.64);
  for(let i=0;i<75;i++){
   const cx=(i*.38197%1)*W,cy=H*(1-(i*.17+a*.58)%1);
   ellipse(ctx,cx,cy,1+i%3,3+i%8,spiritColors[s.el])
  }
 }
 const sorted=b.units.slice().sort((u,v)=>pt(u).y-pt(v).y);
 if(f&&!f.skip){sorted.splice(sorted.indexOf(actor),1);sorted.push(actor)}
 for(const u of sorted){
  const pos=pt(u),size=pos.h,hurt=c-(u.hurt??-3),swing=windowFx(hurt,0,.32,.09);
  if(!u.hp&&hurt>.38){if(!u.foe)fallen12(u,pos,hurt);continue}
  let {x,y}=pos,body=0,pose=-1;
  const side=u.foe?-1:1,acting=f&&!f.skip&&u===actor,move=acting&&(s===normal||u.foe&&!u.king&&!s.bad);
  const alpha=u.hp?1:1-phase(hurt,.08,.37);
  shadow(x,y,size*.4);
  if(u===b.focus&&u!==actor){halo(x,y-size*.15,size*.6,spiritColors[u.el]+'44');groundAura4(u.el,x,y,size*1.22,.72,-c*.3)}
  if(u===actor){halo(x,y-size*.42,size*.81,spiritColors[u.el]+'55');groundAura4(u.el,x,y,size*1.46,.95,c*.35)}
  if(u.shield||u.block)fxAuraTex(u.el,x,y-size*.48,size*1.15,size*1.15,.62,c*.45);
  if(move){
   const goal=pt(f.targets[0]),v=windowFx(d,-.36,.56,.29);
   x+=(goal.x-x-side*size*.66)*v;y+=(goal.y-y)*v-size*.24*Math.sin(Math.PI*v);
   body=d<-.2?1:d<-.08?2:d<.18?4:d<.34?5:7;
  }else if(acting){
   body=s.guard?7:d<-.15?6:d<.34&&s.power?4:6;
   y-=size*.17*fade;fxAuraTex(s.el>=0?s.el:u.el,x,y-size*.53,size*1.55,size*1.55,fade*.92,a*1.56)
  }
  if(acting&&u.foe)pose=d<-.14?0:d<.25?1:0;
  x-=side*size*.16*swing;y-=size*.14*swing;
  if(hurt<.25){body=8;pose=2}
  if(u.star19!=null)spirit19(u,x,y,size,alpha,acting,pose);else if(u.sea16!=null)beast16(u,x,y,size,alpha,acting,pose);else if(u.local14!=null)animal14(u,x,y,size,alpha,acting,pose);else if(u.guardian13)sentinel13(u,x,y,size,alpha,acting);else if(u.dragon||u.crystal)glacierSprite10(u,x,y,size,alpha);else if(u.foe)beast(pose,u.type,x,y-Math.sin(c*3+u.i)*2,size,alpha);
  else fighter(body,x,y+Math.sin(c*2.7+u.i)*1.9,size,alpha,u.id);
  if(u.status.ice)magic(7,x,y-size*.45,size*1.22,size*1.36,.8);
  if(u.status.stun)ring(x,y-size,size*.25,'#fff2ab');
  if(u.status.poison)halo(x,y-size*.55,size*.77,'#a3fa4773');
  if(acting)flash12(f,x,y,size);if(hurt<.27)magic(1,x,y-size*.46,size*1.53,size*1.53,1-hurt/.27)
 }
 petStage11(b,unit);marksFX10(b,pt,unit);if(f&&!f.skip){summon(f,pt,unit);artFX22(f,pt,unit)}
 if(s?.duo!=null){flourish10(f,pt,unit);duoIntro10(f)}else if(ult)cutIn(f,actor.id,unit);
 for(const pop of b.pops){
  const p=pt(pop.u),time=c-pop.t;
  ctx.save();ctx.globalAlpha=1-phase(time,.51,.83);
  const fs=Math.max(small?14:19,unit*(pop.crit?.208:.163))*(1+.24*Math.exp(-time*13));
  lettering(pop.text,clamp(p.x+Math.sin(pop.offset*4)*unit*.075,fs*1.87,W-fs*1.87),p.y-p.h*(.54+phase(time,0,.77)*.26)-pop.offset*Math.max(small?20:26,unit*.305),fs,pop.color);ctx.restore()
 }
 if(b.combo>=2&&f)lettering(b.combo+' 连击',W*.44,H*.32,unit*.26,'#ffde95');
 if(f&&!f.skip&&s&&s!==normal&&!s.ult&&s.name&&s.name!=='停顿'){
  const a=windowFx(f.time,0,Math.min(f.len,1.05),.16);
  if(a>0){
   ctx.save();ctx.globalAlpha=a;
   const bw=Math.min(W*.28,unit*2.4),bx=W/2,by=H*.31,slide=(1-phase(f.time,0,.22))*unit*.35;
   const g=ctx.createLinearGradient(bx-bw/2,0,bx+bw/2,0);
   g.addColorStop(0,'transparent');g.addColorStop(.2,actor.foe?'#3a0f147a':'#0a2a307a');g.addColorStop(.8,actor.foe?'#3a0f147a':'#0a2a307a');g.addColorStop(1,'transparent');
   ctx.fillStyle=g;ctx.fillRect(bx-bw/2+slide,by-unit*.21,bw,unit*.42);
   ctx.strokeStyle=(spiritColors[s.el]||'#d9be83')+'88';ctx.lineWidth=1;
   ctx.beginPath();ctx.moveTo(bx-bw/2+slide,by-unit*.21);ctx.lineTo(bx+bw/2+slide,by-unit*.21);ctx.moveTo(bx-bw/2+slide,by+unit*.21);ctx.lineTo(bx+bw/2+slide,by+unit*.21);ctx.stroke();
   lettering(actor.name+' · '+s.name,bx+slide,by,unit*.132,actor.foe?'#ffb3a0':'#ffeec2');
   ctx.restore()
  }
 }
 if(b.banner&&c<2.4){
  const a=windowFx(c,0,2.4,.5);
  ctx.save();ctx.globalAlpha=a;
  ctx.fillStyle='#050f1688';ctx.fillRect(0,H*.37,W,H*.17);
  lettering(b.banner.split('').join(' '),W/2,H*.435,unit*.38,'#ffe2aa');
  lettering('镇 守 现 身',W/2,H*.435+unit*.42,unit*.16,'#d9be83');
  ctx.restore()
 }
 ctx.restore()
}

