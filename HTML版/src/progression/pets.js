'use strict';
// 每种灵兽居住在不同地图，路径和交互复用野外系统。
const familiars=[
 ['九尾灵狐',0,'落樱','为神最少的队友回神并解除封印','一瓣桃花落在掌心。灵狐歪了歪头，九条尾巴拂过溪水。','把手摊开，让它来嗅','伸手去抱它',0],
 ['赤羽朱雀',1,'夕照','焰羽掠过全体敌人','它守在一团熄灭的炭火旁，不肯挪动。','向炭堆浇水','把枯枝添在炭上',1],
 ['玄水灵龟',4,'沉璧','为全体同伴撑起水盾','洞顶落下雨珠，灵龟将头藏进壳里。苔间有一枚脱落的鳞片。','放下鳞片，静坐片刻','叩响龟甲催它出来',0],
 ['青木鹿',3,'山春','治疗精力最低的伙伴','竹间的小鹿前蹄缠上了断线，听见脚步便往后缩。','扯住丝线用力拉','先蹲下，再慢慢解线',1],
 ['雷鸣兽',5,'惊鼓','追击目标，附加一次破甲','它被雷声惊醒，不安地竖起耳朵。','敲响石壁驱赶雷声','以掌心盖住它的耳朵',1],
 ['小白龙',6,'云游','全队小幅恢复精力并净化异常','小龙一直望着天井里那一弯月亮。你手里的水恰好映着月色。','把一捧月光递给它','把水倒进井里',0]
];
colors[22]='#ffbfec';
const lairs11=familiars.map((f,i)=>{
 const l=levels[f[1]],start=point(l.start);
 const allowed=l.nodes.filter(o=>dist(o,start)>83&&!l.things.some(v=>dist(o,v)<74)&&!matSites[f[1]].some(v=>dist(o,v)<76));
 const v=(allowed.length?allowed:l.nodes.filter(o=>dist(o,start)>83)).slice().sort((a,b)=>dist(a,start)-dist(b,start))[0];
 return {type:22,index:i,id:-301-i,x:v.x,y:v.y}
});
function wild11(){
 return lairs11.filter(o=>familiars[o.index][1]===state.area&&!estate().pets[o.index].caught)
}
function petIcon11(i){return '<i class="petIcon11" style="background-position:'+i%3*50+'% '+(i>2?100:0)+'%"></i>'}
const petLv11=p=>Math.min(10,1+Math.floor(p.xp/30)),petGrade11=p=>['幼灵','通灵','化形'][p.form];
function drawPet11(i,x,y,h,direction=1,level=0){
 const c=ctx,k=h*(1+level*.09),dy=Math.sin(t*3+i*1.6)*2;
 c.save();c.translate(x,y);c.scale(direction,1);
 ellipse(c,0,1,k*.32,k*.07,'#19242666');
 if(level){
  halo(0,-k*.42,k*.73,level===1?'#5ffad977':'#ffcb76ab');
  for(let j=0;j<level*4;j++){const a=t*1.6+j*2.4;ellipse(c,k*.45*Math.cos(a),k*(.45*Math.sin(a)-.48),1.8,1.8,level===1?'#98f7ff':'#ffed91')}
 }
 c.drawImage(images.pets,i%3*512,Math.floor(i/3)*512,512,512,-k*.5,-k+dy,k,k);c.restore()
}
function wildPetDraw11(o){
 const i=o.index;drawPet11(i,o.x,o.y,59,state.p.x>=o.x?1:-1);
 tag(familiars[i][0]+' · 结缘',o.x,o.y-69,'#ffdfae')
}
function tail11(x,y,h){
 const i=estate().follows;if(i<0)return;
 const p=estate().pets[i],right=state.heading>4?-1:1;
 drawPet11(i,x-right*h*.59,y+6-(walking?Math.abs(Math.sin(walkTime*10))*5:0),h*.51,right,p.form)
}
function trackPet11(i){
 if(!familiars[i]||estate().pets[i].caught)return;
 const o=lairs11[i],dest=familiars[i][1];
 if(dest>=4&&!unlocked(dest)){flash('需先取得上一层灵印');return}
 if(dest>0&&dest<3&&levels[dest-1].things.some(o=>o.type===9&&!state.done[dest-1].includes(o.id))&&!inLab&&dest!==state.area){
  flash('先去'+names[dest-1]+'点亮灵台，再进山门');return
 }
 closePanel();if(street())enter8(-1);
 if(state.area!==dest){if(dest>=3)enterRealm(dest);else travel(dest)}
 track(o);flash('正在寻访 · '+familiars[i][0]+'　遇敌后可回洞府继续追踪')
}
function befriend11(i,retry=false){
 const [name,,,,text,a,b]=familiars[i];if(estate().pets[i].caught)return;
 modal('meet11','灵兽奇遇','<div class="tame11">'+petIcon11(i)+'</div><h3>'+name+'</h3><p>'+(retry?'它退了半步。慢些，再试一次吧。':text)+'</p><div class="actions">'+btn('tame11_'+(2*i),a)+btn('tame11_'+(2*i+1),b)+'</div><p class="sub">结缘要赠一枚凝露丹，现有 '+state.herb+' 枚。答错不会消耗。</p>')
}
function petBook11(i){
 const h=estate(),p=h.pets[i],a=familiars[i],lv=petLv11(p),form=p.form;
 const menu=familiars.map(([name],j)=>'<button data-do="pet11_'+j+'" class="'+(i===j?'in11':'')+'">'+petIcon11(j)+'<b>'+name+'</b><small>'+(h.follows===j?'同行中':h.pets[j].caught?petGrade11(h.pets[j]):names[familiars[j][1]])+'</small></button>').join('');
 const page=p.caught?'<h3>'+petGrade11(p)+'　·　Lv. '+lv+'</h3><meter min="0" max="30" value="'+(lv===10?30:p.xp%30)+'"></meter><p class="sub">'+(lv===10?'成长圆满':p.xp%30+' / 30　同行胜利 +10　喂养 +15')+'</p><p>'+(form===2?'化形圆满':(form?7:3)+' 级可进化，消耗 '+(form?2:1)+' 青晶矿、'+(form?55:25)+' 星砂。')+'</p><div class="actions">'+control('feed11_'+i,'喂凝露丹 · '+state.herb,lv===10||!state.herb)+control('evolve11_'+i,'进化',form===2||lv<(form?7:3))+btn('follow11_'+i,h.follows===i?'留在洞府':'同行助战',true)+'</div>':'<h3>栖息于 '+names[a[1]]+'</h3><p class="sub">点击野外灵兽尝试结缘，记得备一枚凝露丹。秘境需要按顺序开启。</p>'+btn('hunt11_'+i,'前往寻访',true);
 modal('pets11','灵兽谱','<div class="petList11">'+menu+'</div><div class="petFrame11"><div class="petArt11 f'+form+'">'+petIcon11(i)+'</div><div><h3 class="gold">'+a[0]+' · '+a[2]+'</h3><p>'+a[3]+'。每三次我方行动助战一次。</p>'+page+'</div></div><p class="sub">同行寻宝 · '+Math.floor(h.scent)+'/1000 里程　·　已找到 '+h.finds+' 份珍藏　·　星砂 '+state.dust+'　青晶矿 '+stock().ore+'</p>'+btn('house11','回洞府'))
}
function treasure11(length){
 const h=estate(),id=h.follows;if(id<0)return;
 h.scent+=length*(1+.25*h.pets[id].form);
 if(h.scent>=1000){
  h.scent-=1000;h.finds++;
  const g=Math.floor(Math.random()*5);h.gems[g]++;state.dust+=6;
  const box=level().things.filter(o=>o.type===16&&!zone().found.includes(o.id)).sort((a,b)=>dist(state.p,a)-dist(state.p,b))[0];
  if(box)zone().found.push(box.id);
  flash(familiars[id][0]+'发现 '+gems11[g][0]+'石与星砂 × 6'+(box?'，地图已标出藏匣':''));chime();save()
 }
}
function assist11(b,u,f){
 const i=estate().follows;if(i<0||u.foe||f.skip||b.o.trial||b.o.demo||!b.foes.some(living)||!b.allies.some(living))return;
 b.petStep=(b.petStep||0)+1;if(b.petStep%3)return;
 const p=estate().pets[i],n=petLv11(p)+p.form*4,team=b.allies.filter(living),a=weakest(team);
 const x=b.foes.find(v=>v.crystal&&v.hp)||(living(b.focus)?b.focus:weakest(b.foes.filter(living)));
 b.petFX={at:b.clock,i};pop(u,familiars[i][2],'#a7fff4',true);
 if(!i){const v=team.slice().sort((m,k)=>m.mp/m.cap-k.mp/k.cap)[0];delete v.status.seal;healUnit(v,0,6+n)}
 if(i===1)for(const v of b.foes.filter(living))extra10(v,6+n*1.4,'焰');
 if(i===2)for(const v of team)shield(v,.05+n*.006);
 if(i===3)healUnit(a,20+n*4);
 if(i===4){extra10(x,10+3*n,'雷');x.pierce=2}
 if(i===5)for(const v of team){clean(v);healUnit(v,6+n*1.4)}
 note(880,.52)
}
function petStage11(b,U){
 const i=estate().follows;if(i<0||b.o.trial||b.o.demo)return;
 const age=b.clock-(b.petFX?.at??-5);
 drawPet11(i,W*(.245+.12*windowFx(age,0,.8,.35)),H*.708,U*.43,1,estate().pets[i].form)
}
function petAction11(k,i){
 const h=estate(),p=h.pets[i];let msg='';
 if(k==='tame11'&&mode==='meet11'){
  const j=Math.floor(i/2),v=lairs11[j];
  if(!v||state.area!==familiars[j][1]||dist(state.p,v)>72||h.pets[j].caught)return false;
  if(i%2!==familiars[j][7]){befriend11(j,true);return true}
  if(!state.herb){flash('缺一枚凝露丹。到药铺或洞府炼制后再回来。');return true}
  state.herb--;h.pets[j].caught=true;h.follows=j;save();hud();chime();petBook11(j);flash(familiars[j][0]+' 已与你结缘');return true
 }
 if(!p)return false;
 if(k==='pet11'){petBook11(i);return true}
 if(k==='hunt11'){trackPet11(i);return true}
 if(!p.caught)return false;
 if(k==='follow11'){h.follows=h.follows===i?-1:i;msg=h.follows<0?'灵兽回到洞府':'同行 · '+familiars[i][0]}
 else if(k==='feed11'&&state.herb&&p.xp<270){state.herb--;p.xp=Math.min(270,p.xp+15);msg='灵兽成长 +15'}
 else if(k==='evolve11'&&p.form<2&&petLv11(p)>=(p.form?7:3)){
  const n=p.form?55:25;
  if(state.dust<n||!payment(0,0,p.form+1))return flash('进化材料不足'),true;
  state.dust-=n;p.form++;msg='进化 · '+petGrade11(p)
 }else return false;
 save();hud();petBook11(i);flash(msg);chime();return true
}
// 在绘制前对精灵图执行一次 alpha test，避免半透明底色在阴影叠加时形成方块。
function petAtlas11(){
 const src=images.pets,w=src.width,h=src.height,cv=canvasOf(w,h),c=cv.getContext('2d');
 c.drawImage(src,0,0);const pixels=c.getImageData(0,0,w,h);
 for(let j=3;j<pixels.data.length;j+=4)pixels.data[j]=clamp((pixels.data[j]-166)*5.6,0,255);
 c.putImageData(pixels,0,0);images.pets=cv;
 document.documentElement.style.setProperty('--pets','url("'+cv.toDataURL('image/webp',.94)+'")')
}
