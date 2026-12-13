'use strict';
// 固定原版编号。每一行对应一套，按武器、衣、佩、冠、履、披风排序。
const sets=[
 ['青竹',0,1,'#60ce96',[0,1,2,10,13,16]],
 ['流泉',2,2,'#57acff',[3,4,5,11,14,17]],
 ['栖霞',3,3,'#fc5744',[6,7,null,12,15,18]],
 ['月魄',4,0,'#c18aff',[8,null,9]],
 ['白鹭',0,0,'#b6d5d6'],['寒山',0,4,'#8896b1'],
 ['松风',1,1,'#a3cc52'],['绛雪',1,3,'#fa789c'],['碧海',1,2,'#37ddce'],
 ['惊蛰',2,4,'#deb156'],['飞霜',2,0,'#bcc5ff'],['扶桑',3,1,'#dc9545'],
 ['踏歌',3,2,'#5394e2'],['沉沙',4,4,'#dc8052'],['焚心',4,3,'#ff6633'],
 ['听雨',4,1,'#4de0aa'],['九曜',5,0,'#ffda66'],['应龙',5,2,'#637bff'],
 ['朱雀',5,3,'#ff3457'],['昆仑',5,4,'#dd74fc'],
 ['渡口',0,2,'#b29a62'],['行商',1,1,'#a87552'],['云游',2,4,'#db9d54'],['采珠',3,2,'#dea5ac']
];
const ranks=['白','绿','蓝','紫','橙','红'],inks=['#edeade','#7be8a6','#81c7ff','#d7a1ff','#ffba63','#ff8080'];
const disciplines=['雷','风','水','火','土'];
const arts=[
 ['流风诀','对单体造成 200% 攻击伤害',2,'#88fff3'],
 ['花间露','造成 150% 伤害，回复 16% 精',1.5,'#ffadda'],
 ['霜河引','造成 165% 伤害，自身获得护盾',1.65,'#9ecaff'],
 ['烬羽斩','造成 170% 伤害，暴击率增加 40%',1.7,'#ff8766']
];
const marks=['攻击','防御','精上限','神上限','移速','暴击','吸血','闪避',...disciplines.map(n=>n+'伤')];
const unit=k=>k>=4?'%':'',statText=(k,v)=>marks[k]+(v<0?' ':' +')+v+unit(k);
// 行是套装，列是部位。原画索引固定，不跟随测试档的套装编辑。
const wardrobeNames=`
竹影剑 素云袍 青绳结 竹篾额带 轻竹履 青竹披
溪光剑 流泉衣 枫露佩 澜花梳 踏浪履 云涛巾
赤霞剑 栖霞袍 绛绡香囊 霞帔面纱 逐日靴 朱绒氅
月魄弯刀 偃月胸甲 天心玉 弦月额环 银胫战履 望舒斗篷
白鹭羽扇 本色短褂 芦汀羽簪 白布巾 翎羽屐 鹤毛肩衣
凿山槌 熊皮背心 山砾串 貂帽 雪地靴 狼皮围领
松间笛 层叶蓑 松塔坠 青松簪 双齿木屐 叠翠肩衣
折梅伞 桃绵袄 梅花耳坠 报春花环 绣梅鞋 软烟披帛
潮音螺 水手衫 月贝手串 浪纹包头 水纹绑鞋 结网披肩
醒雷鼓 铜鳞甲 震雷印 牛角盔 铜扣胫甲 狮首护肩
霜牙双匕 雪貂长衣 冰凌链 六出冰冠 飞冰刀鞋 霜绒领
向阳杖 暖橘纱衣 日轮胸针 朝阳冠 金翘履 葵瓣短披
引铃绸 旋波舞衣 赤绳踝铃 金穗眉链 飞燕舞鞋 霓裳彩带
卷沙钩 驼皮甲 流沙漏 叠沙巾 缚带沙履 蔽日头巾
业火轮 熔岩重铠 火髓戒 炎角盔 赤炭战靴 焦尾披风
檐雨琴 碧蓑衣 游鱼佩 雨竹笠 青筒雨靴 芭蕉披
观星仪 司辰道衣 定星盘 七星法冠 云汉履 星图大氅
镇海戟 逆鳞甲 虬龙镯 双龙冠 腾渊靴 龙鳞肩甲
凤鸣箜篌 丹羽裙 鸣凤钗 百鸟冠 飞凰履 焰翎翼披
莲华法杖 紫绶祭衣 琉璃莲坠 莲台宝冠 玉台高履 紫雾纱
撑渡桨 桐油围裙 竹渡牌 渔翁笠 芦编草鞋 棕丝蓑
走商飞索 补缀短衣 铜钱袋 旧皮帽 赶路皮靴 邮差挎囊
云游锡杖 赭黄僧衣 菩提念珠 五叶僧帽 十方布鞋 百衲披
照海镜 珠母束衣 珊瑚梳 蚌月钿 明珠履 流珠肩链
`.trim().split('\n').map(row=>row.split(' '));
// 主值与副属性分别定价。渡工耐久、行商赶路、云游客养神、采珠人擅水。
const tradeGear=[
 [[4,2,10],[3,2,8],[13,1,2],[6,7,2],[4,2,10],[2,10,3]],
 [[7,4,5],[3,7,3],[20,5,3],[12,4,4],[11,7,2],[2,4,6]],
 [[9,3,24],[5,3,16],[36,1,4],[28,2,18],[9,3,15],[4,2,25]],
 [[15,10,8],[8,7,4],[52,10,6],[30,5,4],[17,10,5],[6,3,22]]
];
// 手持物按用途独立定值。器乐偏神，重器偏精，轻巧物件偏移速与闪避。
const handStats=[
 [0,7,1],[6,10,2],[13,5,3],[20,6,3],
 [2,4,5],[6,2,14],[4,3,14],[5,7,3],[5,10,5],
 [10,2,22],[11,5,4],[12,3,22],[10,4,10],[19,5,5],
 [20,11,7],[14,3,38],[19,8,10],[25,1,7],[20,3,48],[21,2,65]
];
const relic=[],suits=[];
sets.forEach(([name,q,el,color,old=[]],s)=>{
 const ids=Array.from({length:6},(_,j)=>{
  let id=old[j];
  if(id==null){
   id=gear.length;
   gear.push([wardrobeNames[s][j],j,[[2,5,8,12,18,22],[1,2,4,7,9,11],[8,16,27,39,60,78],[5,10,16,22,32,40],[3,6,10,15,21,26],[1,2,3,4,6,8]][j][q]+s%3])
  }
  let type=s<4?Math.min(s,2):(s+el)%3;
  if(s===3&&j===0)type=3;
  let fx=[[5+(j+s)%3,1+Math.floor(q/2)]];
  if(q>0)fx.push([8+el,1+Math.floor((q+j%2)/2)]);
  if(q>=4)fx.push([5+(j+s+1)%3,1]);
  const trade=j===0&&s<20?handStats[s]:tradeGear[s-20]?.[j];
  if(trade){
   const [base,k,n]=trade;
   gear[id][2]=base;fx=[[k,n],...fx.slice(1).filter(([key])=>key!==k)]
  }
  gear[id][0]=wardrobeNames[s][j];
  relic[id]={s,q,el,color,fx,type,art:s*6+j};
  return id
 });
 suits.push({name,q,el,color,ids,perks:[[2,[0,1,2,3,0][el],[2,2,12,6,2][el]+q],[4,5+s%3,3+q],[6,8+el,5+q*2]]})
});
// 散件独立编号，负数代表不参与任何套装计数。
const looseStart=gear.length;
const looseGear=[
 ['渡头蒲扇',0,5,1,[[4,6]],'茶棚的老翁拿它扇凉，也拿它指路。',45],
 ['蓝布坎肩',1,4,4,[[2,24]],'夹层藏着一小片油布，护住贴身的家书。',55],
 ['鲤鱼木坠',2,26,2,[[5,3]],'船匠从龙骨余料里刻出的红鲤，鳞片上还留着凿痕。',65],
 ['望月兔额带',3,18,1,[[7,3]],'中秋灯市剩下的两截绒布，缝出了两只长耳朵。',60],
 ['踏苔履',4,12,1,[[7,2]],'采药人送来的草鞋，鞋帮沾着深山的青苔。',0,'picked',3,'采集','采草时额外获得一份同种药材'],
 ['归燕披',5,5,1,[[4,5]],'镖师走完第三趟山路，把一肩燕羽留给曾经护路的人。',0,'fights',3,'胜战','入战时首次行动等待缩短四分之一'],
 ['滴泉坠',2,40,2,[[3,12]],'药铺掌柜把煎药前接的第一滴泉水封进琉璃。',0,'brewed',2,'制药','入战时恢复自身 12 神'],
 ['护铃绦',3,22,4,[[1,3]],'铁匠收起第二炉余铜铸成小铃，托你带给山外的风。',0,'made',2,'镇上锻造','入战时获得自身精上限 15% 的护盾'],
 ['青竹剑',0,6,1,[[4,11]],'听泉谷的孩子用竹节记脚程，每走过一座桥就刻下一横。',38],
 ['断水',0,21,4,[[4,-9]],'渡船搁浅那年，船工拿它斩断缆绳，缺口里还嵌着一丝麻。',118],
 ['桃木辟邪剑',0,10,3,[[11,8]],'守庙人托采药客带来的谢礼。符纸经雨不褪，入雾才显朱文。',0,'picked',5,'采集','对雾灵和镜像造成的伤害提高 35%'],
 ['秋水',0,11,2,[[10,24],[3,8]],'蓝穗用江南蚕丝拧成。水面起风时，它总比涟漪先动。',154],
 ['醉月',0,14,3,[[5,4]],'酒铺掌柜封坛时总留半盏，说是给这只葫芦尝鲜。',0,'brewed',4,'制药','战中饮桂花酿或青梅酒，另获两次行动的加速'],
 ['无归',0,18,0,[[6,4]],'桥头无名冢旁拾到的断剑。胜过十二阵后，镖师才肯讲起它的主人。',0,'fights',12,'胜战','自身精不足一半时伤害提高 25%'],
 ['一枝春',0,4,1,[[9,18],[7,5]],'旧扇面上的梅枝从折痕处探出。卖扇人说，合起来才是冬天。',84],
 ['听雨笠',3,14,2,[[1,2]],'篾匠把青布系带打了个活结，夜宿山中也能枕着听雨。',62,null,0,'','雨天入战获得精上限 18% 的护盾']
];
looseGear.forEach(([name,j,v,el,fx],n)=>{
 gear.push([name,j,v]);relic.push({s:-1,loose:true,art:16+n,q:n<4?1:2,el,fx,type:0,color:'#b59660'})
});
// 追加顺序也是旧存档的物品编号。信物到手后，行囊里能读到赠言。
const gifts28={
 [looseStart+10]:'守庙人说，药是给活人吃的，符是给迷路的魂指路的。两件事，你都替我做了。',
 [looseStart+12]:'掌柜笑道，四回熬药，四回没误火候。这一小壶，劳你捎给桥那头的月亮。',
 [looseStart+13]:'镖师摸了摸断口。那年他守在桥头，叫十二户人先走。我是最后一户。'
};
const looseInfo=i=>looseGear[i-looseStart];
const up=i=>state.forge[i]||0,stage=i=>Math.floor(up(i)/5),quality=i=>'#e2c896';
const upCost=i=>2+up(i)+relic[i].q,price=i=>[6,10,16,24,36,50][relic[i].q];
const value=(i,n=up(i))=>gear[i][2]+Math.round(n*[1,1,3,1.6,1,1][gear[i][1]]+n*gear[i][2]*.025);
function counts(ids){let a=sets.map(()=>0);ids.forEach(i=>{if(relic[i].s>=0)a[relic[i].s]++});return a}
function totals(ids=state.wear,owner){
 const v=[21+(state.lv-1)*5+boost(0),4+(state.lv-1)*2+boost(1),120+(state.lv-1)*24+boost(2),42+(state.lv-1)*6+boost(3),100,3,0,0,0,0,0,0,0];
 augment9(v,ids,owner);
 for(const i of ids){
  let j=gear[i][1];v[j===5?1:j]+=value(i);
  for(let [k,a] of relic[i].fx)v[k]+=a
 }
 counts(ids).forEach((n,s)=>{for(let [min,k,a] of suits[s].perks)if(n>=min)v[k]+=a});
 apply11(ids,v);v[7]=Math.min(45,v[7]);return v
}
function equipChange(fn){
 let h=hpMax()-state.hp,m=mpMax()-state.mp;
 fn();state.hp=Math.max(1,hpMax()-h);state.mp=Math.max(0,mpMax()-m);
 save();hud();chime()
}
function pay(n){if(inLab)return true;if(state.dust<n){flash('星砂不足 · 可在行囊挑战镜像');return false}state.dust-=n;return true}
function craft(i){
 if(looseInfo(i))return looseShelf();
 if(!state.owned.includes(i)&&pay(price(i))){gainGear(i);save();chime();bag(tab,i);flash('打造完成 · '+gear[i][0])}
}
function temper(i){
 if(state.owned.includes(i)&&up(i)<15&&pay(upCost(i))){
  equipChange(()=>state.forge[i]=up(i)+1);bag(tab,i);
  if(up(i)%5===0)flash(gear[i][0]+' +'+up(i)+' · '+['','凝光','流萤','星辉'][stage(i)]+'已开启')
 }
}
function prepareParty(s){
 prepareWorld(s);
 let mix=s.hero===1;
 s.hero=Number.isInteger(s.hero)&&people[s.hero]?s.hero:0;s.heading??=3;
 const starter=[...suits[6].ids,...suits[7].ids];
 s.owned=[...new Set([...baseWear,...starter,...s.owned])].filter(i=>Number.isInteger(i)&&!!gear[i]);
 levels.forEach((l,j)=>l.things.forEach(o=>{let i=extraDrops[o.n];if(o.type===8&&s.done[j].includes(o.id)&&i&&!s.owned.includes(i))s.owned.push(i)}));
 const old=s.builds||[mix?s.other:s.wear,mix?s.wear:s.other,suits[6].ids,suits[7].ids];
 s.builds=people.map((_,n)=>baseWear.map((def,j)=>{
  const id=old[n]?.[j];return Number.isInteger(id)&&s.owned.includes(id)&&gear[id][1]===j?id:def
 }));
 s.wear=s.builds[s.hero];delete s.other;
 s.plus??=[0,0,0,0];s.pace??=100;s.forge??={};s.dust??=160;s.version=25;initLife(s);init75(s);initStory8(s);initGrowth9(s);initBook9(s);init10(s);init11(s);init13(s);init14(s);init16(s);init17(s);init18(s);init19(s);init20(s);init21(s);init22(s);init23(s);init25(s);initProgress(s);
 syncParty(s);
 s.loss=people.map((_,i)=>[0,1].map(j=>Number.isSafeInteger(s.loss?.[i]?.[j])?clamp(s.loss[i][j],0,1e7):0));
 s.speed=[1,2,4].includes(s.speed)?s.speed:1;
 s.auto=s.auto===true;
 return s
}
function mirror(){
 closePanel();let type=4+Math.min(3,Math.floor(state.lv/2));
 beginFight({type,n:state.lv,mirror:true})
}
