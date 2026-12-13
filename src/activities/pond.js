'use strict';
// 鱼谱编号稳定，水域与鱼群使用同一份数据，提示始终能兑现。
const breeds17=[
 ['银梭',0,14,'灯火一亮就沿着船舷游，船工拿它的银鳞辨别水流。'],
 ['胭脂豆',2,19,'爱把脑袋埋进珊瑚里，尾巴上三道白纹像露在外头的花瓣。'],
 ['青瓦鲫',1,26,'背上密密的青鳞像老屋瓦片，落雨时常在檐下等水滴。'],
 ['丹顶锦',3,44,'游到水车下，总要逆着水流转三圈才肯走。'],
 ['紫云扇',5,18,'两条相遇时会把鳍张得极大，直到其中一条先打个呵欠。'],
 ['金屏风',4,23,'赤枫祠旧屏风上有三道墨痕，画的就是它的影子。'],
 ['折枝桃',1,21,'桃花谢后，水里还能开上整整一个夏天。'],
 ['鼓风团',0,28,'鼓起肚子便会顺潮滚回岸边，渔网都兜不住。'],
 ['焰鬃',4,39,'岩浆入海的地方开出红花。它把一朵留在了背上。'],
 ['月下练',3,83,'云宫织女取它在水中留下的一线光，给月亮缝了一圈白边。'],
 ['燕回',2,47,'贴着浪尖掠出十几丈，有一年竟跟着燕群飞到了城南。'],
 ['琉璃刺',5,61,'水晶从鳞下长出来，敲一敲，就能听见风从很远的门里经过。'],
 ['照金龙',0,112,'老艄公曾和它说好，若有船在大雾里迷路，就借它一片金鳞。'],
 ['鲸星子',5,164,'星子背上有七颗亮斑，每长一岁就有一颗换个位置。'],
 ['望舒',3,136,'它从海底仰望月亮，看得太久，月亮也在它背上安了家。'],
 ['朱羽仙',4,93,'有人看它在海面上跃起，一时分不清是鱼在飞，还是凤凰在游水。']
].map(([name,port,size,lore],id)=>({name,port,size,lore,id,rarity:Math.floor(id/4)}));
const rods17=['竹影','听涛','天河'],tiers17=['常见','珍品','灵品','传说'],biomes17=['竹间浅池','珊瑚船湾','月下晶窟','龙宫遗梦'];
const fisher17=()=>state.fishing,known17=()=>fisher17().best.filter(Boolean).length;
const trophies17=[[3,'听涛竿','收线更轻松'],[6,'珊瑚船湾','解锁第二处观鱼池'],[9,'天河竿','收线更快，解锁月下晶窟'],[12,'传说水域','四条传说鱼全部现身'],[16,'满池星河','解锁龙宫遗梦，另赠 150 星砂']];
const skill17=()=>+(known17()>=3)+ +(known17()>=9),biomeCount17=()=>1+ +(known17()>=6)+ +(known17()>=9)+ +(known17()===16);
const canFish17=i=>i<12||known17()>=12;
const atWater17=()=>['pier17','angle17','tank17','guide17','catch17','lost17','store17','detail17','orders17'].includes(mode);
function init17(s){
 const a=s.fishing||{},int=(v,m)=>Number.isInteger(v)?clamp(v,0,m):0;
 const best=breeds17.map(q=>int(a.best?.[q.id],q.size*15));
 const count=breeds17.map((q,i)=>best[i]?Math.max(1,int(a.count?.[i],99999)):0);
 const ids=(v,n)=>Array.isArray(v)?[...new Set(v.filter(i=>Number.isInteger(i)&&best[i]&&i>=0&&i<n))]:[];
 const k=best.filter(Boolean).length;
 s.fishing={best,count,pond:ids(a.pond,16).slice(0,6),mail:ids(a.mail,16),biome:int(a.biome,k===16?3:k>=9?2:k>=6?1:0),relax:a.relax===true,port:s.seaway.visits.includes(a.port)?a.port:0,record:int(a.record,99999)}
}
let water17=null,origin17='field',tab17=0;
const fishIcon17=i=>'<i class="fishIcon17" style="background-position:'+((i%4)*100/3)+'% '+(Math.floor(i/4)*100/3)+'%" aria-hidden="true"></i>';
const available17=i=>i===0||seaData16().visits.includes(i);
const locals17=i=>breeds17.filter(q=>q.port===i);
function fishStart17(source){
 origin17=source;
 if(source==='port')fisher17().port=island16;
 water17=null;tab17=0;pier17()
}
function pier17(){
 const f=fisher17(),id=f.port,k=known17(),next=trophies17.find(q=>q[0]>k);
 const tiles=bays16.map(q=>'<button data-do="lake17_'+q.i+'" class="'+(q.i===id?'focus17':'')+'" style="background-position:'+q.i%2*100+'% '+Math.floor(q.i/2)*50+'%"><span>'+q.name+'<small>'+(available17(q.i)?locals17(q.i).filter(v=>f.best[v.id]).length+' / '+locals17(q.i).length:'去靠岸')+'</small></span></button>').join('');
 const list=locals17(id).map(q=>'<button data-do="fish17_'+q.id+'" class="'+(canFish17(q.id)?'':'locked17')+'">'+fishIcon17(q.id)+'<span>'+(canFish17(q.id)?q.name:'传说')+'</span><small>'+(f.best[q.id]?f.best[q.id]/10+' 厘米':canFish17(q.id)?'待寻':'集满 12 种')+'</small></button>').join('');
 modal('pier17','鱼跃星河','<div class="lead14"><span>鱼谱 '+k+' / 16　·　'+rods17[skill17()]+'竿</span><span>'+seaData16().coins+' 银贝</span></div><div class="places17">'+tiles+'</div><div class="swatches17">'+list+'</div><p class="sub">'+(next?'再记录 '+(next[0]-k)+' 种 · '+next[1]+'　'+next[2]:'十六种鱼均已入谱。龙宫遗梦已开放。')+'</p><div class="actions">'+btn('guide17','鱼谱')+btn('orders17','观测委托')+btn('tank17','观鱼池')+'</div><div class="actions">'+btn('relax17',f.relax?'协助已开':'开启协助')+btn('cast17','在'+bays16[id].name+'下竿',true)+'</div><small class="sub">点鱼可定向下竿。协助模式自动控制拉力，仍可记录鱼谱。</small>')
}
function visitLake17(i){
 if(!bays16[i])return;
 if(!available17(i)){sea16();navigate16(bays16[i].p,i);flash('初次造访需先靠岸，进港后可选垂钓');return}
 fisher17().port=i;save();pier17()
}
function atlas17(page=tab17){
 const f=fisher17();tab17=page;
 const buttons=tiers17.map((s,i)=>'<button data-do="tier17_'+i+'" class="'+(i===page?'focus17':'')+'">'+s+'</button>').join('');
 const cards=breeds17.slice(page*4,page*4+4).map(q=>'<button data-do="detail17_'+q.id+'" class="'+(f.best[q.id]?'':'locked17')+'">'+fishIcon17(q.id)+'<span><strong>'+q.name+'</strong><small>'+bays16[q.port].name+'　·　'+(f.best[q.id]?f.best[q.id]/10+' 厘米':'未记录')+'</small></span></button>').join('');
 modal('guide17','六屿鱼谱　'+known17()+' / 16','<div class="tabs17">'+buttons+'</div><div class="specimens17">'+cards+'</div><p>点击留影，可看习性、位置与最大尺寸。传说鱼在记录十二种后出现。</p><div class="actions">'+btn('pier17','钓场')+btn('tank17','观鱼池',true)+'</div>')
}
function detail17(i){
 const f=fisher17(),q=breeds17[i],owned=f.best[i]>0;tab17=q.rarity;
 modal('detail17',tiers17[q.rarity]+' · '+q.name,'<div class="specimen17">'+fishIcon17(i)+'</div><p>'+q.lore+'</p><p class="mint">'+bays16[q.port].name+'　·　'+(owned?'纪录 '+f.best[i]/10+' 厘米　共 '+f.count[i]+' 次':canFish17(i)?'尚未入谱':'先记录十二种鱼')+'</p><div class="actions">'+btn('guide17','鱼谱')+(owned?btn('add17_'+i,f.pond.includes(i)?'移出鱼池':'留影入池'):'')+(canFish17(i)?btn('fish17_'+i,available17(q.port)?'去钓这条':'前往'+bays16[q.port].name,true):'')+'</div>')
}
function orders17(){
 const f=fisher17(),todo=breeds17.filter(q=>f.best[q.id]&&!f.mail.includes(q.id));
 const cards=todo.map(q=>'<button data-do="mail17_'+q.id+'">'+fishIcon17(q.id)+'<span>'+q.name+'<small>交记录　+'+(10+q.rarity*8)+' 星砂</small></span></button>').join('');
 modal('orders17','守灯人的观测册','<div class="lead14"><span>已寄出 '+f.mail.length+' / 16</span><span>星砂 '+state.dust+'</span></div><p>阿九想知道幼鱼什么时候回港，托你把每种鱼的首次记录寄给他。每种可领一次奖励，观鱼池中的留影照常保留。</p><div class="specimens17">'+cards+'</div>'+(todo.length?'':'<p class="mint">'+(f.mail.length===16?'阿九在海图背面写满了你的发现。':'手头没有待寄的记录，去水边看看吧。')+'</p>')+btn('guide17','查鱼谱')+btn('pier17','回钓场',true)+(todo.length>1?btn('mailAll17','全部寄出 · '+todo.length+' 份'):' '))
}
function send17(i){
 const f=fisher17();if(mode!=='orders17'||!f.best[i]||f.mail.includes(i))return;
 f.mail.push(i);state.dust+=10+breeds17[i].rarity*8;save();chime();orders17()
}
function back17(){
 if(!atWater17())return false;
 if(mode==='pier17'||mode==='tank17'&&origin17==='house'){
  water17=null;
  if(origin17==='port')port16(island16);else if(origin17==='house')cottage11();else closePanel()
 }else if(mode==='detail17')atlas17();else if(mode==='store17')tank17();else pier17();
 return true
}
