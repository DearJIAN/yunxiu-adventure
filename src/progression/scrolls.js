'use strict';
// 四条流派各有三个可选招式和一个常驻心法。末式需要先领悟前三节。
const rune9=(name,k,v)=>({name,passive:[k,v],desc:'常驻 · '+statText(k,v)});
const hit9=(name,el,cost,p,more={})=>spell(name,el,cost,(more.target==='all'?'全体':'单体')+Math.round(p*100)+'%'+(more.hits?' · '+more.hits+' 段':'')+
 (more.bad?' · '+namesFx[more.bad]:'')+(more.breakShield?' · 破盾':'')+(more.execute?' · 半血斩杀':'')+(more.crit?' · 暴击 +'+more.crit+'%':'')+(more.delay?' · 推迟行动':'')+(more.selfShield?' · 自身加盾':'')+(more.teamShield?' · 群盾':'')+(more.drain?' · 回精':'')+(more.counter?' · 反击架势':'')+(more.pierce?' · 破甲 2 回合':''),p,more);
const ward9=(name,el,cost,desc,m)=>spell(name,el,cost,desc,0,m);
const crowd9={target:'all'},team9={target:'team'},single9={target:'friend'};
const scrolls9=[
 [
 hit9('双燕归巢',1,8,1.52,{hits:2}),rune9('驭气',4,9),hit9('剑雨听松',2,20,1.55,{...crowd9,hits:3}),hit9('百川归海',1,33,3.1,{...crowd9,hits:5,ult:true}),
 hit9('开山',4,11,1.5,{pierce:true}),rune9('破阵',0,9),hit9('裂金',4,18,2.54,{breakShield:true}),hit9('孤城落日',3,32,3.8,{execute:true,ult:true}),
 hit9('照影',2,9,1.1,{counter:true}),rune9('空明',7,8),hit9('镜湖秋月',2,17,1.8,{counter:true,selfShield:.24}),hit9('剑心无尘',1,28,3.45,{counter:true,crit:55,ult:true}),
 hit9('雷纹',0,9,1.44,{hits:2}),rune9('引电',8,18),hit9('紫电穿云',0,16,1.32,{...crowd9,hits:2}),hit9('天罚九重',0,34,4.92,{hits:6,bad:'stun',ult:true})
 ],[
 ward9('春芽',1,6,'单体回精 32%',{...single9,heal:.32}),rune9('花息',3,22),hit9('落英阵',1,14,1.12,{...crowd9,drain:.24}),ward9('万物生',1,29,'全队回精 72%，净化并提前行动',{...team9,heal:.72,clean:true,haste:true,ult:true}),
 ward9('金针',4,7,'单体净化并加盾 28%',{...single9,clean:true,shield:.28}),rune9('药王经',2,56),ward9('温经汤',3,16,'全队回精 20%，回神 9',{...team9,heal:.2,mana:9}),ward9('还魂引',4,31,'复苏全队、回精 82% 并回神 12',{target:'revive',heal:.82,mana:12,ult:true}),
 hit9('青蛇信',1,8,1.15,{bad:'poison'}),rune9('蚀心',9,18),hit9('忘忧散',4,18,1.28,{...crowd9,bad:'seal',chance:.7}),hit9('千蝶乱',1,29,2.48,{...crowd9,hits:4,bad:'poison',ult:true}),
 hit9('涌泉',2,9,1.3,{drain:.26}),rune9('润泽',10,18),ward9('水月镜',2,15,'单体回神 32，加盾 24%',{target:'other',mana:32,shield:.24}),hit9('碧海潮生',2,31,2.58,{...crowd9,teamShield:.28,ult:true})
 ],[
 hit9('霜刃',2,8,1.53,{hits:2}),rune9('寒魄',10,18),hit9('冰棱阵',2,20,1.28,{...crowd9,bad:'ice',chance:.45}),hit9('千峰雪',2,34,2.69,{...crowd9,bad:'ice',ult:true}),
 hit9('飞焰',3,10,1.8),rune9('离火',11,18),hit9('炎蛇',3,17,2.68,{hits:3}),hit9('日坠长河',3,36,3.74,{...crowd9,hits:2,ult:true}),
 hit9('叩雷',0,10,1.3,{delay:.4}),rune9('天音',8,18),hit9('雷矛',0,17,2.42,{pierce:true}),hit9('神霄五殛',0,35,5.5,{hits:5,ult:true}),
 hit9('岩突',4,9,1.29,{selfShield:.21}),rune9('山骨',1,10),hit9('崩岳',4,21,1.49,{...crowd9,breakShield:true}),hit9('山河印',4,32,3.09,{...crowd9,delay:.34,ult:true})
 ],[
 ward9('铁壁',4,9,'我方单体获得 46% 护盾',{...single9,shield:.46}),rune9('固本',1,12),hit9('镇关',4,17,1.9,{teamShield:.14}),ward9('不动明王',4,29,'全体加盾 62%，净化并回精 16%',{...team9,shield:.62,clean:true,heal:.16,ult:true}),
 hit9('焰舞',3,8,1.45,{crit:35}),rune9('凤仪',5,11),hit9('朱羽散',3,17,1.35,{...crowd9,hits:3}),hit9('浴火朝阳',3,30,2.96,{...crowd9,teamShield:.16,ult:true}),
 hit9('拂柳',1,8,1.23,{delay:.32}),rune9('踏云',4,14),ward9('云梭',1,15,'队友提前行动，回神 14',{...team9,mana:14,haste:true}),hit9('八方归风',1,30,2.67,{...crowd9,delay:.48,ult:true}),
 hit9('星坠',0,10,1.4,{bad:'seal'}),rune9('夜明',3,26),ward9('星盘',2,17,'全体回神 12，加盾 16%',{...team9,mana:12,shield:.16}),hit9('天枢列宿',0,35,2.68,{...crowd9,hits:4,bad:'stun',ult:true})
 ]
];
scrolls9.forEach((book,h)=>book.forEach((s,i)=>{s.icon=h*6+(i%4===3?5:(Math.floor(i/4)+i)%5);s.branch=Math.floor(i/4)}))
