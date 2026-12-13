'use strict';
// 每一名队员的 22～24 号招式只在本人的出战页内编码。图标 24～35 跨人物唯一。
const heart22=[
 spell('穿林三叠',1,13,'单体三连共 218%，本次行动后自己提前 25%。',2.18,{hits:3}),
 spell('抱元守一',4,12,'自身护盾 42%，吸引攻击并反击，解除自身异常。',0,{target:'self',shield:.42,clean:true,taunt:2,counter:true}),
 spell('惊蛰一线',0,18,'先破盾，再以 236% 雷击穿甲，接续冰冻可破冰。',2.36,{pierce:true,breakShield:true}),
 spell('雨后莲华',2,16,'全队回复 18% 精力，接下来两次行动前再回复 8%。',0,{target:'team',heal:.18}),
 spell('蝶归故里',2,20,'令一名倒下的队友以 45% 精力回归，附加 26% 护盾。',0,{target:'dead',heal:.45,shield:.26,clean:true}),
 spell('荆花引',1,14,'全体 108%，施加中毒。为精力最低的队友回复 16%。',1.08,{target:'all',bad:'poison'}),
 spell('碎玉千山',2,17,'全体 125%，每名敌人有 55% 几率被冰冻。',1.25,{target:'all',bad:'ice',chance:.55}),
 spell('朱羽照夜',3,18,'单体两段共 240%，灼烧两回合。火可引燃毒。',2.4,{hits:2}),
 spell('万籁惊雷',0,21,'全体三段雷击共 171%，命中三名或以上敌人返还 9 神。',1.71,{target:'all',hits:3}),
 spell('一刻回沙',4,15,'全体 97%，敌人下一次行动推迟 38%，清除我方封印。',.97,{target:'all',delay:.38}),
 spell('清弦过水',1,18,'全队驱散异常并恢复 7 神，其余队员下次行动提前 45% 并提高暴击。',0,{target:'team',clean:true,mana:7,haste:true}),
 spell('金乌巡天',3,19,'全体 144%，给全队加 18% 护盾，护住精力最低者再加 14%。',1.44,{target:'all',teamShield:.18})
];
const tests22=['连续出手，感受下一手提前的幅度。','对手即将出手，先开盾再等它撞上来。','对手身披三层护罩，用惊蛰一线破盾。','队伍带伤入阵，先种一朵莲。','同伴已经倒下，施术后点选下方灰暗头像。','荆棘生毒，下一位队友用火接续。','对手成群，先封住他们的脚步。','对手已中毒，趁此机会点燃毒雾。','三位对手正好能让你收回神力。','敌人即将抢先，倒转沙漏夺回先机。','同伴身中毒与封印，用琴声化解。','队伍缺少护盾，金乌能攻守兼顾。'];
const ranks22=['入门','纯熟','化境'],heartName22=['逐风','济世','御灵','回天'];
heart22.forEach((s,i)=>{s.icon=24+i;s.art22=i});
const learned22=()=>state.heart,academy22=()=>battle?.o.class22!=null;
const rank22=i=>learned22().merit[i]>=7?2:learned22().merit[i]>=3?1:0;
const scroll22=(h,i)=>i<6?books[h][i]:i<22?scrolls9[h][i-6]:i<25?heart22[h*3+i-22]:artsList4[i-25];
const own22=(a,h,i)=>i>=0&&i<45&&(i<6?true:i>=25?state.arts4.known[h].includes(i-25):i>=22?learned22().open.includes(h*3+i-22):a.known.includes(i-6)&&!scrolls9[h][i-6].passive);
let student22=0,select22=0;
function init22(s){
 const a=s.heart||{};
 s.arts4={known:[0,1,2,3].map(h=>surveyed(s.arts4?.known?.[h],20))};
 s.affinity4=[0,1,2,3].map(h=>Math.min(99,lifeNum(s.affinity4?.[h])));
 s.sword4=[0,1,2,3].map(h=>Math.min(9999,lifeNum(s.sword4?.[h])));
 const valid=(row,h)=>{
  const train=s.training[h],v=surveyed(row,45).filter(i=>i<6||i>=25&&s.arts4.known[h].includes(i-25)||i>=22&&i<25&&a.open?.includes(h*3+i-22)||i>=6&&i<22&&train.known.includes(i-6)&&!scrolls9[h][i-6].passive);
  return [...new Set([...v,0,1,2,3,4,5])].slice(0,6)
 };
 s.heart={open:surveyed(a.open,12),merit:heart22.map((_,i)=>Math.min(7,lifeNum(a.merit?.[i]))),builds:[]};
 for(let h=0;h<4;h++){
  s.training[h].page=valid(s.training[h].page,h);
  s.heart.builds.push([0,1,2].map(j=>Array.isArray(a.builds?.[h]?.[j])?valid(a.builds[h][j],h):null))
 }
}
function equipped22(h){
 const page=trainee(h).page.map(i=>scroll22(h,i));
 if(academy22()&&battle.o.class22/3>=h&&battle.o.class22/3<h+1){
  const s=heart22[battle.o.class22];return [s,...page.filter(v=>v!==s)].slice(0,6)
 }
 return page
}
function study22(i=state.hero*3){
 if(!heart22[i])return;
 student22=Math.floor(i/3);select22=i;
 const a=learned22(),h=student22,s=heart22[i],owned=a.open.includes(i),rank=rank22(i),used=trainee(h).page.includes(22+i%3);
 const heads=joinedHeroes().map(j=>'<button data-do="study22_'+(j*3)+'" class="'+(j===h?'on22':'')+'"><img src="'+faces[j]+'"><span>'+people[j]+'<small>'+roles[j]+' · '+heartName22[j]+'</small></span></button>').join('');
 const moves=heart22.slice(h*3,h*3+3).map(v=>'<button data-do="study22_'+v.art22+'" class="'+(s===v?'on22':'')+'">'+glyph(v.icon)+'<span>'+v.name+'</span><small>'+(a.open.includes(v.art22)?ranks22[rank22(v.art22)]:'去试招')+'</small></button>').join('');
 modal('study22','十二心诀','<div class="heads22">'+heads+'</div><div class="session22"><div class="arts22">'+moves+'</div><div class="sheet22"><h3>'+elText(s.el)+'　'+s.name+'　<small>威力 '+powerVal(s)+' · '+s.cost+' 神</small></h3><p>'+s.desc+'</p><div class="ladder22">'+[0,1,2,3,4,5,6].map(j=>'<i class="'+(j<a.merit[i]?'lit22':'')+'"></i>').join('')+'</div><small>'+(owned?ranks22[rank]+' · '+a.merit[i]+' / 7 场':'在演武台施展此式并获胜即可领悟。')+'</small><p class="sub">在野外或主线战斗中使用并获胜。三场后每次施法回 3 神，七场后加 12% 自身护盾。心诀之间共用一回合调息。</p><div class="actions">'+btn('class22_'+i,owned?'再练一场':'上演武台',!owned)+'</div></div></div><div class="actions">'+btn('guide22','图解')+btn('back22','回到修行')+btn('close','离开')+'</div>')
}
const names22=['甲 · 游历','乙 · 镇守','丙 · 试炼'];
function slots22(h=student22){
 student22=h;
 const page=trainee(h).page,builds=learned22().builds[h];
 const line=row=>row.map(i=>{const s=scroll22(h,i);return '<span>'+glyph(s.icon)+'<small>'+s.name+'</small></span>'}).join('');
 const cards=builds.map((row,j)=>'<section><div><b>'+names22[j]+'</b>'+btn('write22_'+j,row?'覆盖':'记下')+(row?btn('read22_'+j,'套用',true):'')+'</div>'+(row?'<div class="scrolls22">'+line(row)+'</div>':'<p class="sub">空白 · 可记下当前六式</p>')+'</section>').join('');
 modal('plans22',people[h]+' · 招式预设','<div class="scrolls22">'+line(page)+'</div><div class="slots22">'+cards+'</div><div class="actions">'+btn('back22','回到修行')+btn('study22_'+(h*3),'十二心诀')+btn('close','返回旅途',true)+'</div>')
}
function classStart22(i){
 const h=Math.floor(i/3);
 closePanel();beginFight({class22:i,type:4,trial:true,n:state.lv,size:[2,1,1,2,2,3,3,1,3,3,2,3][i],pupils22:[h,...state.party.filter(v=>v!==h)].slice(0,3)})
}
function teaching22(b){
 const i=b.o.class22;if(i==null)return;
 b.auto=false;
 const [lead,friend,third]=b.allies;
 for(const u of b.allies){
  u.hp=u.max=Math.max(160,u.max);u.mp=u.cap=Math.max(65,u.cap);u.atk=Math.max(32,u.atk);
  u.next=u===lead?0:period(u)
 }
 for(const u of b.foes){u.hp=u.max=96+14*state.lv;u.atk=16+state.lv*2;u.def=state.lv;u.next=68+u.i*11}
 if(i===1||i===9)b.foes[0].next=7;
 if(i===2)shield(b.foes[0],.65);
 if(i===3||i===5||i===11)for(const x of [friend,third])x.hp=Math.ceil(x.max*.4);
 if(i===4)friend.hp=0;
 if(i===7)b.foes[0].status.poison=3;
 if(i===10){friend.status.seal=2;third.status.poison=3}
 b.log=tests22[i]
}
function classEnd22(win){
 const b=battle,i=b.o.class22,s=heart22[i],used=b.artsUsed22?.includes(i),a=learned22();
 if(win&&used&&!a.open.includes(i))a.open.push(i);
 endBattle();
 if(!win)return study22(i);
 select22=i;student22=Math.floor(i/3);
 modal('reward22',used?'心诀已领悟':'还差一式','<div class="reward22">'+glyph(s.icon)+'<h3 class="gold">'+s.name+'</h3><p>'+(used?s.desc:'这一场赢了，但没有使出要学的心诀。再试一次，先在专属技能中施展此式。')+'</p></div><div class="actions">'+btn('study22_'+i,'演武台')+(used?'':btn('class22_'+i,'再试一次',true))+'</div>')
}
function mastery22(b){
 const a=learned22();for(const i of b.artsUsed22||[])if(a.open.includes(i))a.merit[i]=Math.min(7,a.merit[i]+1)
}
function afterArt22(b,u,f){
 const i=f.s?.art22;if(i==null||f.skip||u.foe)return;
 if(!b.artsUsed22)b.artsUsed22=[];
 if(!b.artsUsed22.includes(i))b.artsUsed22.push(i);
 const allies=b.allies.filter(living);
 if(i===0)u.advance22=true;
 if(i===3)for(const x of allies)x.lotus22=2;
 if(i===5&&allies.length){const x=weakest(allies);healUnit(x,x.max*.16)}
 if(i===7)for(const x of f.targets.filter(living)){x.status.burn=2;pop(x,'灼烧','#ffa56e')}
 if(i===8&&f.targets.length>=3)healUnit(u,0,9);
 if(i===9)for(const x of allies)delete x.status.seal;
 if(i===11&&allies.length)shield(weakest(allies),.14);
 if(living(u)){
  if(rank22(i)>=1)healUnit(u,0,3);
  if(rank22(i)>=2)shield(u,.12)
 }
}
function action22(key){
 const [k,v]=key.split('_'),i=+v,h=student22;
 if(!k.endsWith('22'))return false;
 if(k==='study22')study22(Number.isInteger(i)?i:state.hero*3);
 else if(k==='guide22')manual(19);
 else if(k==='class22'&&heart22[i])classStart22(i);
 else if(k==='plans22'&&people[i])slots22(i);
 else if(k==='set22'&&heart22[i]&&learned22().open.includes(i)){
  const hero=Math.floor(i/3),slot=22+i%3;
  replacing9=trainee(hero).page.includes(slot)?-1:slot;cultivation(hero,3)
 }
 else if(k==='back22'){replacing9=-1;cultivation(h,3)}
 else if(k==='write22'&&mode==='plans22'&&names22[i]){
  if(learned22().builds[h][i])modal('replace22','覆盖这套招式？','<p>'+people[h]+' · '+names22[i]+' 将改成目前出战的六式。</p><div class="actions">'+btn('plans22_'+h,'保留')+btn('ok22_'+i,'确定覆盖',true)+'</div>');
  else remember22(i)
 }
 else if(k==='ok22'&&mode==='replace22'&&names22[i])remember22(i);
 else if(k==='read22'&&mode==='plans22'&&learned22().builds[h][i]){
  trainee(h).page=learned22().builds[h][i].slice();replacing9=-1;save();slots22(h);flash('已换用'+names22[i])
 }
 else if(k==='lab22'&&inLab){learned22().open=heart22.map((s,i)=>i);learned22().merit.fill(7);save();study22()}
 else return false;
 return true
}
function remember22(i){learned22().builds[student22][i]=trainee(student22).page.slice();save();slots22();flash('已记下这六招')}
function key22(e,c){
 if(!e.repeat&&mode==='field'&&c==='Digit6'&&!guide15){study22();return true}
 if(!e.repeat&&mode==='replace22'&&c==='Escape'){slots22();return true}
 return false
}
function artIcon22(i){return '<i class="glyph mark22" style="background-position:'+i%4*100/3+'% '+Math.floor(i/4)*50+'%"></i>'}
function clouds22(b){
 const im=images.court22,w=Math.max(W,H*1.42);
 ctx.drawImage(im,(W-w)/2,0,w,H);
 for(let j=0;j<42;j++){const t=(b.clock*.16+j*.363)%1;ctx.save();ctx.translate((W*(j*.481%1)+W*.2*t)%W,H*t);ctx.rotate(t*8+j);ellipse(ctx,0,0,2.5,5,j%2?'#ffc5badc':'#fff0dfda');ctx.restore()}
}
function artFX22(f,q,unit){
 const s=f.s;if(s.art22==null)return;
 const d=f.time-f.hit;
 const v=windowFx(d,-.37,.52,.14);if(v<=0)return;
 ctx.save();ctx.globalCompositeOperation='screen';ctx.globalAlpha=v*.68;
 const radius=unit*(.54+Math.max(0,d+.35)*.72),col=spiritColors[s.el];
 for(const x of f.targets){
  const p=q(x);ctx.save();ctx.translate(p.x,p.y-p.h*.55);
  ctx.drawImage(aura(s.icon),-radius,-radius,radius*2,radius*2);
  ctx.rotate(d*3);ctx.lineWidth=2;ctx.strokeStyle=col;
  for(let j=0;j<9;j++){
   ctx.rotate(Math.PI*2/9);ctx.beginPath();ctx.arc(0,0,radius*.75,0,.48);ctx.stroke();
   ellipse(ctx,radius*.75,0,3,5,col)
  }
  ctx.restore()
 }
 ctx.restore()
}
function aiHeart22(u,book,low){
 const b=battle,arts=book.filter(s=>s.art22!=null&&!blocked(s)),eligible=i=>arts.find(s=>s.art22===i);
 if(academy22()&&b.round===1){
  const s=eligible(b.o.class22);
  if(s){cast(s,s.target==='dead'?b.allies.find(x=>!living(x)):undefined);return true}
 }
 if(eligible(10)&&b.allies.some(x=>x.status.seal||x.status.ice||x.status.poison)){cast(eligible(10));return true}
 if(eligible(1)&&low===u&&u.hp<u.max*.42&&!u.shield){cast(eligible(1));return true}
 return false
}
