/* _cal.js — thư viện dùng chung của khu 05-calendar: ngày giờ vi/en/ja, dữ liệu sự kiện mẫu, lưới giờ có kéo-thả, nháp sự kiện.
   Nạp SAU core.js. Dữ liệu người dùng tạo lưu localStorage (tiền tố tcnp-cal-), bọc try/catch. */
(function(){
'use strict';
var TCN=window.TCN,P=TCN.params,D=TCN.data;
var CAL=window.CAL={},MEM={};
function Z(n){return n<10?'0'+n:''+n}
function L(o){return TCN.t(o)}
CAL.L=L;CAL.Z=Z;
/* Cài đặt (T205r): đọc TCNPrefs nếu có; chỉ dùng khi người dùng đã đổi khác mặc định, nếu không giữ hành vi cũ. */
try{if(!window.TCNPrefs&&document.readyState==='loading')document.write('<script src="'+TCN.root+'assets/js/prefs.js"><\/script>')}catch(e){}
function pf(k){try{var p=window.TCNPrefs;return (p&&!p.isDefault(k))?p.get(k):undefined}catch(e){return undefined}}
CAL.pf=pf;
CAL.esc=function(s){return String(s==null?'':s).replace(/[&<>"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]})};
var esc=CAL.esc;

/* ---------- lưu trữ ---------- */
CAL.store=function(k,v){
  var key='tcnp-cal-'+k;
  try{
    if(v===undefined){var r=localStorage.getItem(key);return r?JSON.parse(r):null}
    if(v===null)localStorage.removeItem(key);else localStorage.setItem(key,JSON.stringify(v));
  }catch(e){if(v===undefined)return MEM[k]===undefined?null:MEM[k];MEM[k]=(v===null?undefined:v)}
};

/* ---------- chuỗi dùng chung ---------- */
var S=CAL.S={
 today:{vi:'Hôm nay',en:'Today',ja:'今日'},allday:{vi:'Cả ngày',en:'All-day',ja:'終日'},
 day:{vi:'Ngày',en:'Day',ja:'日'},week:{vi:'Tuần',en:'Week',ja:'週'},month:{vi:'Tháng',en:'Month',ja:'月'},list:{vi:'Danh sách',en:'List',ja:'リスト'},
 viewOnly:{vi:'Bạn chỉ có quyền xem lịch',en:'You have view-only access to the calendar',ja:'カレンダーは閲覧のみ可能です'},
 prev:{vi:'Trước',en:'Previous',ja:'前へ'},next:{vi:'Sau',en:'Next',ja:'次へ'},
 noteOpen:{vi:'Mở ghi chú sự kiện',en:'Open event note',ja:'予定のノートを開く'},
 pending:{vi:'Chưa đồng bộ',en:'Not synced',ja:'未同期'},
 none:{vi:'Không có sự kiện',en:'No events',ja:'予定はありません'}
};

/* ---------- ngày ---------- */
CAL.today=new Date(2026,9,26);          /* "hôm nay" của prototype: Thứ Hai 26/10/2026 */
CAL.t0=Date.now();
CAL.now=function(){return Math.min(1439,640+Math.floor((Date.now()-CAL.t0)/60000))};   /* 10:40 + thời gian đã trôi */
CAL.key=function(d){return d.getFullYear()+'-'+Z(d.getMonth()+1)+'-'+Z(d.getDate())};
CAL.parse=function(k){var a=String(k).split('-');return new Date(+a[0],+a[1]-1,+a[2])};
CAL.add=function(d,n){return new Date(d.getFullYear(),d.getMonth(),d.getDate()+n)};
CAL.addM=function(d,n){return new Date(d.getFullYear(),d.getMonth()+n,1)};
CAL.idx=function(d){return Math.round(Date.UTC(d.getFullYear(),d.getMonth(),d.getDate())/864e5)};
CAL.fromIdx=function(i){var d=new Date(i*864e5);return new Date(d.getUTCFullYear(),d.getUTCMonth(),d.getUTCDate())};
CAL.isToday=function(d){return CAL.key(d)===CAL.key(CAL.today)};
CAL.wso=function(){var f=pf('region.firstDay');if(f==='mon')return 1;if(f==='sun')return 0;if(f==='sat')return 6;return P.lang==='vi'?1:0};           /* tuần bắt đầu: vi = Thứ Hai, en/ja = Chủ Nhật (NFR-012) */
CAL.weekStart=function(d){return CAL.add(d,-((d.getDay()-CAL.wso()+7)%7))};
CAL.sel=function(d){if(d){CAL.store('sel',CAL.key(d));return d}var k=CAL.store('sel');return k?CAL.parse(k):CAL.today};
var MEN=['January','February','March','April','May','June','July','August','September','October','November','December'];
var DV=['Chủ Nhật','Thứ Hai','Thứ Ba','Thứ Tư','Thứ Năm','Thứ Sáu','Thứ Bảy'],DVS=['CN','T2','T3','T4','T5','T6','T7'];
var DE=['Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'],DES=['Sun','Mon','Tue','Wed','Thu','Fri','Sat'];
var DJ=['日','月','火','水','木','金','土'];
CAL.dowS=function(i){return P.lang==='vi'?DVS[i]:P.lang==='ja'?DJ[i]:DES[i]};
CAL.dowL=function(i){return P.lang==='vi'?DV[i]:P.lang==='ja'?DJ[i]+'曜日':DE[i]};
CAL.dowLow=function(i){var s=CAL.dowL(i);return P.lang==='vi'?s.charAt(0).toLowerCase()+s.slice(1):s};
CAL.fmt=function(d,k){
  var l=P.lang,y=d.getFullYear(),m=d.getMonth(),n=d.getDate(),w=d.getDay(),M3=MEN[m].slice(0,3);
  if(k==='month')return l==='vi'?'Tháng '+(m+1)+', '+y:l==='ja'?y+'年'+(m+1)+'月':MEN[m]+' '+y;
  if(k==='dm')return l==='vi'?n+'/'+(m+1):l==='ja'?(m+1)+'月'+n+'日':M3+' '+n;
  if(k==='dmy')return l==='vi'?n+'/'+(m+1)+'/'+y:l==='ja'?y+'年'+(m+1)+'月'+n+'日':M3+' '+n+', '+y;
  if(k==='mid')return l==='vi'?CAL.dowL(w)+', '+n+'/'+(m+1):l==='ja'?(m+1)+'月'+n+'日（'+DJ[w]+'）':DES[w]+', '+M3+' '+n;
  return l==='vi'?CAL.dowL(w)+', '+n+'/'+(m+1)+'/'+y:l==='ja'?y+'年'+(m+1)+'月'+n+'日（'+CAL.dowL(w)+'）':CAL.dowL(w)+', '+MEN[m]+' '+n+', '+y;
};
CAL.h24=function(){var f=pf('region.time24');return f==='24'?true:f==='12'?false:P.lang!=='en'};
CAL.t=function(m){m=((m%1440)+1440)%1440;var h=Math.floor(m/60),mm=m%60,a=h<12,h12=h%12||12;
  if(CAL.h24())return Z(h)+':'+Z(mm);
  if(P.lang==='vi')return h12+':'+Z(mm)+' '+(a?'SA':'CH');
  if(P.lang==='ja')return (a?'午前':'午後')+h12+':'+Z(mm);
  return h12+':'+Z(mm)+' '+(a?'AM':'PM')};
CAL.hr=function(h){var a=h%24<12,h12=h%12||12;
  if(CAL.h24())return Z(h)+':00';
  if(P.lang==='vi')return h12+' '+(a?'SA':'CH');if(P.lang==='ja')return (a?'午前':'午後')+h12+'時';
  return h12+' '+(a?'AM':'PM')};
CAL.range=function(s,e){return CAL.t(s)+(P.lang==='en'?' – ':'–')+CAL.t(e)};
CAL.dur=function(m){var h=Math.floor(m/60),mm=m%60,l=P.lang;
  if(l==='vi')return (h?h+' giờ':'')+(h&&mm?' ':'')+(mm?mm+' phút':'');
  if(l==='ja')return (h?h+'時間':'')+(mm?mm+'分':'');
  return (h?h+' hr':'')+(h&&mm?' ':'')+(mm?mm+' min':'')};

/* ---------- múi giờ (độ lệch tính tại 26/10/2026, đã tính giờ mùa hè) ---------- */
CAL.zones=[
 {id:'hn',off:420,vi:'Hà Nội',en:'Hanoi',ja:'ハノイ',ab:'ICT'},
 {id:'tokyo',off:540,vi:'Tokyo',en:'Tokyo',ja:'東京',ab:'JST'},
 {id:'seoul',off:540,vi:'Seoul',en:'Seoul',ja:'ソウル',ab:'KST'},
 {id:'bkk',off:420,vi:'Bangkok',en:'Bangkok',ja:'バンコク',ab:'ICT'},
 {id:'sg',off:480,vi:'Singapore',en:'Singapore',ja:'シンガポール',ab:'SGT'},
 {id:'syd',off:660,vi:'Sydney',en:'Sydney',ja:'シドニー',ab:'AEDT',dst:'au'},
 {id:'par',off:60,vi:'Paris',en:'Paris',ja:'パリ',ab:'CET',dst:'eu'},
 {id:'lon',off:0,vi:'London',en:'London',ja:'ロンドン',ab:'GMT',dst:'eu'},
 {id:'ny',off:-240,vi:'New York',en:'New York',ja:'ニューヨーク',ab:'EDT',dst:'us'},
 {id:'la',off:-420,vi:'Los Angeles',en:'Los Angeles',ja:'ロサンゼルス',ab:'PDT',dst:'us'}
];
CAL.zone=function(id){for(var i=0;i<CAL.zones.length;i++)if(CAL.zones[i].id===id)return CAL.zones[i];return CAL.zones[0]};
CAL.zname=function(z){z=typeof z==='string'?CAL.zone(z):z;return z[P.lang]||z.en};
CAL.utc=function(off){var a=Math.abs(off);return 'UTC'+(off<0?'−':'+')+Math.floor(a/60)+(a%60?':'+Z(a%60):'')};
CAL.delta=function(tz){return CAL.zone(tz||'hn').off-CAL.zone('hn').off};
CAL.toDev=function(k,s,tz){var tot=CAL.idx(CAL.parse(k))*1440+s-CAL.delta(tz),di=Math.floor(tot/1440);return {date:CAL.key(CAL.fromIdx(di)),s:tot-di*1440}};
CAL.fromDev=function(k,s,tz){var tot=CAL.idx(CAL.parse(k))*1440+s+CAL.delta(tz),di=Math.floor(tot/1440);return {date:CAL.key(CAL.fromIdx(di)),s:tot-di*1440}};

/* ---------- màu (kèm tên + hình để không chỉ dựa vào màu — NFR-022) ---------- */
CAL.colors=[
 {n:1,vi:'Xanh ngọc',en:'Teal',ja:'青緑',g:'●'},{n:2,vi:'Xanh dương',en:'Blue',ja:'青',g:'▲'},
 {n:3,vi:'Tím',en:'Purple',ja:'紫',g:'■'},{n:4,vi:'Hồng',en:'Pink',ja:'ピンク',g:'◆'},
 {n:5,vi:'Cam',en:'Orange',ja:'オレンジ',g:'★'},{n:6,vi:'Vàng',en:'Yellow',ja:'黄',g:'✚'},
 {n:7,vi:'Xanh lá',en:'Green',ja:'緑',g:'▼'},{n:8,vi:'Xám',en:'Gray',ja:'グレー',g:'♥'}
];
CAL.cname=function(n){var c=CAL.colors[(n||1)-1];return c[P.lang]||c.en};

/* ---------- dữ liệu sự kiện mẫu ---------- */
var TK=CAL.key(CAL.today);
function dow(n){return function(d){return d.getDay()===n}}
function wkd(d){var w=d.getDay();return w>0&&w<6}
var A=['u1','u2','u3','u6'];
var R=[
 {id:'e0',title:'Stand-up buổi sáng',s:525,e:540,color:8,loc:'Google Meet',note:false,att:A,rep:{k:'weekly',n:1,days:[1,2,3,4,5],end:{t:'never'}},on:wkd},
 {id:'e1',title:D.events[0].title,s:540,e:600,color:1,loc:D.events[0].loc,note:true,att:D.events[0].attendees,rep:{k:'weekly',n:1,days:[1],end:{t:'date',v:'2026-12-31'}},on:dow(1)},
 {id:'e2',title:D.events[1].title,s:690,e:750,color:3,loc:'https://meet.example.com/kuma-dev',note:true,att:D.events[1].attendees,tz:'tokyo',date:TK},
 {id:'e3',title:D.events[2].title,s:750,e:810,color:6,loc:D.events[2].loc,note:false,att:D.events[2].attendees,date:TK},
 {id:'e4',title:D.events[3].title,s:900,e:975,color:2,loc:'',note:true,att:D.events[3].attendees,date:TK},
 {id:'e5',title:D.events[4].title,s:990,e:1050,color:4,loc:D.events[4].loc,note:false,att:D.events[4].attendees,date:TK},
 {id:'e9',title:'Chuẩn bị demo thứ Sáu',s:930,e:990,color:1,loc:'Phòng Sen · 3F',note:false,att:['u1','u6'],date:TK},
 {id:'eo1',title:'Gửi báo giá cho Kuma',s:825,e:855,color:6,loc:'',note:false,att:['u1'],date:TK,off:true,onlyOff:true},
 {id:'e6',title:'Demo tuần',s:960,e:1020,color:2,loc:'Phòng Sen · 3F',note:true,att:A,rep:{k:'weekly',n:1,days:[5],end:{t:'never'}},on:dow(5)},
 {id:'e7',title:'1:1 Linh – Quân',s:600,e:645,color:4,loc:'Quán cà phê Cộng',note:false,att:['u1','u2'],rep:{k:'weekly',n:1,days:[4],end:{t:'never'}},on:dow(4)},
 {id:'e8',title:'顧客レビュー（Kuma）',s:840,e:930,color:3,loc:'Google Meet',note:true,att:['u1','u3'],tz:'tokyo',rep:{k:'weekly',n:1,days:[3],end:{t:'never'}},on:dow(3)},
 {id:'a1',title:'Khám sức khỏe định kỳ',s:480,e:540,color:7,loc:'Bệnh viện Việt Pháp',note:false,att:['u1'],date:'2026-10-27'},
 {id:'a2',title:'Hà nghỉ phép',s:0,e:1440,allDay:true,color:7,loc:'',note:false,att:['u6'],date:'2026-10-28'},
 {id:'a3',title:'Workshop UX',s:780,e:900,color:3,loc:'Phòng Tre · 2F',note:true,att:['u1','u2','u3','u6'],date:'2026-10-29'},
 {id:'a4',title:'Call Tokyo ⇄ Hà Nội',s:840,e:900,color:2,loc:'Google Meet',note:false,att:['u1','u3','u5'],tz:'tokyo',date:'2026-10-29'},
 {id:'a5',title:'Phỏng vấn ứng viên',s:870,e:930,color:5,loc:'Phòng Sen · 3F',note:false,att:['u1','u2'],date:'2026-10-29'},
 {id:'a6',title:'Nộp báo cáo tháng',s:0,e:1440,allDay:true,color:6,loc:'',note:false,att:['u1'],date:'2026-10-30'},
 {id:'a7',title:'Trưa Halloween cả team',s:720,e:780,color:5,loc:'Quán Cơm Nhà',note:false,att:A,date:'2026-10-31'},
 {id:'a8',title:'文化の日（日本は祝日）',s:0,e:1440,allDay:true,color:6,loc:'',note:false,att:['u3','u5'],date:'2026-11-03'},
 {id:'a9',title:'Review quý với Tokyo',s:600,e:690,color:2,loc:'Google Meet',note:true,att:['u1','u2','u3'],tz:'tokyo',date:'2026-11-05'},
 {id:'b1',title:'Hạn beta nội bộ',s:0,e:1440,allDay:true,color:4,loc:'',note:true,att:A,date:'2026-11-15'},
 {id:'b2',title:'Tiệc cuối năm',s:1110,e:1260,color:5,loc:'Nhà hàng Hoa Sen',note:true,att:['u1','u2','u3','u4','u5','u6'],date:'2026-11-20'},
 {id:'b3',title:'勤労感謝の日',s:0,e:1440,allDay:true,color:6,loc:'',note:false,att:['u3'],date:'2026-11-23'},
 {id:'b4',title:'Phát hành bản beta',s:0,e:1440,allDay:true,color:1,loc:'',note:true,att:A,date:'2026-12-15'}
];
function occurs(n,d){
  var k=CAL.key(d);if(k===n.date)return true;
  if(!n.rep||n.rep.k==='none'||k<n.date)return false;
  var r=n.rep,st=CAL.parse(n.date),df=CAL.idx(d)-CAL.idx(st),stp=r.n||1;
  if(r.end){if(r.end.t==='date'&&k>r.end.v)return false}
  if(r.k==='daily')return df%stp===0;
  if(r.k==='weekly'){var wk=Math.floor((CAL.idx(CAL.weekStart(d))-CAL.idx(CAL.weekStart(st)))/7);return wk%stp===0&&(r.days||[st.getDay()]).indexOf(d.getDay())>=0}
  if(r.k==='monthly'){var mo=(d.getFullYear()-st.getFullYear())*12+d.getMonth()-st.getMonth();return mo%stp===0&&d.getDate()===st.getDate()}
  return false;
}
function raw(d){
  var k=CAL.key(d),o=[];
  R.forEach(function(r){
    if(r.date?r.date===k:r.on(d)){if(r.onlyOff&&P.offline!=='1')return;var e=Object.assign({},r,{date:k,oid:r.id+'@'+k});delete e.on;o.push(e)}
  });
  (CAL.store('new')||[]).forEach(function(n){if(occurs(n,d))o.push(Object.assign({},n,{oid:n.id+'@'+k,date:k,user:true}))});
  return o;
}
function isDel(e,dl){for(var i=0;i<dl.length;i++){var x=dl[i];if(x===e.oid||x==='ALL:'+e.id)return true;if(x.indexOf('FROM:'+e.id+':')===0&&e.date>=x.split(':')[2])return true}return false}
CAL.loaded=function(d){if(P.offline!=='1')return true;var m=(d.getFullYear()-CAL.today.getFullYear())*12+d.getMonth()-CAL.today.getMonth();return Math.abs(m)<=2};
CAL.eventsOn=function(d){
  if(P.state==='empty'||!CAL.loaded(d))return [];
  var k=CAL.key(d),mv=CAL.store('moves')||{},dl=CAL.store('del')||[];
  var o=raw(d).filter(function(e){return !isDel(e,dl)&&!mv[e.oid]});
  Object.keys(mv).forEach(function(oid){
    var m=mv[oid];if(m.date!==k)return;
    var src=oid.split('@')[1],f=raw(CAL.parse(src)).filter(function(e){return e.oid===oid})[0];
    if(f&&!isDel(f,dl))o.push(Object.assign({},f,{s:m.s,e:m.e,date:k,moved:true}));
  });
  o.sort(function(a,b){return (b.allDay?1:0)-(a.allDay?1:0)||a.s-b.s||a.e-b.e});
  return o;
};
CAL.byOid=function(oid){
  var src=String(oid||'').split('@')[1];if(!src)return null;
  var f=raw(CAL.parse(src)).filter(function(e){return e.oid===oid})[0];if(!f)return null;
  var m=(CAL.store('moves')||{})[oid];if(m)f=Object.assign({},f,{s:m.s,e:m.e,date:m.date,moved:true});return f;
};
CAL.current=function(){return CAL.byOid(CAL.store('cur'))||CAL.byOid('e1@'+TK)};
CAL.moveEvent=function(oid,date,s,e){var mv=CAL.store('moves')||{},old=mv[oid]||null;mv[oid]={date:date,s:s,e:e};CAL.store('moves',mv);return old};
CAL.undoMove=function(oid,old){var mv=CAL.store('moves')||{};if(old)mv[oid]=old;else delete mv[oid];CAL.store('moves',mv)};
CAL.delEvent=function(oid,scope){
  var e=CAL.byOid(oid)||{id:oid.split('@')[0],date:oid.split('@')[1]},dl=CAL.store('del')||[],x=scope==='all'?'ALL:'+e.id:scope==='future'?'FROM:'+e.id+':'+e.date:oid;
  dl.push(x);CAL.store('del',dl);return x;
};
CAL.undoDel=function(x){var dl=(CAL.store('del')||[]).filter(function(y){return y!==x});CAL.store('del',dl)};

/* ---------- nháp sự kiện (chia sẻ giữa EDIT và các sheet con) ---------- */
CAL.defDur=function(){var d=pf('cal.duration');return d>0?d:60};
CAL.defRemind=function(){var r=pf('cal.reminder');return r==null?15:r};
CAL.remindText=function(m){var l=P.lang;if(m===0)return L({vi:'Đúng giờ',en:'At time of event',ja:'開始時刻'});if(m>=1440){var d=Math.round(m/1440);return L({vi:d+' ngày trước',en:d+(d>1?' days':' day')+' before',ja:d+'日前'})}if(m>=60&&m%60===0){var h=m/60;return L({vi:h+' giờ trước',en:h+(h>1?' hr':' hr')+' before',ja:h+'時間前'})}return L({vi:m+' phút trước',en:m+' min before',ja:m+'分前'})};
CAL.defDraft=function(){return {title:'',allDay:false,date:CAL.key(CAL.sel()),s:900,e:900+CAL.defDur(),tz:'hn',rep:{k:'none'},att:['u1'],loc:'',color:1,noteDoc:true,remind:CAL.defRemind()}};
CAL.draft=function(){var d=CAL.store('draft');return d||CAL.defDraft()};
CAL.saveDraft=function(d,fl){d._ts=Date.now();if(fl)Object.assign(d,fl);CAL.store('draft',d);return d};
CAL.newDraft=function(o){var d=Object.assign(CAL.defDraft(),o||{});d._fresh=true;return CAL.saveDraft(d)};
CAL.sub=function(id){var d=CAL.draft();d._inflow=true;CAL.saveDraft(d);TCN.go(id,'up')};
CAL.draftFromEvent=function(e){
  var w=CAL.fromDev(e.date,e.s,e.tz),dur=e.e-e.s;
  return {title:e.title,allDay:!!e.allDay,date:e.allDay?e.date:w.date,s:e.allDay?540:w.s,e:e.allDay?600:w.s+dur,tz:e.tz||'hn',rep:e.rep||{k:'none'},att:(e.att||['u1']).slice(),loc:e.loc||'',color:e.color,noteDoc:!!e.note,remind:CAL.defRemind(),oid:e.oid,id:e.id};
};
CAL.saveEvent=function(dr){
  var c=dr.allDay?{date:dr.date,s:0}:CAL.toDev(dr.date,dr.s,dr.tz),dur=dr.e-dr.s;
  var ev={id:'n'+Date.now(),title:dr.title,date:c.date,s:dr.allDay?0:c.s,e:dr.allDay?1440:c.s+dur,allDay:!!dr.allDay,color:dr.color,loc:dr.loc,note:!!dr.noteDoc,att:dr.att,tz:dr.tz,rep:dr.rep,off:P.offline==='1'};
  var l=CAL.store('new')||[];l.push(ev);CAL.store('new',l);CAL.store('fresh',ev.id+'@'+ev.date);CAL.store('draft',null);return ev;
};

/* ---------- lặp lại: câu mô tả + các lần kế tiếp ---------- */
CAL.repText=function(r,dt){
  r=r||{k:'none'};var l=P.lang,n=r.n||1,d=dt||CAL.today,out='',days=(r.days||[d.getDay()]).slice().sort(function(a,b){return ((a-CAL.wso()+7)%7)-((b-CAL.wso()+7)%7)});
  if(r.k==='none')return L({vi:'Không lặp',en:'Does not repeat',ja:'繰り返しなし'});
  var wkdays=days.join()==='1,2,3,4,5';
  function names(){return days.map(function(x){return l==='ja'?DJ[x]+'曜日':CAL.dowLow(x)}).join(l==='ja'?'・':', ')}
  if(r.k==='daily')out=l==='vi'?(n>1?'Mỗi '+n+' ngày':'Mỗi ngày'):l==='ja'?(n>1?n+'日ごと':'毎日'):(n>1?'Every '+n+' days':'Every day');
  else if(r.k==='weekly'){
    if(wkdays&&n===1)out=l==='vi'?'Các ngày trong tuần':l==='ja'?'平日（月〜金）':'Every weekday';
    else out=l==='vi'?(n>1?'Mỗi '+n+' tuần vào '+names():'Mỗi '+names()):l==='ja'?(n>1?n+'週間ごとの'+names():'毎週'+names()):(n>1?'Every '+n+' weeks on '+names():'Every '+names());
  }else if(r.k==='monthly')out=l==='vi'?(n>1?'Mỗi '+n+' tháng vào ngày '+d.getDate():'Mỗi tháng vào ngày '+d.getDate()):l==='ja'?(n>1?n+'か月ごと'+d.getDate()+'日':'毎月'+d.getDate()+'日'):(n>1?'Every '+n+' months on day '+d.getDate():'Every month on day '+d.getDate());
  var en=r.end||{t:'never'};
  if(en.t==='date'&&en.v){var ed=CAL.parse(en.v),f=ed.getFullYear()===d.getFullYear()?'dm':'dmy',x=CAL.fmt(ed,f);out+=l==='vi'?', đến '+x:l==='ja'?'、'+x+'まで':', until '+x}
  if(en.t==='count'&&en.v)out+=l==='vi'?', '+en.v+' lần':l==='ja'?'、'+en.v+'回':', '+en.v+' times';
  return out;
};
CAL.occList=function(r,dt,max){
  var o=[],st=dt,i,d,probe={id:'x',date:CAL.key(dt),rep:r};max=max||5;
  if(!r||r.k==='none')return [dt];
  for(i=0;i<800&&o.length<max;i++){d=CAL.add(dt,i);if(occurs(probe,d)){
    if(r.end&&r.end.t==='count'&&o.length>=r.end.v)break;o.push(d)}}
  return o;
};

/* ---------- gõ ngôn ngữ tự nhiên (US-0703): "Họp 3pm mai", "明日15時 会議" ---------- */
CAL.norm=function(s){return String(s).normalize('NFD').replace(/[̀-ͯ]/g,'').replace(/đ/g,'d').replace(/Đ/g,'d').toLowerCase()};
CAL.parseNL=function(txt){
  var s=' '+txt+' ',r={day:null,s:null,title:''},m;
  function cut(re){var mm=s.match(re);if(mm)s=s.replace(mm[0],' ');return mm}
  if(cut(/(?:^|\s)(?:ngày kia|ngày mốt|mốt|day after tomorrow)(?=\s)|明後日/i))r.day=2;
  else if(cut(/(?:^|\s)(?:ngày mai|mai|tomorrow|tmr)(?=\s)|明日/i))r.day=1;
  else if(cut(/(?:^|\s)(?:hôm nay|today)(?=\s)|今日/i))r.day=0;
  else{
    var wd=null;
    if((m=cut(/(?:^|\s)thứ\s*(hai|ba|tư|bốn|năm|sáu|bảy)(?=\s)/i)))wd={hai:1,ba:2,'tư':3,'bốn':3,'năm':4,'sáu':5,'bảy':6}[m[1].toLowerCase()];
    else if((m=cut(/(?:^|\s)chủ nhật(?=\s)/i)))wd=0;
    else if((m=cut(/(?:^|\s)t([2-7])(?=\s)/i)))wd=+m[1]-1;
    else if((m=cut(/(?:^|\s)(mon|tue|wed|thu|fri|sat|sun)[a-z]*day(?=\s)/i)))wd={mon:1,tue:2,wed:3,thu:4,fri:5,sat:6,sun:0}[m[1].toLowerCase()];
    else if((m=cut(/([月火水木金土日])曜日?/)))wd=DJ.indexOf(m[1]);
    if(wd!==null&&wd!==undefined&&!isNaN(wd)){var off=(wd-CAL.today.getDay()+7)%7;r.day=off===0?7:off}
  }
  var h=null,mi=0,ap=null;
  if((m=cut(/(午前|午後)?\s*(\d{1,2}):(\d{2})\s*(am|pm)?/i))){h=+m[2];mi=+m[3];ap=(m[4]||m[1]||'').toLowerCase()}
  else if((m=cut(/(午前|午後)?\s*(\d{1,2})\s*(am|pm)(?![a-z])/i))){h=+m[2];ap=(m[3]||m[1]||'').toLowerCase()}
  else if((m=cut(/(午前|午後)?\s*(\d{1,2})\s*(?:giờ|h|時)\s*(\d{1,2})?\s*(?:phút|分)?(?:\s*(chiều|tối|sáng)(?=\s))?/i))){h=+m[2];mi=m[3]?+m[3]:0;ap=(m[1]||m[4]||'').toLowerCase()}
  if(h!==null&&h<24){
    if(!ap&&h<12&&/(chiều|tối|evening|午後)/i.test(txt))ap='pm';
    if(ap==='pm'||ap==='午後'||ap==='chiều'||ap==='tối'){if(h<12)h+=12}else if((ap==='am'||ap==='午前'||ap==='sáng')&&h===12)h=0;
    r.s=h*60+Math.min(59,mi);
  }
  s=s.replace(/(?:^|\s)(?:lúc|vào lúc|vào|at|on)(?=\s)/gi,' ').replace(/^\s*[にで]\s*/,'').replace(/\s+/g,' ').trim();
  r.title=s;return r;
};

/* ---------- dựng HTML dùng chung ---------- */
CAL.avStack=function(ids,max){
  max=max||3;var h='<span class="avatar-stack">';
  ids.slice(0,max).forEach(function(id){h+=TCN.avatar(TCN.user(id),'xs')});
  if(ids.length>max)h+='<span class="avatar xs" style="background:var(--ink-3)">+'+(ids.length-max)+'</span>';
  return h+'</span>';
};
CAL.metaLine=function(e){
  var p=[];if(e.loc)p.push(esc(e.loc));
  if(e.tz&&e.tz!=='hn'&&!e.allDay){var w=CAL.fromDev(e.date,e.s,e.tz);p.push(CAL.t(w.s)+' '+CAL.zone(e.tz).ab)}
  return p.join(' · ');
};
CAL.pendTag=function(e){return (P.offline==='1'&&(e.off||e.user&&e.off))?'<span class="cal-pend"><i></i>'+L(S.pending)+'</span>':''};
CAL.rowHTML=function(e,o){
  o=o||{};
  var time=e.allDay?'<span class="cal-ad-tag">'+L(S.allday)+'</span>':'<span class="cal-rt"><b>'+CAL.t(e.s)+'</b><small>'+CAL.t(e.e)+'</small></span>';
  var pend=P.offline==='1'&&e.off;
  var note=e.note?'<button class="cal-noteb" data-go="SCR-EVN-NOTE" aria-label="'+esc(L(S.noteOpen))+'"><i data-icon="note" data-c="sm"></i></button>':'';
  var ml=CAL.metaLine(e);
  return '<div class="cal-row'+(pend?' pend':'')+(o.fresh&&CAL.store('fresh')===e.oid?' fresh':'')+'" role="button" tabindex="0" data-oid="'+e.oid+'" data-go="SCR-CAL-EVENT" style="--ec:var(--c'+e.color+')">'+time+'<span class="cal-bar"></span><span class="txt"><span class="t1 ellipsis">'+esc(e.title)+'</span>'+(ml?'<span class="t2 ellipsis">'+ml+'</span>':'')+(pend?'<span class="cal-pend" style="align-self:flex-start;margin-top:2px"><i></i>'+L(S.pending)+'</span>':'')+'</span><span class="trail">'+(o.av?CAL.avStack(e.att||[],3):'')+note+'</span></div>';
};
CAL.switcher=function(active){
  var it=[['SCR-CAL-DAY',S.day],['SCR-CAL-WEEK',S.week],['SCR-CAL-MONTH',S.month],['SCR-CAL-AGENDA',S.list]];
  return '<div class="cal-seg" role="tablist"><i class="ind" style="transform:translateX('+active*100+'%)"></i>'+it.map(function(x,i){return '<button role="tab" aria-selected="'+(i===active)+'" class="'+(i===active?'on':'')+'" data-i="'+i+'" data-go="'+x[0]+'" data-t="fade">'+L(x[1])+'</button>'}).join('')+'</div>';
};
CAL.segMount=function(sel,active){
  TCN.render(sel,CAL.switcher(active));
  var ind=document.querySelector(sel+' .ind'),prev=null;
  try{prev=sessionStorage.getItem('tcnp-cal-seg');sessionStorage.removeItem('tcnp-cal-seg')}catch(e){}
  if(ind&&prev!==null&&+prev!==active){
    ind.style.transition='none';ind.style.transform='translateX('+(+prev*100)+'%)';void ind.offsetWidth;
    ind.style.transition='';ind.style.transform='translateX('+(active*100)+'%)';
  }
};
CAL.headHTML=function(){
  return '<div class="cal-head"><h2 class="cal-title" id="calTitle" aria-live="polite"></h2><div class="cal-nav">'+
   '<button class="icon-btn" id="calPrev" aria-label="'+esc(L(S.prev))+'">'+TCN.icon('chevron_l')+'</button>'+
   '<button class="icon-btn" id="calNext" aria-label="'+esc(L(S.next))+'">'+TCN.icon('chevron_r')+'</button>'+
   '<button class="cal-today" id="calToday">'+esc(L(S.today))+'</button></div></div>';
};
CAL.setTitle=function(txt,dir){
  var t=document.getElementById('calTitle');if(!t)return;
  t.innerHTML='<span class="'+(dir<0?'from-l':'')+'">'+esc(txt)+'</span>';
};
/* nền giả mờ phía sau sheet (màn hình dạng sheet) */
CAL.bgHTML=function(title){
  var d=CAL.sel(),ev=CAL.eventsOn(d).slice(0,5),h='<header class="appbar"><span class="title">'+esc(title)+'</span></header><div class="cal-head"><h2 class="cal-title"><span>'+esc(CAL.fmt(d,'mid'))+'</span></h2></div><div class="list flat">';
  ev.forEach(function(e){h+=CAL.rowHTML(e)});
  return h+'</div>';
};
CAL.sheetScreen=function(id,fb){
  document.addEventListener('DOMContentLoaded',function(){
    setTimeout(function(){
      TCN.open(id);var sh=document.getElementById(id),seen=false;
      new MutationObserver(function(){
        if(sh.classList.contains('show')){seen=true}
        else if(seen){seen=false;setTimeout(function(){TCN.back(fb)},40)}
      }).observe(sh,{attributes:true,attributeFilter:['class']});
    },140);
  });
};
CAL.canEdit=function(){return TCN.can('editor')};
CAL.viewOnlyToast=function(){TCN.toast(S.viewOnly)};

/* ---------- click toàn cục: ghi nhớ sự kiện được chạm; nhớ chỉ số tab; chặn click sau khi kéo ---------- */
CAL._sup=false;
window.addEventListener('click',function(e){
  if(CAL._sup){e.stopPropagation();e.preventDefault();return}
  var t=e.target;if(!t||!t.closest)return;
  var o=t.closest('[data-oid]');if(o)CAL.store('cur',o.getAttribute('data-oid'));
  var sg=t.closest('.cal-seg button');
  if(sg){try{var on=document.querySelector('.cal-seg button.on');sessionStorage.setItem('tcnp-cal-seg',on?on.getAttribute('data-i'):'0')}catch(_){}}
},true);

/* ---------- lưới giờ: dựng + kéo để tạo + kéo để dời (bước 15 phút) ---------- */
function lanes(list){
  var cl=[],cur=null,end=-1;
  list.forEach(function(e){if(!cur||e.s>=end){cur=[];cl.push(cur);end=-1}cur.push(e);end=Math.max(end,e.e)});
  cl.forEach(function(c){var cols=[];c.forEach(function(e){var i=0;while(cols[i]!==undefined&&cols[i]>e.s)i++;cols[i]=e.e;e._l=i});c.forEach(function(e){e._n=cols.length})});
}
CAL.tlHTML=function(days,o){
  o=o||{};var hh=o.hh||56,nc=days.length,evs=days.map(function(d){return CAL.eventsOn(d)}),h='',sel=CAL.key(CAL.sel()),fresh=CAL.store('fresh');
  var anyAd=evs.some(function(l){return l.some(function(e){return e.allDay})}),hasToday=days.some(CAL.isToday);
  h+='<div class="cal-tl" style="--hh:'+hh+'px;--nc:'+nc+';--gw:'+(o.gw||44)+'px">';
  h+='<div class="cal-sticky">';
  if(o.head!==false)h+='<div class="cal-tl-head"><span></span>'+days.map(function(d){var k=CAL.key(d);return '<button class="cal-dh'+(CAL.isToday(d)?' today':'')+(k===sel?' sel':'')+'" data-d="'+k+'" aria-label="'+esc(CAL.fmt(d,'full'))+'"><small>'+CAL.dowS(d.getDay())+'</small><b>'+d.getDate()+'</b></button>'}).join('')+'</div>';
  if(anyAd)h+='<div class="cal-ad-row"><span class="cal-gl">'+esc(L(S.allday))+'</span>'+evs.map(function(l){return '<div class="cal-adc">'+l.filter(function(e){return e.allDay}).map(function(e){return '<div class="cal-ad" role="button" tabindex="0" data-oid="'+e.oid+'" data-go="SCR-CAL-EVENT" style="--ec:var(--c'+e.color+')">'+esc(e.title)+'</div>'}).join('')+'</div>'}).join('')+'</div>';
  h+='</div><div class="cal-tl-body" style="height:calc(24*var(--hh))"><div class="cal-gut">';
  for(var i=1;i<24;i++)h+='<span style="top:calc(var(--hh)*'+i+')">'+CAL.hr(i)+'</span>';
  h+='</div>';
  days.forEach(function(d,ci){
    var list=evs[ci].filter(function(e){return !e.allDay});lanes(list);
    h+='<div class="cal-col'+(CAL.isToday(d)?' today':'')+'" data-d="'+CAL.key(d)+'">';
    list.forEach(function(e){
      var top=e.s*hh/60,ht=Math.max(20,(e.e-e.s)*hh/60),w=100/e._n,pend=P.offline==='1'&&e.off;
      h+='<div class="cal-ev'+(o.detail?(e.note&&ht>=56?' hasnote':''):' sm')+(pend?' pend':'')+(fresh===e.oid?' fresh':'')+'" role="button" tabindex="0" data-oid="'+e.oid+'" data-s="'+e.s+'" data-e="'+e.e+'" data-go="SCR-CAL-EVENT" aria-label="'+esc(e.title+', '+CAL.range(e.s,e.e))+'" style="--ec:var(--c'+e.color+');top:'+top+'px;height:'+(ht-1)+'px;left:calc('+(e._l*w)+'% + 1px);width:calc('+w+'% - 2px)">'+
       '<b>'+esc(e.title)+'</b>'+(o.detail?'<span class="m">'+CAL.range(e.s,e.e)+'</span>'+(e.loc&&ht>70?'<span class="lc">'+TCN.icon('map_pin','sm')+esc(e.loc)+'</span>':''):'')+
       (e.note&&o.detail?(ht>=56?'<button class="nt big" data-go="SCR-EVN-NOTE" aria-label="'+esc(L(S.noteOpen))+'">'+TCN.icon('note','sm')+'</button>':'<span class="nt">'+TCN.icon('note','sm')+'</span>'):'')+(pend?'<i class="cal-pdot"></i>':'')+'</div>';
    });
    h+='</div>';
  });
  if(hasToday)h+='<div class="cal-now" id="calNow" style="top:calc(var(--hh)*'+(CAL.now()/60)+')"></div>';
  return h+'</div></div>';
};
CAL.tickNow=function(){
  setInterval(function(){var n=document.getElementById('calNow');if(n)n.style.top='calc(var(--hh)*'+(CAL.now()/60)+')'},20000);
};
CAL.attach=function(root,o){
  var body=root.querySelector('.cal-tl-body'),hh=o.hh||56,st=null;
  if(!body)return;
  function cols(){return Array.prototype.slice.call(body.querySelectorAll('.cal-col'))}
  function rawMin(y){return (y-body.getBoundingClientRect().top)/hh*60}
  function colAt(x){var c=cols(),i,r;for(i=0;i<c.length;i++){r=c[i].getBoundingClientRect();if(x>=r.left&&x<r.right)return c[i]}return x<c[0].getBoundingClientRect().left?c[0]:c[c.length-1]}
  function place(col,s,e){
    var g=st.g,hp=s*hh/60;if(g.parentNode!==col)col.appendChild(g);
    g.style.top=hp+'px';g.style.height=Math.max(8,(e-s)*hh/60)+'px';g.classList.toggle('low',hp<34);
    g.classList.toggle('right',cols().indexOf(col)>cols().length/2);
    g.firstChild.textContent=CAL.range(s,e)+' · '+CAL.dur(e-s);
  }
  function activate(){
    if(!st||st.on||st.dead)return;
    if(!CAL.canEdit()){st.dead=true;CAL.viewOnlyToast();return}
    st.on=true;try{body.setPointerCapture(st.pid)}catch(_){}
    if(navigator.vibrate)try{navigator.vibrate(12)}catch(_){}
    var g=document.createElement('div');g.className='cal-ghost';g.innerHTML='<span></span>';st.g=g;
    if(st.ev){st.dur=+st.ev.getAttribute('data-e')-+st.ev.getAttribute('data-s');st.grab=st.y-st.ev.getBoundingClientRect().top;st.ev.classList.add('lift')}
    update(st.cx,st.cy);
  }
  function update(x,y){
    if(st.ev){var m=Math.round(rawMin(y-st.grab)/15)*15,s=Math.max(0,Math.min(1440-st.dur,m));st.ns=s;st.ne=s+st.dur;st.nc=colAt(x);place(st.nc,s,st.ne)}
    else{var c=Math.floor(rawMin(y)/15),a=st.c0,s2,e2;if(c>=a){s2=a*15;e2=(c+1)*15}else{s2=c*15;e2=(a+1)*15}
      s2=Math.max(0,s2);e2=Math.min(1440,e2);st.ns=s2;st.ne=e2;place(st.col,s2,e2)}
  }
  body.addEventListener('pointerdown',function(e){
    if(e.button>0)return;var col=e.target.closest('.cal-col');if(!col)return;
    st={x:e.clientX,y:e.clientY,cx:e.clientX,cy:e.clientY,col:col,ev:e.target.closest('.cal-ev'),touch:e.pointerType!=='mouse',pid:e.pointerId,on:false,c0:Math.floor(rawMin(e.clientY)/15)};
    if(st.touch)st.timer=setTimeout(function(){activate()},340);
  });
  body.addEventListener('pointermove',function(e){
    if(!st||e.pointerId!==st.pid)return;st.cx=e.clientX;st.cy=e.clientY;
    if(!st.on){
      if(st.dead)return;
      if(Math.abs(e.clientX-st.x)+Math.abs(e.clientY-st.y)>(st.touch?9:4)){if(st.touch){clearTimeout(st.timer);st=null;return}activate()}else return;
    }
    if(st&&st.on){e.preventDefault();update(e.clientX,e.clientY)}
  });
  function end(e,cancel){
    if(!st||e.pointerId!==st.pid)return;clearTimeout(st.timer);var s=st;st=null;
    if(s.g)s.g.remove();if(s.ev)s.ev.classList.remove('lift');
    if(s.on&&!cancel){
      CAL._sup=true;setTimeout(function(){CAL._sup=false},90);
      if(s.ev)o.onMove&&o.onMove(s.ev.getAttribute('data-oid'),s.nc.getAttribute('data-d'),s.ns,s.ne);
      else o.onCreate&&o.onCreate(s.col.getAttribute('data-d'),s.ns,s.ne);
      return;
    }
    if(s.dead||cancel||s.ev)return;
    if(!CAL.canEdit()){CAL.viewOnlyToast();return}
    var m=Math.max(0,Math.min(1380,Math.floor(rawMin(s.y)/15)*15));
    o.onCreate&&o.onCreate(s.col.getAttribute('data-d'),m,m+CAL.defDur());
  }
  body.addEventListener('pointerup',function(e){end(e,false)});
  body.addEventListener('pointercancel',function(e){end(e,true)});
  body.addEventListener('touchmove',function(e){if(st&&st.on)e.preventDefault()},{passive:false});
};
CAL.moveToast=function(oid,date,s,e,old,rerender){
  var ev=CAL.byOid(oid);
  TCN.toast({vi:'Đã dời “'+(ev?ev.title:'')+'” sang '+CAL.range(s,e),en:'Moved “'+(ev?ev.title:'')+'” to '+CAL.range(s,e),ja:'「'+(ev?ev.title:'')+'」を'+CAL.range(s,e)+'に移動しました'},{act:{vi:'Hoàn tác',en:'Undo',ja:'元に戻す'},fn:function(){CAL.undoMove(oid,old);rerender()},ms:4200});
};
CAL.scrollTo=function(content,hh,min){
  if(!content)return;content.style.scrollBehavior='auto';content.scrollTop=Math.max(0,min/60*hh-8);setTimeout(function(){content.style.scrollBehavior=''},50);
};
/* ---------- khối trạng thái chung: loading / error / noaccess ---------- */
CAL.stateHTML=function(){
  var st=P.state;
  if(st==='loading'){var h='<div class="list flat" style="padding-top:var(--s2)">';for(var i=0;i<5;i++)h+='<div class="cal-row"><span class="skel" style="width:48px;height:36px"></span><span class="cal-bar" style="--ec:var(--surface-3)"></span><span class="txt" style="gap:6px"><span class="skel" style="width:'+(55+i*8)+'%;height:16px"></span><span class="skel" style="width:35%"></span></span></div>';
    return h+'</div><p class="tc t-xs muted" style="padding:var(--s3)">'+esc(L({vi:'Đang hiện lịch đã lưu trên máy…',en:'Showing the calendar saved on this device…',ja:'端末に保存したカレンダーを表示中…'}))+'</p>'}
  if(st==='error')return '<div class="empty"><div class="art" style="background:var(--danger-soft);color:var(--danger)">'+TCN.icon('alert','lg')+'</div><h3>'+esc(L({vi:'Chưa tải được lịch',en:'Couldn’t load the calendar',ja:'カレンダーを読み込めません'}))+'</h3><p>'+esc(L({vi:'Sự kiện đã lưu trên máy vẫn xem được. Thử lại khi có mạng.',en:'Saved events are still available. Try again when online.',ja:'保存済みの予定は表示できます。接続後に再試行してください。'}))+'</p><button class="btn tonal" data-toast-vi="Đang thử lại…" data-toast-en="Retrying…" data-toast-ja="再試行中…">'+TCN.icon('refresh','sm')+'<span>'+esc(L({vi:'Thử lại',en:'Retry',ja:'再試行'}))+'</span></button></div>';
  if(st==='noaccess')return '<div class="empty"><div class="art" style="background:var(--surface-2);color:var(--ink-2)">'+TCN.icon('lock','lg')+'</div><h3>'+esc(L({vi:'Bạn chưa có quyền xem lịch này',en:'You don’t have access to this calendar',ja:'このカレンダーを表示する権限がありません'}))+'</h3><p>'+esc(L({vi:'Bạn không thuộc không gian làm việc này. Hãy nhờ Quản trị viên mời bạn tham gia.',en:'You’re not a member of this workspace. Ask an Admin to invite you.',ja:'このワークスペースのメンバーではありません。管理者に招待を依頼してください。'}))+'</p><button class="btn tonal" data-go="SCR-WS-SWITCHER" data-t="up">'+esc(L({vi:'Chuyển không gian làm việc',en:'Switch workspace',ja:'ワークスペースを切り替え'}))+'</button></div>';
  return '';
};
CAL.mountState=function(sel){TCN.render(sel,CAL.stateHTML())};
})();
