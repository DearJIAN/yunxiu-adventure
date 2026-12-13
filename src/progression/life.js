'use strict';
const lifeNum=(n,f=0)=>Number.isSafeInteger(n)&&n>=0?n:f;
function initLife(s){
 s.recent26=Array.isArray(s.recent26)?[...new Set(s.recent26.filter(i=>Number.isInteger(i)&&bagItems[i]))].slice(0,12):[];
 const a=s.life||{},kills=[4,5,6,7].map((k,j)=>lifeNum(a.kills?.[j],levels.reduce((sum,l,i)=>sum+l.things.filter(o=>o.type===k&&s.done[i].includes(o.id)).length,0)));
 s.life={incense:Math.min(45,Number.isFinite(a.incense)?Math.max(0,a.incense):0),cash:lifeNum(a.cash,180),leaf:lifeNum(a.leaf),ore:lifeNum(a.ore),fights:lifeNum(a.fights,kills.reduce((x,y)=>x+y,0)),kills,
  brewed:lifeNum(a.brewed),made:lifeNum(a.made),picked:lifeNum(a.picked),sold:lifeNum(a.sold),
  collection:[...new Set([...surveyed(a.collection,gear.length),...s.owned])],quests:Array.from({length:7},(_,i)=>[1,2].includes(a.quests?.[i])?a.quests[i]:0),
  awards:surveyed(a.awards,12),timers:Array.from({length:28},(_,i)=>Math.min(lifeNum(a.timers?.[i]),Math.ceil(s.elapsed)+60))}
}
const bagItems=[
 {id:0,name:'凝露丹',cat:'heal',el:2,price:25,desc:'恢复一名队友 90 精、24 神'},
 {id:1,name:'金创药',cat:'heal',el:1,price:30,desc:'恢复一名队友 160 精'},
 {id:2,name:'还神散',cat:'heal',el:2,price:35,desc:'恢复一名队友 65 神'},
 {id:3,name:'回春露',cat:'heal',el:2,price:75,desc:'全队恢复 95 精'},
 {id:4,name:'赤血丹',cat:'buff',el:3,price:45,desc:'一名队友攻击 +35%，持续 3 次行动'},
 {id:5,name:'磐石散',cat:'buff',el:4,price:45,desc:'一名队友获得 45% 最大生命护盾'},
 {id:6,name:'疾风符',cat:'buff',el:1,price:40,desc:'一名队友身法 +30%，持续 3 次行动'},
 {id:7,name:'清心丸',cat:'buff',el:2,price:35,desc:'解除一名队友负面状态并回 40 精'},
 {id:8,name:'雷火珠',cat:'throw',el:0,price:50,desc:'投掷单体造成雷系伤害，可破冰'},
 {id:9,name:'风刃符',cat:'throw',el:1,price:55,desc:'投掷敌方全体造成风系伤害'},
 {id:10,name:'冰魄针',cat:'throw',el:2,price:55,desc:'投掷单体造成水系伤害并有几率冰冻'},
 {id:11,name:'烈焰镖',cat:'throw',el:3,price:50,desc:'投掷单体造成火系伤害，可燃毒'}
];
// 消耗品图集按物品 ID 排列，每行四格。
// 12–15 草药、16–19 成药、20–23 吃食、24–27 奇门。编号随存档保留。
const folkGoods=[
 ['紫苏叶','草木清香，捣制紫苏膏',1,8],
 ['金丝菊','黄花晒干，可冲金菊饮',4,9],
 ['红杞子','晒成果干，入杞子丸',3,12],
 ['山参','山中参根，煎成参汤',4,16],
 ['紫苏膏','单人解毒、清除负面状态，回 35 精',1,0,{clean:true,healAmt:35}],
 ['金菊饮','单人回 50 神',2,0,{manaAmt:50}],
 ['杞子丸','单人回 125 精',3,0,{healAmt:125}],
 ['山参汤','单人回 90 精、45 神',4,0,{healAmt:90,manaAmt:45}],
 ['艾草青团','单人回 55 精',1,14,{healAmt:55}],
 ['桃花酥','单人回 25 精、20 神',3,18,{healAmt:25,manaAmt:20}],
 ['桂花酿','单人回 18 神，战中另提升攻击 35% 两次行动',3,26,{manaAmt:18,atkUp:2,buff:true}],
 ['云桥汤面','单人回 110 精、16 神',4,32,{healAmt:110,manaAmt:16}],
 ['归途纸鹤','飞回当前地图入口，不改变主线进度',1,18],
 ['百草篓','使本地图已采过的草药立即再生',4,22],
 ['避尘香','探索时 45 秒内不被野怪主动追击',1,24],
 ['清越铃','战中全队解毒、清除负面状态，获得 12% 护盾',2,48,{target:'team',clean:true,shield:.12}]
];
folkGoods.forEach(([name,desc,el,price,battle],n)=>bagItems.push({name,desc,el,price,battle,id:12+n,cat:['herb','heal','food','odd'][Math.floor(n/4)]}));
// 28 起只在末尾追加。药方同时供行囊预览和实际制药使用。
const recipes28={12:16,13:17,14:18,15:19,28:30,29:31};
const goods28=[
 ['白蕊草','herb',1,11,'捣成白蕊露','溪边的细白花开得早，露珠还挂在叶尖。'],
 ['山姜','herb',4,10,'煨成暖姜汤','临水客栈的灶台下，总埋着几块带泥的新姜。'],
 ['白蕊露','heal',1,0,'单人回 60 神，战中另清除负面状态','苏禾用紫瓷收露。凑近瓶口，能闻到一缕清苦。',{manaAmt:60,clean:true}],
 ['暖姜汤','heal',4,0,'单人回 70 精，战中另获 16% 护盾','薄薄三片山姜，炭火煨到汤色转金。',{healAmt:70,shield:.16,buff:true}],
 ['桂花方糕','food',4,21,'单人回 75 精、12 神','桥头蒸笼刚掀开，桂花就落了一层。',{healAmt:75,manaAmt:12}],
 ['青梅酒','food',2,32,'单人回 32 神，战中另加攻 35% 一次行动','酒封上没有年号，只有去年春天的一枚梅花印。',{manaAmt:32,atkUp:1,buff:true}],
 ['引路灯','odd',3,25,'野外照亮附近更远的可探索道路','渡口最后一班船离岸时，船夫会在岸边留一盏灯。'],
 ['照影镜','odd',2,46,'战中一人清除负面状态，获得 32% 护盾','镜背梅枝斑驳，照得见人，照不见身后的瘴气。',{clean:true,shield:.32,buff:true}]
];
goods28.forEach(([name,cat,el,price,desc,story,battle],n)=>bagItems.push({id:28+n,name,cat,el,price,desc,story,battle}));
const itemCats4={all:'全部',heal:'回复',buff:'辅助',throw:'投掷',herb:'药材',food:'吃食',odd:'奇门',mat:'材料'};
function ensureItems4(s=state){
 if(!Array.isArray(s.items)||s.items.length<bagItems.length){
  const old=Array.isArray(s.items)?s.items:[];
  const initial=[s.herb,2,1,0,1,1,0,1,1,0,0,0];
  s.items=bagItems.map(({id})=>lifeNum(old[id],initial[id]||0));
 }
 s.items[0]=lifeNum(s.herb,0);
 return s.items
}
function itemCount4(id){
 if(id===0)return battle?.herb19!=null?battle.herb19:state.herb;
 return ensureItems4()[id]||0
}
function addItem4(id,n=1){
 if(n>0&&!battle&&bagItems[id])state.recent26=[id,...(state.recent26||[]).filter(x=>x!==id)].slice(0,12);
 ensureItems4();
 if(id===0){
  if(battle?.herb19!=null)battle.herb19=Math.max(0,battle.herb19+n);
  else state.herb=Math.max(0,state.herb+n);
  state.items[0]=state.herb;
 }else state.items[id]=Math.max(0,(state.items[id]||0)+n);
}
const itemIcon4=id=>id>=28?marketIcon28(id-20):id>=12?folkIcon(id-12):`<span aria-hidden="true" class="tile cons4" style="background-position:${id%4/3*100}% ${Math.floor(id/4)*50}%"></span>`;
let bagCat4='all';
function itemBag(cat=bagCat4){
 bagCat4=cat;ensureItems4();
 const l=stock();
 const tabs=Object.entries(itemCats4).map(([k,label])=>'<button data-do="itemCat4_'+k+'" class="'+(cat===k?'primary':'secondary')+'">'+label+'</button>').join('');
 let rows='';
 if(cat==='mat'){
  rows=[
   [glyph(7),'月露草',l.leaf,'炼丹与制药常用灵草'],
   [glyph(12),'青晶矿',l.ore,'锻造与炼制攻击暗器材料'],
   [glyph(15),'星砂',state.dust,'打造与强化装备的珍稀星砂']
  ].map(([ic,name,cnt,desc])=>'<div class="line7">'+ic+'<div><b>'+name+'</b>　<small>数量 '+cnt+'</small><small>'+desc+'</small></div><span class="mint">材料</span></div>').join('');
 }else{
  const list=bagItems.filter(it=>cat==='all'||it.cat===cat);
  rows=list.map(it=>{
   const cnt=itemCount4(it.id),catName=itemCats4[it.cat];
   if(it.id>=12)return '<div class="line7">'+itemIcon4(it.id)+'<div><b>'+it.name+'</b>　'+catName+' · 持有 '+cnt+'<small>'+it.desc+'</small></div>'+folkButton(it)+'</div>';
   const canUse=it.cat==='heal'&&cnt>0&&(state.hp<hpMax()||state.mp<mpMax());
   return '<div class="line7">'+itemIcon4(it.id)+'<div><b>'+it.name+'</b>　'+elText(it.el)+'　<small>'+catName+' · 持有 '+cnt+'</small><small>'+it.desc+'</small></div>'+(it.cat==='heal'?control('useItem4_'+it.id,'使用',!canUse):'<span class="sub">战斗中可用</span>')+'</div>'
  }).join('');
 }
 modal('itemBag','行囊 · 物品','<div class="lead14"><span>精 '+state.hp+' / '+hpMax()+'　神 '+state.mp+' / '+mpMax()+'</span><span>铜钱 '+l.cash+'　星砂 '+state.dust+'</span></div><div class="actions itemTabs4">'+tabs+'</div><div class="list7">'+rows+'</div><div class="actions">'+btn('looseShelf','散件与信物')+btn('sys_bag','装备换装')+btn('close','返回',true)+'</div>')
}
const stock=()=>state.life;
const matSites=levels.map((l,i)=>{
 const available=l.nodes.filter(p=>dist(p,point(l.start))>85&&dist(p,point(l.end))>95&&l.things.every(o=>dist(p,o)>79)&&(!l.door||dist(p,l.door)>85));
 const sites=[];
 for(let j=0;j<4;j++){
  available.sort((a,b)=>dist(a,point(l.start))-dist(b,point(l.start)));
  const v=available.find(p=>sites.every(o=>dist(o,p)>155))||available[0];
  sites.push({x:v.x,y:v.y,id:1000+j,type:19+j%2,index:i*4+j})
 }
 return sites
});
const resources=()=>matSites[state.area].filter(o=>stock().timers[o.index]<=state.elapsed);
const herbAt=o=>[12,13,14,15,28,29][(state.area*2+(o.index%4)/2+Math.floor((stock().picked+1)/3))%6];
const material=o=>o.type===19?'月露草':'青晶矿';
function gather(o){
 if(!resources().includes(o))return;
 const l=stock(),herbId=herbAt(o);const amount=weather8()===1&&o.type===19?3:2;l[o.type===19?'leaf':'ore']+=amount;if(tale().phase===2&&l.leaf>=2)tale().phase=3;l.picked++;
 let extra='';
 if(o.type===19){
  const id=herbId,n=state.wear.includes(looseStart+4)?2:1;
  addItem4(id,n);extra='　'+bagItems[id].name+' +'+n
 }
 l.timers[o.index]=Math.ceil(state.elapsed)+60;save();hud();chime();flash(material(o)+' +'+amount+extra+'　·　按 C 进镇制作')
}
function resourceDraw(o){
 const {x,y,type}=o;
 ctx.save();halo(x,y-18,34,(type===20?'#5ee8ff':'#a4ff8f')+'66');shadow(x,y,18);
 const sheet=images.gather;
 if(sheet){
  const row=type===19?0:1;
  const seq=[0,1,2,3,2,1];
  const frame=type===19?Math.floor(t*4.2+o.index*1.3)%4:seq[Math.floor(t*3.6+o.index*1.1)%6];
  const size=type===19?58:62;
  ctx.drawImage(sheet,frame*256,row*256,256,256,x-size/2,y-size+6,size,size);
 }else if(type===19){
  ellipse(ctx,x,y-16,12,16,'#54b56a');
 }else sprite(9,x,y,34);
 if(dist(o,state.p)<190)tag(material(o)+(type===19?' · '+bagItems[herbAt(o)].name:''),x,y-54,colors[type]);ctx.restore()
}
const wallet=()=>'<div class="wallet"><b>铜钱 '+stock().cash+'</b><span>月露草 '+stock().leaf+'</span><span>青晶矿 '+stock().ore+'</span><span>凝露丹 '+state.herb+'</span><span>星砂 '+state.dust+'</span></div>';
const townNames=['临水客栈','镇务堂','铁匠铺','桥头市集','回春药铺'];
const control=(k,text,off=false)=>'<button class="secondary" data-do="'+k+'" '+(off?'disabled':'')+'>'+text+'</button>';
const backTown=()=>'<div class="actions">'+btn('town','返回镇上')+btn('exit8','出城探索')+'</div>';
function town(){
 modal('town','云 桥 镇',wallet()+'<div class="village">'+townNames.map((n,i)=>'<button data-do="visit'+i+'" style="left:'+ [19,54,83,17,82][i]+'%;top:'+ [32,24,38,68,67][i]+'%">'+n+'<small>'+['休息','委托','锻造','买卖','炼药'][i]+'</small></button>').join('')+'</div><div class="actions">'+btn('walk8','步行逛街')+btn('book','图鉴成就')+btn('hunt19','寻草')+btn('hunt20','采矿')+btn('exit8','出城探索',true)+'</div>')
}
const npcNames=['掌柜 · 沈婆婆','守灯人 · 顾伯','铁匠 · 石九','行商 · 阿锦','药师 · 苏禾'];
const voices=['夜里山风凉。住上一晚，明早我再替你们添壶热茶。','河上每盏灯都照着一条回家的路。最近山门沉寂，怕是灵台的火灭了。','矿脉藏在石道边，认准青色的晶簇。带两块来，我替你落锤。','穿在任何一位伙伴身上的衣裳我都不收，免得你回头找我。','月露草要趁新鲜入炉。带两株来，够熬两份凝露丹。'];
let shopIndex=0,gearPage=0;
function talk(i){
 shopIndex=i;
 modal('talk',townNames[i],'<div class="speaker" style="--pos:'+['8% 20%','56% 10%','99% 25%','1% 86%','95% 83%'][i]+'"><p><strong>'+npcNames[i]+'</strong><br>'+voices[i]+'</p></div><div class="actions">'+btn('town','再逛逛')+btn('visitNext',['住店休整','看看委托','查看炉火','看看行情','配药问诊'][i],true)+'</div>')
}
const fee=i=>price(i)*3+up(i)*4;
const saleable=i=>!looseInfo(i)?.[7]&&state.owned.includes(i)&&!sealed11(i)&&!piece11(i)?.star&&!baseWear.includes(i)&&!state.builds.some(ids=>ids.includes(i))&&!suits[6].ids.includes(i)&&!suits[7].ids.includes(i)&&!Object.values(extraDrops).includes(i);
function shop(i=shopIndex){
 shopIndex=i;if(i===1)return ledger();
 const l=stock(),row=(icon,name,desc,button)=>'<div class="line7">'+icon+'<div>'+name+'<small>'+desc+'</small></div>'+button+'</div>';
 let html='';
 if(i===0)html=row(glyph(7),'客栈歇息','全队精、神回满',control('rest7','20 铜钱',l.cash<20));
 if(i===2){
  const ids=[3,4,5,6,7,8,9,54,60,78,84,96,108,114,...suits.slice(20).filter(s=>s.q<=gearQualityCap()).flatMap(s=>s.ids)];
  html='<p class="sub">每件消耗青晶矿 × 2，另付工钱。其他装备可在行囊用星砂打造。</p>'+ids.map(j=>row(gearIcon(j),gear[j][0],statText(gear[j][1]===5?1:gear[j][1],value(j))+' · '+side(j),control('make7_'+j,owned(j)?'已持有':price(j)*2+' 铜钱',owned(j)||l.ore<2||l.cash<price(j)*2))).join('')
 }
 if(i===4)html=row(itemIcon4(0),'购买凝露丹 × 1','单人恢复 90 精、24 神',control('medicine','25 铜钱',l.cash<25))
  +row(glyph(8),'炼制凝露丹 × 2','月露草 × 2',control('brew','8 铜钱',l.cash<8||l.leaf<2))
  +[1,2,3,4,5,7].map(id=>{const it=bagItems[id];return row(itemIcon4(id),it.name+' × 1',it.desc+' · 持有 '+itemCount4(id),control('buyItem4_'+id,it.price+' 铜钱',l.cash<it.price))}).join('')
  +row(itemIcon4(4),'炼制赤血丹 × 1','月露草 × 1 · 青晶矿 × 1',control('craftItem4_4','10 铜钱',l.cash<10||l.leaf<1||l.ore<1))
  +row(itemIcon4(5),'炼制磐石散 × 1','青晶矿 × 2',control('craftItem4_5','10 铜钱',l.cash<10||l.ore<2))
  +row(glyph(11),'炼制回春散','月露草 × 3 · 当场恢复全队',control('tonic','12 铜钱',l.cash<12||l.leaf<3))
  +row(glyph(14),'炼制聚灵丹','月露草 × 1 · 青晶矿 × 2 · 经验 +40',control('xpPill4','15 铜钱',l.cash<15||l.leaf<1||l.ore<2))
  +row(glyph(15),'炼制星辉丹','青晶矿 × 3 · 星砂 +25',control('dustPill4','10 铜钱',l.cash<10||l.ore<3));
 if(i===3){
  html=row(glyph(7),'月露草 × 1','炼药材料',control('leaf','18 铜钱',l.cash<18))+row(glyph(12),'青晶矿 × 1','打造材料',control('ore','25 铜钱',l.cash<25))
   +[6,8,9,10,11].map(id=>{const it=bagItems[id];return row(itemIcon4(id),it.name+' × 1',it.desc+' · 持有 '+itemCount4(id),control('buyItem4_'+id,it.price+' 铜钱',l.cash<it.price))}).join('');
  html+='<h3>闲置装备 · 出售</h3><p class="sub">保留初始装备、补发装备和四人穿戴中的物品。收藏与觉醒装备不可出售，强化和随机词条清零，宝石退回。</p>';
  const free=state.owned.filter(saleable);
  html+=free.length?free.map(j=>row(gearIcon(j),gear[j][0]+' +'+up(j),'出售所得 '+fee(j)+' 铜钱',control('sell7_'+j,'出售'))).join(''):'<p>暂无可出售装备</p>'
 }
 const goods={0:[20,21,22,23,32,33],3:[24,25,26,27,34,35],4:[12,13,14,15,28,29]}[i];
 if(goods)html='<h3>'+({0:'灶上吃食',3:'行路奇物',4:'草药 · 可在行囊制药'}[i])+'</h3>'+goods.map(id=>{
  const it=bagItems[id];
  return row(itemIcon4(id),it.name+' · 持有 '+itemCount4(id),it.desc,control('buyItem4_'+id,it.price+' 铜钱',l.cash<it.price))
 }).join('')+html;
 if(i===2)html=btn('looseShelf','散件与信物')+html;
 modal('shop',townNames[i],wallet()+'<div class="list7">'+html+'</div>'+backTown())
}
function payment(cost,leaf=0,ore=0){
 const s=stock();if(s.cash<cost||s.leaf<leaf||s.ore<ore)return false;
 s.cash-=cost;s.leaf-=leaf;s.ore-=ore;return true
}
const commissions=()=>[
 ['灯火初明','点亮听泉谷的两座灵台',levels[0].things.filter(x=>x.type===9&&state.done[0].includes(x.id)).length,2,90,'河灯亮了两盏。沿北门继续走，去看看丹枫渡。'],
 ['枫渡来信','点亮丹枫渡的两座灵台',levels[1].things.filter(x=>x.type===9&&state.done[1].includes(x.id)).length,2,150,'红枫下的渡口终于通了。最后一盏灯，在望月台。'],
 ['长灯照归途','击败望月台的玄霄麟',+!!state.won,1,300,'今夜的灯会，终于等到了归人。'],
 ['山野拾遗','在野外采集三次',stock().picked,3,80,'这几株药，够街坊们过冬了。'],
 ['炉边旧约','在铁匠铺打造一件装备',stock().made,1,75,'手艺有人传下去，炉火就不会熄。'],
 ['杏林春暖','在药铺或行囊制药两次',stock().brewed,2,55,'这一路，别忘了照顾自己的伙伴。'],
 ['四印同辉','完成双龙祭坛仪式',+state.cleared,1,380,'四方灵印相聚，镇上的灯再也不怕风雨。']
];
function ledger(){
 const html=commissions().map(([name,desc,n,max,pay],i)=>{
  const status=stock().quests[i],lock=i>0&&i<3&&stock().quests[i-1]!==2;
  return '<div class="line7">'+glyph([0,4,5,7,2,6,23][i])+'<div>'+(i<3?'主线':'支线')+' · '+name+'<small>'+desc+'　'+Math.min(max,n)+'/'+max+'　赏 '+pay+' 钱</small></div>'+control('quest7_'+i,lock?'前章未结':['接取',n>=max?'交付':'进行中','已完成'][status],lock||status===2||status===1&&n<max)+'</div>'
 }).join('');
 modal('ledger','镇务堂 · 灯下委托',wallet()+'<div class="list7">'+html+'</div><p class="sub">以本存档累计进度为准，已完成的目标可直接交付。</p>'+backTown())
}
const medals=()=>[['初战告捷',stock().fights,1],['久经沙场',stock().fights,20],['锦衣藏阁',stock().collection.length,30],['神工',Math.max(0,...Object.values(state.forge)),15],['山野行家',stock().picked,6],['药香',stock().brewed,3],['锤炼',stock().made,2],['货通南北',stock().sold,1],['踏遍一境',Math.max(...levels.map((_,i)=>percent(i))),100],['四象归位',+state.cleared,1],['三境归晴',+!!state.won,1],['万家灯火',stock().quests.filter(x=>x===2).length,7]];
function codexBook(section=0,k=0){
 gearPage=k;
 let body='';
 if(section===0)body=stock().kills.map((n,i)=>'<div class="line7"><div class="mobFace" style="background-position:'+i*100/3+'% 50%"></div><div>'+titles[4+i]+'<small>'+['寒息 · 冰冻　推荐雷系','毒藤 · 中毒　推荐净化','封羽 · 封印　推荐水系','落雷 · 眩晕　推荐土系'][i]+'</small></div><b>'+(n?'主怪讨伐 '+n:'尚未讨伐')+'</b></div>').join('');
 if(section===1){
  const pages=[...suits,{name:'散件与信物',ids:looseGear.map((_,n)=>looseStart+n)}],s=pages[k];
  body='<div class="actions">'+btn('set7_'+(k+pages.length-1)%pages.length,'‹')+'<b>'+s.name+'　'+(k+1)+' / '+pages.length+'</b>'+btn('set7_'+(k+1)%pages.length,'›')+'</div>'+s.ids.map(i=>'<div class="line7">'+gearIcon(i)+'<div style="color:'+quality(i)+'">'+gear[i][0]+'<small>'+slots[gear[i][1]]+'　'+statText(gear[i][1]===5?1:gear[i][1],value(i))+'　'+relic[i].fx.map(([j,n])=>statText(j,n)).join(' ')+'</small></div>'+control('inspect7_'+i,owned(i)?'已持有':stock().collection.includes(i)?'曾收集':looseInfo(i)?'查看来历':'查看打造')+'</div>').join('')
 }
 if(section===2)body=medals().map(([name,n,m],i)=>'<div class="line7">'+glyph(i*2)+'<div>'+name+'<small>'+Math.min(n,m)+' / '+m+'　'+['胜利','胜利','装备种类','强化等级','采集','炼药','锻造','出售','探索率','秘境','主线首领','交付委托'][i]+'</small></div>'+control('medal7_'+i,stock().awards.includes(i)?'已领取':'领 20 星砂',stock().awards.includes(i)||n<m)+'</div>').join('');
 modal('codex7','云岫万物志','<div class="actions">'+['怪物图鉴','装备 '+stock().collection.length+'/'+gear.length,'成就 '+stock().awards.length+'/12'].map((n,i)=>btn('book7_'+i,n,i===section)).join('')+'</div><div class="list7">'+body+'</div>'+backTown())
}
const slotKey=i=>(inLab?labKey:saveKey)+'-slot'+i;
function readSlot(i){try{return JSON.parse(localStorage.getItem(slotKey(i)))}catch{return null}}
function slotsMenu(){
 if(book26.child&&book26.page===6&&menuOrigin)return show26();
 modal('slots7',inLab?'测试档 · 行旅留影':'行旅留影 · 存档','<div class="sub">自动进度独立保存。手动记录可长期保留，合卷备份包含当前进度、已存手卷与上个周目。</div>'+[1,2,3].map(i=>{
 const a=readSlot(i),s=a?.data;
 return '<div class="line7">'+(s?'<img src="'+faces[s.hero]+'">':glyph(16))+'<div>卷 '+i+'　'+(s?people[s.hero]+' Lv.'+s.lv+' · '+names[s.area]:'空白卷轴')+'<small>'+(s?new Date(a.time).toLocaleString():'尚未记录')+'</small></div>'+control('write7_'+i,'保存')+control('read7_'+i,'读取',!s)+'</div>'
 }).join('')+'<div class="actions">'+btn('undo24','回退记录')+btn('bundle24','合卷备份')+btn('export7','导出当前')+btn('import7','导入文件')+btn('close','返回探索',true)+'</div>')
}
function lifeAction(k){
 if(k==='looseShelf'||k.startsWith('folk'))return folkAction(k);
 const l=stock(),i=Number(k.split('_')[1]);
 if(k.startsWith('tip7_')||k.startsWith('page7_')||k==='manual'||k==='practice7'){teach(k,i);return true}
 if(k==='town')town();
 else if(k==='book')codexBook();
 else if(k==='slots')slotsMenu();
 else if(k.startsWith('itemCat4_')){itemBag(k.slice(9));return true}
 else if(k.startsWith('useItem4_')){
  const id=+k.slice(9);if(itemCount4(id)<=0)return true;
  if(id===0&&potion()){save();itemBag();flash('已服用凝露丹')}
  else if(id===1&&state.hp<hpMax()){addItem4(1,-1);state.hp=Math.min(hpMax(),state.hp+160);chime();save();hud();itemBag();flash('已服用金创药 · 精 +160')}
  else if(id===2&&state.mp<mpMax()){addItem4(2,-1);state.mp=Math.min(mpMax(),state.mp+65);chime();save();hud();itemBag();flash('已服用还神散 · 神 +65')}
  else if(id===3&&state.hp<hpMax()){addItem4(3,-1);state.hp=Math.min(hpMax(),state.hp+95);state.loss=people.map((p,j)=>[(state.loss?.[j]?.[0]||0)>95?(state.loss[j][0]-95):0,state.loss?.[j]?.[1]||0]);chime();save();hud();itemBag();flash('已服用回春露 · 全队精 +95')}
  return true
 }
 else if(k.startsWith('buyItem4_')){
  const it=bagItems[i];if(it?.price>0&&payment(it.price)){addItem4(i,1);save();hud();chime();shop();flash(it.name+' +1')}
  return true
 }
 else if(k==='craftItem4_4'&&payment(10,1,1)){addItem4(4,1);l.brewed++;save();hud();chime();shop();flash('炼成 · 赤血丹 +1');return true}
 else if(k==='craftItem4_5'&&payment(10,0,2)){addItem4(5,1);l.brewed++;save();hud();chime();shop();flash('炼成 · 磐石散 +1');return true}
 else if(k==='export7')downloadSave();
 else if(k==='import7')uploadSave();
 else if(k.startsWith('write7_')||k.startsWith('read7_')){
  const write=k.startsWith('write');
  modal('slotConfirm',write?'保存卷 '+i:'读取卷 '+i,'<p>'+(write?readSlot(i)?'即将覆盖 '+escape8(slotInfo27(readSlot(i).data))+'<br>改存为 '+escape8(slotInfo27(state))+'，确认覆盖？':'将当前进度保存为独立记录。':'读取会替换当前自动进度。需要保留时请先存入另一卷。')+'</p>'+btn('slots','取消')+btn((write?'store7_':'load7_')+i,'确认',true))
 }else if(k.startsWith('store7_')){
  try{const old=readSlot(i);if(old?.data)snap24('覆盖卷 '+i+' 前',old.data);save();const entry={data:state,time:Date.now()};
   try{localStorage.setItem(slotKey(i),JSON.stringify({...entry,photo:snapshot26()}))}
   catch{localStorage.setItem(slotKey(i),JSON.stringify(entry))}slotsMenu();flash('已记录 · 卷 '+i)}catch{flash('保存失败，请导出文件')}
 }else if(k.startsWith('load7_')){
  const a=readSlot(i);if(!a)return true;
  snap24('读卷 '+i+' 前',state);state=migrate(a.data);setupField();state.p=confine(state.p);save();closePanel();snap();grace=2;flash('已读取卷 '+i)
 }else if(k.startsWith('visit')&&k!=='visitNext')talk(+k.at(-1));
 else if(k==='visitNext')shop();
 else if(k.startsWith('hunt')){
  const target=resources().filter(x=>x.type===+k.slice(4)).sort((a,b)=>dist(a,state.p)-dist(b,state.p))[0];
  if(target){closePanel();if(street())enter8(-1);track(target);flash('前往采集 · '+material(target))}else flash('本境已采完，野外等待约一分钟或去其他场景')
 }else if(k.startsWith('book7_'))codexBook(i);
 else if(k.startsWith('set7_'))codexBook(1,i);
 else if(k.startsWith('inspect7_'))bag(gear[i][1],i);
 else if(k.startsWith('medal7_')){
  const [,n,m]=medals()[i];if(n>=m&&!l.awards.includes(i)){l.awards.push(i);state.dust+=20;save();codexBook(2);flash('星砂 +20')}
 }else if(k.startsWith('quest7_')){
  const [name,desc,n,m,cash,reply]=commissions()[i];
  if(!l.quests[i]){l.quests[i]=1;save();ledger();flash('已接取 · '+name)}
  else if(l.quests[i]===1&&n>=m){l.quests[i]=2;l.cash+=cash;save();chime();modal('talk','顾伯 · '+name,'<p>'+reply+'</p><h3 class="gold">铜钱 +'+cash+'</h3>'+btn('visitNext','查看委托',true)+btn('town','返回镇上'))}
 }else if(k.startsWith('sell7_')&&saleable(i)){
  modal('confirmSale','出售装备','<div class="newDrop">'+gearIcon(i)+'</div><p>'+gear[i][0]+' +'+up(i)+'　换取 '+fee(i)+' 铜钱，强化将清零。</p>'+btn('visitNext','取消')+btn('sold7_'+i,'确认出售',true))
 }else{
  let msg='';
  if(k==='rest7'&&payment(20)){workshop().hour=390;tale().day++;restore();msg='全队已恢复'}
  if(k==='medicine'&&payment(25)){addItem4(0);msg='凝露丹 +1'}
  if(k==='brew'&&payment(8,2)){addItem4(0,2);l.brewed++;msg='凝露丹 +2'}
  if(k==='tonic'&&payment(12,3)){restore();l.brewed++;msg='回春散生效 · 全队已恢复'}
  if(k==='xpPill4'&&payment(15,1,2)){state.xp+=40;while(state.xp>=need()&&state.lv<99){state.xp-=need();state.lv++;restore()}l.brewed++;msg='聚灵丹生效 · 经验 +40'}
  if(k==='dustPill4'&&payment(10,0,3)){state.dust+=25;l.brewed++;msg='星辉丹生效 · 星砂 +25'}
  if(['leaf','ore'].includes(k)&&payment(k==='leaf'?18:25)){l[k]++;msg='材料已入袋'}
  if(k.startsWith('make7_')&&!looseInfo(i)&&!owned(i)&&payment(price(i)*2,0,2)){gainGear(i);l.made++;msg='锻造完成 · '+gear[i][0]}
  if(k.startsWith('sold7_')&&saleable(i)){l.cash+=fee(i);l.sold++;discard11(i);msg='已售出 · '+gear[i][0]}
  if(!msg)return false;
  save();hud();chime();shop();flash(msg)
 }
 return true
}
$('city').onclick=()=>enter8();$('journal').onclick=()=>codexBook();$('archives').onclick=slotsMenu;
let lastTune=-1;

