/* _ct.js — thư viện riêng của khu 11-live-meeting, phần VÒNG ĐỜI / ĐIỀU PHỐI / PHÂN LUỒNG.
   Nạp SAU core.js và live.js. Cung cấp window.CT: kết nối họp (có tự nối lại khi lab đổi vai trò), tên/biểu tượng vai trò–chế độ–làn–thiết bị,
   luật "chế độ nào dùng được và vì sao khóa", khung dây thiết bị, vẽ lại một khung bảng lên canvas, khay thử (đồng đội giả lập, nội dung mẫu). */
(function(){
'use strict';
function cv(n){return getComputedStyle(document.documentElement).getPropertyValue(n).trim()}

var P=TCN.params,D=TCN.data,$=TCN.$,$$=TCN.$$;
var CT=window.CT={};
function T(vi,en,ja){return TCN.t({vi:vi,en:en,ja:ja})}
function esc(s){return String(s==null?'':s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/"/g,'&quot;')}
function pad(n){return (n<10?'0':'')+n}
CT.T=T;CT.esc=esc;CT.pad=pad;
CT.ic=function(n,c){return TCN.icon(n,c||'sm')};
CT.al=function(vi,en,ja){return 'aria-label="'+esc(T(vi,en,ja))+'"'};

/* ---------- lưu trạng thái giao diện (localStorage, có try/catch) ---------- */
CT.store=function(k,v){try{if(v===undefined){var s=localStorage.getItem('tcnp-ct-'+k);return s?JSON.parse(s):null}localStorage.setItem('tcnp-ct-'+k,JSON.stringify(v))}catch(e){return null}};

/* ---------- tên người, thời gian ---------- */
CT.nm=function(id){var n=TCN.user(id).name.split(' ')[0];return P.lang==='ja'?n+'さん':n};
CT.hhmm=function(ts){var d=new Date(ts||Date.now());return pad(d.getHours())+':'+pad(d.getMinutes())};
CT.dur=function(ms){var m=Math.max(0,Math.round(ms/60000)),h=Math.floor(m/60),r=m%60;
  if(h>0)return P.lang==='ja'?h+'時間'+pad(r)+'分':P.lang==='en'?h+' h '+pad(r)+' min':h+' giờ '+pad(r)+' phút';
  return P.lang==='ja'?m+'分':P.lang==='en'?m+' min':m+' phút'};
CT.mmss=function(sec){sec=Math.max(0,Math.round(sec));return pad(Math.floor(sec/60))+':'+pad(sec%60)};
CT.hms=function(ms){var s=Math.max(0,Math.floor(ms/1000));return pad(Math.floor(s/3600))+':'+pad(Math.floor(s/60)%60)+':'+pad(s%60)};
CT.motion=function(){return P.motion!=='1'&&!(window.matchMedia&&matchMedia('(prefers-reduced-motion:reduce)').matches)};

/* ---------- vai trò ---------- */
CT.ROLES=['owner','admin','editor','commenter','viewer'];
CT.RN={owner:{vi:'Chủ sở hữu',en:'Owner',ja:'オーナー'},admin:{vi:'Quản trị viên',en:'Admin',ja:'管理者'},editor:{vi:'Người chỉnh sửa',en:'Editor',ja:'編集者'},commenter:{vi:'Người bình luận',en:'Commenter',ja:'コメント可'},viewer:{vi:'Người xem',en:'Viewer',ja:'閲覧者'}};
CT.RANK={viewer:0,commenter:1,editor:2,admin:3,owner:4};
CT.rname=function(r){return TCN.t(CT.RN[r]||CT.RN.viewer)};
CT.rbadge=function(r){return '<span class="role-badge '+r+'">'+CT.rname(r)+'</span>'};
CT.PERSONA={owner:'u1',admin:'u2',editor:'u6',commenter:'u4',viewer:'u5'};

/* ---------- chế độ tham gia, làn nội dung, thiết bị ---------- */
CT.MODES=['draw','type','watch'];
CT.MODE={
 draw:{icon:'edit',vi:'Vẽ & ghi',en:'Draw & note',ja:'描画とメモ',
  dev:{vi:'iPad + bút',en:'iPad + pen',ja:'iPad＋ペン'},
  desc:{vi:'Bảng lớn, bút, ghi chú dán; biên bản ở ngăn bên.',en:'Big board, pen and sticky notes; minutes in a side pane.',ja:'大きなボードにペンと付箋。議事録は横のパネルに。'}},
 type:{icon:'keyboard',vi:'Gõ nhanh',en:'Quick type',ja:'クイック入力',
  dev:{vi:'Điện thoại, một tay',en:'Phone, one hand',ja:'スマホ・片手'},
  desc:{vi:'Ô gõ lớn dưới cùng; bảng thu nhỏ để xem.',en:'Big input at the bottom; a small board to follow along.',ja:'下に大きな入力欄。ボードは縮小表示で確認。'}},
 watch:{icon:'eye',vi:'Chỉ xem',en:'View only',ja:'閲覧のみ',
  dev:{vi:'Theo dõi, mạng yếu',en:'Follow along, weak network',ja:'追いかけ・低速回線'},
  desc:{vi:'Xem bảng và biên bản, theo người trình bày, thả phản ứng.',en:'Follow the board and minutes and the presenter, react.',ja:'ボードと議事録を閲覧し、発表者を追いかけてリアクション。'}}
};
CT.mname=function(m){return TCN.t(CT.MODE[m])};
CT.mchip=function(m,cls){var o=CT.MODE[m];return '<span class="ct-mode '+m+(cls?' '+cls:'')+'">'+CT.ic(o.icon)+'<span>'+TCN.t(o)+'</span></span>'};
CT.mtile=function(m,lock){return '<span class="ct-mtile '+m+(lock?' lockd':'')+'">'+TCN.icon(lock?'lock':CT.MODE[m].icon)+'</span>'};
CT.LANES=[
 {id:'board',icon:'palette',vi:'Bảng',en:'Board',ja:'ボード'},
 {id:'minutes',icon:'file',vi:'Biên bản',en:'Minutes',ja:'議事録'},
 {id:'talk',icon:'comment',vi:'Trao đổi',en:'Discuss',ja:'やり取り'}];
CT.DEV={ipad:{icon:'tablet',vi:'iPad',en:'iPad',ja:'iPad'},phone:{icon:'phone',vi:'Điện thoại',en:'Phone',ja:'スマホ'},web:{icon:'globe',vi:'Web',en:'Web',ja:'Web'}};
CT.LV={edit:{icon:'edit',vi:'Sửa được',en:'Can edit',ja:'編集可'},view:{icon:'eye',vi:'Chỉ xem',en:'View only',ja:'閲覧のみ'},part:{icon:'check',vi:'Một phần',en:'Partly',ja:'一部のみ'},none:{icon:'lock',vi:'Không',en:'None',ja:'不可'}};
CT.lv=function(l){var o=CT.LV[l];return '<span class="ct-lv '+l+'">'+CT.ic(o.icon)+'<span>'+TCN.t(o)+'</span></span>'};
/* mức quyền của một làn theo (vai trò, chế độ) — chế độ chỉ giới hạn thêm */
CT.level=function(role,mode,lane){
  var r=CT.RANK[role];if(r<2&&mode!=='watch')mode='watch';
  if(lane==='board')return mode==='draw'?'edit':'view';
  if(lane==='minutes')return mode==='watch'?'view':'edit';
  return r>=1?'edit':'part';
};
CT.pips=function(role,mode){return '<div class="ct-pips">'+CT.LANES.map(function(l){var lv=CT.level(role,mode,l.id);return '<span class="ct-pip '+lv+'">'+CT.ic(CT.LV[lv].icon)+'<span>'+TCN.t(l)+'</span></span>'}).join('')+'</div>'};

/* ---------- kết nối họp: proxy tự nối lại khi lab đổi vai trò ---------- */
var cur=null,hs=[],L={},lastRole=null;
function build(){cur=TCNLive.fromParams(P);lastRole=P.role;hs.forEach(function(h){cur.on(h[0],h[1])})}
build();
Object.keys(cur).forEach(function(k){if(typeof cur[k]==='function'&&k!=='on')L[k]=function(){return cur[k].apply(cur,arguments)}});
L.on=function(t,fn){hs.push([t,fn]);cur.on(t,fn);return L};
['me','role','device','cursors','laser'].forEach(function(k){Object.defineProperty(L,k,{get:function(){return cur[k]}})});
CT.L=L;
window.addEventListener('tcn:params',function(){
  if(P.role===lastRole)return;
  var old=cur,p=old.part(),was=p&&p.online?old.mode():null;
  old._h={};try{old.close()}catch(e){}
  build();
  if(was){var al=cur.allowedModes();cur.join(al.indexOf(was)>=0?was:'watch')}
  window.dispatchEvent(new Event('ct:rebind'));
});
/* điều phối / đồng điều phối thật sự: cần ít nhất quyền Người chỉnh sửa (lab đổi vai trò mà vẫn là u1) */
CT.isHost=function(){return TCN.can('editor')&&L.isHost()};
CT.isCo=function(){return TCN.can('editor')&&L.isCoHost()};
CT.sess=function(){return L.state().session};
CT.net=function(){return P.offline==='1'};
CT.watch=function(fn,evs){var t=null;function go(){clearTimeout(t);t=setTimeout(fn,60)}(evs||['join','leave','mode','busy','hand','session','minute','stroke','sticky','react','change','frame']).forEach(function(e){L.on(e,go)})};
CT.onParams=function(fn){window.addEventListener('tcn:params',fn);window.addEventListener('ct:rebind',fn)};
/* thao tác thay một người khác (chỉ để mô phỏng việc điều phối làm hộ: hạ tay, chuyển chế độ) */
var AS={};
CT.asUser=function(uid){if(!AS[uid]){var u=TCN.user(uid);AS[uid]=TCNLive.connect(uid,{role:u.role,device:'phone'})}return AS[uid]};

/* ---------- luật: chế độ nào dùng được và VÌ SAO bị khóa ---------- */
CT.lockReason=function(role,mode){
  var rn=CT.rname(role);
  if(role==='viewer')return T('Vai trò '+rn+' chỉ xem được.','The '+rn+' role can only view.','ロール「'+rn+'」は閲覧のみです。');
  if(role==='commenter')return T('Vai trò '+rn+' xem và bình luận, không vẽ hay gõ vào biên bản.','The '+rn+' role can view and comment, not draw or type into the minutes.','ロール「'+rn+'」は閲覧とコメントのみで、描画や議事録への入力はできません。');
  return '';
};
CT.drawers=function(){var s=L.state().participants;return Object.keys(s).filter(function(k){return s[k].online&&s[k].mode==='draw'}).length};
CT.MAXDRAW=8;
CT.status=function(mode,o){
  o=o||{};var se=CT.sess();
  if(L.allowedModes().indexOf(mode)<0)return {ok:false,kind:'role',reason:CT.lockReason(L.role,mode)};
  if(mode==='draw'){
    var h=CT.nm(se.host);
    if(se.boardEnabled===false)return {ok:false,kind:'board',reason:T('Cuộc họp này đã tắt bảng — chỉ dùng biên bản.','This meeting has the board turned off — minutes only.','この会議ではボードがオフです。議事録のみ使えます。')};
    if(se.drawPolicy==='cohost'&&!CT.isCo())return {ok:false,kind:'policy',reason:T(h+' chọn: chỉ điều phối và đồng điều phối được vẽ.',h+' chose: only the host and co-hosts can draw.',h+'の設定：描画できるのはホストと共同ホストだけです。')};
    var mine=L.mode()==='draw';
    if((o.full||CT.drawers()>=CT.MAXDRAW)&&!mine)return {ok:false,kind:'full',reason:T('Đã đủ '+CT.MAXDRAW+' người đang vẽ. Hãy vào Gõ nhanh hoặc Chỉ xem.','Already '+CT.MAXDRAW+' people are drawing. Join with Quick type or View only.','描画中の人数が上限の'+CT.MAXDRAW+'人に達しました。クイック入力か閲覧のみで参加してください。')};
  }
  return {ok:true};
};
/* chế độ nên chọn sẵn: gợi ý theo thiết bị/vai trò, nếu bị khóa thì lùi về chế độ gần nhất dùng được */
CT.pick=function(o){
  var m=L.suggestMode(),order=m==='draw'?['draw','type','watch']:m==='type'?['type','watch']:['watch'];
  for(var i=0;i<order.length;i++)if(CT.status(order[i],o).ok)return order[i];
  return 'watch';
};
/* dự đoán chế độ của một vai trò trên một loại thiết bị (dùng khi chưa ai vào) */
CT.predict=function(role,dev,o){
  o=o||{};var r=CT.RANK[role];if(r<2||dev==='web')return 'watch';
  if(dev==='ipad'){if(o.boardOff)return 'type';if(o.policy==='cohost'&&r<3)return 'type';return 'draw'}
  return 'type';
};
CT.target=function(mode){return mode==='draw'?'SCR-LIVE-BOARD':mode==='type'?'SCR-LIVE-TYPE':'SCR-LIVE-WATCH'};

/* ---------- khối giao diện nhỏ ---------- */
CT.av=function(id,sz,o){o=o||{};var u=TCN.user(id);
  return '<span class="ct-av'+(o.cls?' '+o.cls:'')+'">'+TCN.avatar(u,sz||'')+(o.dev&&CT.DEV[o.dev]?'<i class="ct-dv">'+TCN.icon(CT.DEV[o.dev].icon)+'</i>':'')+(o.pen?'<i class="pen">'+TCN.icon('edit')+'</i>':'')+'</span>'};
CT.act=function(p){
  if(!p)return '';
  if(p.drawing)return '<span class="ct-act"><svg class="sq" viewBox="0 0 26 12" aria-hidden="true"><path d="M1 8 C5 0 8 0 11 6 S18 12 25 3"/></svg>'+T('đang vẽ','drawing','描画中')+'</span>';
  if(p.typing)return '<span class="ct-act"><span class="dt"><i></i><i></i><i></i></span>'+T('đang gõ','typing','入力中')+'</span>';
  var m=p.mode;return '<span class="ct-act">'+(m==='draw'?T('ở bảng','on the board','ボードにいます'):m==='type'?T('ở biên bản','in the minutes','議事録にいます'):T('đang xem','viewing','閲覧中'))+'</span>';
};
CT.why=function(icon,text,tone,extra){return '<div class="ct-why '+(tone||'')+'">'+CT.ic(icon)+'<div class="grow">'+text+(extra||'')+'</div></div>'};
CT.item=function(vi,en,ja){return '<span data-vi="'+esc(vi)+'" data-en="'+esc(en)+'" data-ja="'+esc(ja)+'">'+esc(vi)+'</span>'};
CT.toast=function(vi,en,ja,act,fn){TCN.toast({vi:vi,en:en,ja:ja},act?{act:act,fn:fn}:undefined)};
CT.UNDO={vi:'Hoàn tác',en:'Undo',ja:'元に戻す'};

/* ---------- khung dây thiết bị ---------- */
function R(c,x,y,w,h,r){return ['r',c,x,y,w,h,r==null?2:r]}
function Pa(c,d){return ['p',c,d]}
function C(c,x,y,r){return ['c',c,x,y,r]}
function lines(x,y,w,n,gap){var o=[];for(var i=0;i<n;i++)o.push(R('ln',x,y+i*(gap||7),w*(i%3===2?.6:i%2?.85:1),3,1.5));return o}
function dots(x,y,n,gap){var o=[];for(var i=0;i<n;i++)o.push(C('dot',x+i*gap,y,2.2));return o}
function lock(x,y){return [R('lk',x,y+3.5,7,5,1.2),Pa('lkp','M'+(x+1.6)+' '+(y+3.5)+'v-1.6a1.9 1.9 0 0 1 3.8 0v1.6')]}
function sq(x,y,c){return Pa(c||'pen','M'+x+' '+y+' q8 -14 16 0 t16 0 t16 0')}
var WIRE={
 ipadL:{W:160,H:112,rx:8,base:[R('hd',5,5,150,9,3)],
  draw:function(){return [R('tb',7,17,9,66,3)].concat(dots(11.5,25,5,10),[R('act bd',19,17,88,88,4),sq(32,62,'actpen'),sq(40,84,'actpen'),R('pn',110,17,43,88,3)],lines(114,22,35,5))},
  type:function(){return [R('bd',8,17,62,88,4),sq(16,62),R('pn',73,17,80,56,3)].concat(lines(77,22,72,5),[R('ch',73,76,80,8,4)],dots(80,80,3,8),[R('act in',73,87,80,18,4),R('act fl',77,93,2,7,1)],lock(60,21))},
  watch:function(){return [R('bd',8,17,94,76,4),sq(24,58),R('act fl',12,21,30,9,4.5),R('pn',105,17,48,76,3)].concat(lines(109,22,40,5),[R('act rx',8,96,145,9,4.5)],dots(14,100.5,4,12),lock(92,21))}},
 ipadP:{W:112,H:152,rx:8,base:[R('hd',5,5,102,9,3)],
  draw:function(){return [R('act bd',8,17,96,98,4),sq(24,64,'actpen'),sq(34,88,'actpen'),R('hdl',38,118,36,4,2),R('tb',8,126,96,18,4)].concat(dots(20,135,5,18))},
  type:function(){return [R('bd',8,17,96,40,4),sq(18,40),R('pn',8,60,96,40,3)].concat(lines(13,65,86,4),[R('ch',8,103,96,8,4)],dots(16,107,3,8),[R('act in',8,114,96,30,4),R('act fl',13,121,2,8,1)],lock(94,20))},
  watch:function(){return [R('bd',8,17,96,60,4),sq(22,50),R('act fl',11,20,30,9,4.5),R('pn',8,80,96,44,3)].concat(lines(13,86,86,4),[R('act rx',8,127,96,16,6)],dots(24,135,4,20),lock(94,20))}},
 phone:{W:68,H:140,rx:10,base:[R('hd',4,4,60,8,3)],
  draw:function(){return [R('act bd',6,15,56,86,4),sq(14,58,'actpen'),R('hdl',22,104,24,3,1.5),R('tb',6,110,56,22,4)].concat(dots(14,121,5,10))},
  type:function(){return [R('bd',6,15,56,28,4),sq(12,31),R('pn',6,46,56,34,3)].concat(lines(10,51,48,4,7),[R('ch',6,83,56,8,4)],dots(12,87,3,7),[R('act in',6,94,56,38,4),R('act fl',10,100,2,8,1)],lock(52,18))},
  watch:function(){return [R('tab on',6,15,17,8,4),R('tab',25,15,17,8,4),R('tab',44,15,18,8,4),R('bd',6,26,56,50,4),sq(12,56),R('act fl',9,29,24,8,4),R('pn',6,79,56,28,3)].concat(lines(10,84,48,3,7),[R('act rx',6,110,56,22,6)],dots(14,121,4,13),lock(52,29))}},
 fold:{W:46,H:140,rx:8,base:[R('hd',3,3,40,7,3)],
  draw:function(){return [R('tab on',5,13,12,6,3),R('tab',19,13,12,6,3),R('tab',33,13,8,6,3),R('act bd',5,22,36,76,4),sq(9,60,'actpen'),R('tb',5,102,36,30,4)].concat(dots(11,117,4,8))},
  type:function(){return [R('tab',5,13,12,6,3),R('tab on',19,13,12,6,3),R('tab',33,13,8,6,3),R('pn',5,22,36,50,3)].concat(lines(8,27,30,5,8),[R('ch',5,75,36,8,4)],dots(10,79,3,6),[R('act in',5,86,36,46,4),R('act fl',9,92,2,8,1)])},
  watch:function(){return [R('tab',5,13,12,6,3),R('tab',19,13,12,6,3),R('tab on',33,13,8,6,3),R('bd',5,22,36,52,4),sq(9,50),R('act fl',7,25,22,7,3.5),R('pn',5,77,36,26,3)].concat(lines(8,82,30,3,7),[R('act rx',5,106,36,26,6)],dots(11,119,3,10),lock(31,25))}}
};
CT.WIREDEV=['ipadL','ipadP','phone','fold'];
CT.WIRENAME={ipadL:{vi:'iPad ngang',en:'iPad landscape',ja:'iPad 横向き',dp:'≥ 840dp'},ipadP:{vi:'iPad dọc',en:'iPad portrait',ja:'iPad 縦向き',dp:'600–839dp'},phone:{vi:'Điện thoại',en:'Phone',ja:'スマートフォン',dp:'< 600dp'},fold:{vi:'Fold gập',en:'Folded foldable',ja:'折りたたみ（閉じた状態）',dp:'280dp'}};
CT.devForWidth=function(w){w=w||window.innerWidth;return w>=840?'ipadL':w>=600?'ipadP':w<=320?'fold':'phone'};
CT.wire=function(dev,mode,label){
  var G=WIRE[dev];if(!G)return '';
  var list=[['r','dv',.75,.75,G.W-1.5,G.H-1.5,G.rx]].concat(G.base,G[mode]());
  var h='<svg class="ct-wire" viewBox="0 0 '+G.W+' '+G.H+'" role="img" aria-label="'+esc(label||'')+'" style="--m:var(--ct-'+mode+')">';
  list.forEach(function(s,i){
    var st='style="--i:'+i+'"',k=s[0];
    if(k==='r')h+='<rect class="w '+s[1]+'" '+st+' x="'+s[2]+'" y="'+s[3]+'" width="'+s[4]+'" height="'+s[5]+'" rx="'+s[6]+'"/>';
    else if(k==='p')h+='<path class="w '+s[1]+'" '+st+' d="'+s[2]+'"/>';
    else h+='<circle class="w '+s[1]+'" '+st+' cx="'+s[2]+'" cy="'+s[3]+'" r="'+s[4]+'"/>';
  });
  return h+'</svg>';
};

/* ---------- vẽ lại một khung bảng (toạ độ logic 1600×1000) lên canvas ---------- */
function cssVar(n,fb){var v=getComputedStyle(document.documentElement).getPropertyValue(n).trim();return v||fb}
CT.frameStats=function(st,fid){var n=st.strokes.filter(function(s){return s.f===fid}).length,k=st.stickies.filter(function(s){return s.f===fid}).length;return {strokes:n,notes:k,empty:!n&&!k}};
CT.drawFrame=function(cv,st,fid,o){
  o=o||{};var w=cv.clientWidth;if(!w)return 0;
  var dpr=Math.min(window.devicePixelRatio||1,2),h=Math.round(w*10/16);
  cv.width=Math.round(w*dpr);cv.height=Math.round(h*dpr);
  var x=cv.getContext('2d'),k=cv.width/1600;x.setTransform(k,0,0,k,0,0);
  var paper=cssVar('--surface','#fff'),line=cssVar('--line','#ddd'),ink=cssVar('--ink','#111');
  x.fillStyle=paper;x.fillRect(0,0,1600,1000);
  x.fillStyle=line;for(var gx=80;gx<1600;gx+=80)for(var gy=80;gy<1000;gy+=80){x.beginPath();x.arc(gx,gy,2.2,0,6.3);x.fill()}
  var strokes=st.strokes.filter(function(s){return s.f===fid}).sort(function(a,b){return (a.t||0)-(b.t||0)});
  var notes=st.stickies.filter(function(s){return s.f===fid});
  var total=0;strokes.forEach(function(s){total+=s.pts.length});
  var pr=o.progress==null?1:o.progress,budget=total*Math.min(1,pr/.85),drawn=0;
  strokes.forEach(function(s){
    if(drawn>=budget&&pr<1)return;
    var pts=s.pts;if(!pts.length)return;
    var take=pr<1?Math.min(pts.length,Math.max(0,Math.ceil(budget-drawn))):pts.length;drawn+=take;
    if(take<1)return;
    var hl=s.tool==='hl'||s.tool==='highlight',er=s.tool==='eraser';
    x.save();x.lineCap='round';x.lineJoin='round';x.lineWidth=(s.w||4)*(hl?4:er?5:1)*1.4;
    x.strokeStyle=er?paper:(s.color||ink);x.globalAlpha=hl?.32:1;
    x.beginPath();x.moveTo(pts[0][0],pts[0][1]);
    for(var i=1;i<take;i++){var a=pts[i-1],b=pts[i];x.quadraticCurveTo(a[0],a[1],(a[0]+b[0])/2,(a[1]+b[1])/2)}
    if(take===1)x.lineTo(pts[0][0]+.1,pts[0][1]);
    x.stroke();x.restore();
  });
  if(pr>.85||pr>=1){
    var al=pr>=1?1:(pr-.85)/.15;
    notes.forEach(function(n){
      x.save();x.globalAlpha=al;var w2=300,pad2=18,fs=27,words=String(n.text||'').split(/\s+/),ln=[],cur2='';
      x.font='600 '+fs+'px system-ui,sans-serif';
      words.forEach(function(wd){var t=cur2?cur2+' '+wd:wd;if(x.measureText(t).width>w2-pad2*2&&cur2){ln.push(cur2);cur2=wd}else cur2=t});if(cur2)ln.push(cur2);
      var hh=pad2*2+ln.length*(fs+8);
      x.shadowColor='var(--shadow)';x.shadowBlur=14;x.shadowOffsetY=5;
      x.fillStyle=n.color||cv('--note-1');x.beginPath();x.roundRect?x.roundRect(n.x,n.y,w2,hh,12):x.rect(n.x,n.y,w2,hh);x.fill();
      x.shadowColor='transparent';x.fillStyle=cv('--pen-1');x.textBaseline='top';
      ln.forEach(function(t,i){x.fillText(t,n.x+pad2,n.y+pad2+i*(fs+8))});
      x.restore();
    });
  }
  return strokes.length+notes.length;
};

/* ---------- khay thử + nội dung mẫu ---------- */
var simOn=false;
CT.simStart=function(){var bots=['u2','u6','u3','u5'].filter(function(u){return u!==L.me});TCNLive.sim.start({users:bots});simOn=true};
CT.simStop=function(){TCNLive.sim.stop();simOn=false};
CT.seed=function(){
  var s=L.state();
  if(s.strokes.length||s.minutes.length){CT.toast('Cuộc họp đã có nội dung — hãy đặt lại trước khi nạp mẫu.','The meeting already has content — reset it before loading samples.','すでに内容があります。サンプルを読み込む前にリセットしてください。');return false}
  var sh=TCNLive.shapes,c=function(id){return TCN.user(id).color},t0=Date.now()-58*60000;
  L.patchSession({started:Date.now()-63*60000});
  function st(u,f,pts,col,tool,dt,w){L.addStroke({u:u,f:f,tool:tool||'pen',color:col||c(u),w:w||5,pts:pts,t:t0+dt})}
  var a=sh.arrow(480,215,700,215);
  st('u2','f1',sh.rect(180,150,300,130),0,0,1000);st('u2','f1',sh.squiggle(210,215,230),0,0,2000);
  st('u2','f1',a.body,0,0,3000);st('u2','f1',a.head,0,0,3200);
  st('u2','f1',sh.rect(700,150,300,130),0,0,4000);st('u2','f1',sh.squiggle(730,215,220),0,0,5000);
  st('u1','f1',sh.line(190,305,470,305,16),0,'hl',6000,5);
  st('u2','f1',sh.rect(1100,150,280,130),0,0,7000);st('u2','f1',sh.squiggle(1125,215,200),0,0,8000);
  var b=sh.arrow(1000,215,1100,215);st('u2','f1',b.body,0,0,7500);st('u2','f1',b.head,0,0,7600);
  st('u2','f2',sh.line(160,500,1440,500,40),0,0,9000);
  [260,560,860,1160].forEach(function(xx,i){st('u2','f2',sh.line(xx,470,xx,530,6),0,0,9100+i*100)});
  st('u1','f2',sh.rect(520,330,320,110),0,0,9600);
  L.sticky({u:'u2',f:'f1',x:220,y:400,text:'Rủi ro: lệch giờ Hà Nội–Tokyo',color:cv('--note-1')});
  L.sticky({u:'u6',f:'f1',x:600,y:420,text:'Cần UX xem lại tuần dọc',color:cv('--note-2')});
  L.sticky({u:'u1',f:'f2',x:980,y:380,text:'Beta 15/12',color:cv('--note-3')});
  var m=function(u,lane,text,mi,extra){L.minute(Object.assign({u:u,lane:lane,text:text,t:t0+mi*60000},extra||{}))};
  m('u3','decision','Beta trước 15/12; các mục Should để sau beta',8);
  m('u1','decision','Giao diện tiếng Nhật do 田中 duyệt trước 6/11',19);
  m('u6','action','Gửi báo giá cho Kuma',14,{assignee:'u6',due:'Ngày mai'});
  m('u3','action','議事録を共有する',22,{assignee:'u3',due:'Tuần này'});
  m('u2','action','Đặt lịch họp với Kuma',27);
  m('u6','question','Beta có cần bản iPad ngay từ đầu không?',16);
  m('u3','question','Ai kiểm tra lệch giờ Hà Nội–Tokyo?',24);
  m('u6','note','Phạm vi 1.0: đăng nhập, ghi chú, lịch, ghi chú gắn sự kiện',6);
  m('u1','note','Linh phác sơ đồ phạm vi trên bảng',11);
  return true;
};
CT.tray=function(sel,o){
  o=o||{};var el=$(sel);if(!el)return;var d=el.querySelector('details'),open=d&&d.open;
  var h='<details class="ct-demo"'+(open?' open':'')+'><summary>'+CT.ic('sparkle')+'<span>'+T('Công cụ thử (chỉ có trong prototype)','Test tools (prototype only)','テスト用ツール（プロトタイプのみ）')+'</span></summary><div class="b">';
  h+='<button class="btn outline sm" data-ct-act="sim">'+CT.ic(simOn?'pause':'play')+'<span>'+(simOn?T('Dừng đồng đội giả lập','Stop simulated teammates','シミュレーションを停止'):T('Mô phỏng đồng đội','Simulate teammates','メンバーをシミュレート'))+'</span></button>';
  if(o.seed!==false)h+='<button class="btn outline sm" data-ct-act="seed">'+CT.ic('download')+'<span>'+T('Nạp nội dung mẫu','Load sample content','サンプル内容を読み込む')+'</span></button>';
  (o.extra||[]).forEach(function(x){h+='<button class="btn outline sm" data-ct-act="'+x.id+'">'+CT.ic(x.icon||'sparkle')+'<span>'+T(x.vi,x.en,x.ja)+'</span></button>'});
  h+='<button class="btn outline sm" data-ct-act="reset">'+CT.ic('refresh')+'<span>'+T('Đặt lại cuộc họp mẫu','Reset the sample meeting','サンプル会議をリセット')+'</span></button>';
  h+='<p class="t">'+T('Mở cùng cuộc họp ở nhiều khung hoặc tab để thấy đồng bộ thật. Đồng đội giả lập vẽ, gõ và phản ứng theo kịch bản 25 giây.','Open the same meeting in several frames or tabs to see real syncing. Simulated teammates draw, type and react on a 25-second script.','複数のフレームやタブで同じ会議を開くと、実際の同期を確認できます。シミュレーションは25秒のシナリオで描画・入力・リアクションします。')+'</p>';
  h+='</div></details>';
  TCN.render(sel,h);el._tray=o;el.setAttribute('data-tray','1');
};
document.addEventListener('click',function(e){
  var b=e.target.closest('[data-ct-act]');if(!b)return;
  var a=b.getAttribute('data-ct-act'),host=b.closest('[data-tray]');
  if(a==='sim'){simOn?CT.simStop():CT.simStart()}
  else if(a==='seed'){CT.seed()}
  else if(a==='reset'){CT.simStop();L.reset();CT.toast('Đã đặt lại cuộc họp mẫu.','Sample meeting reset.','サンプル会議をリセットしました。')}
  else return;
  if(host){var s='#'+host.id;setTimeout(function(){CT.tray(s,host._tray)},30)}
  window.dispatchEvent(new Event('ct:demo'));
},false);

/* ---------- mời thêm người (dùng ở START, PEOPLE, HOST) ---------- */
CT.invited=function(){return CT.store('invited')||['u2','u3']};
CT.setInvited=function(a){CT.store('invited',a)};
CT.fillInvite=function(sel,o){
  o=o||{};var live=o.mode==='live',onl=L.online(),inv=CT.invited(),se=CT.sess(),pol=se.drawPolicy,boardOff=se.boardEnabled===false;
  var h='<button class="btn tonal block" data-ct-copy="1">'+CT.ic('link')+'<span>'+T('Sao chép liên kết phòng','Copy room link','ルームのリンクをコピー')+'</span></button><div class="ct-invlist mt4">';
  D.users.forEach(function(u){
    if(u.id===L.me)return;
    var isIn=onl.indexOf(u.id)>=0,was=live?!!(CT.store('nudged')||{})[u.id]:inv.indexOf(u.id)>=0;
    var tail;
    if(live&&isIn)tail='<span class="badge success">'+CT.ic('check')+T('Trong phòng','In the room','参加中')+'</span>';
    else if(live)tail='<button class="btn sm '+(was?'tonal':'outline')+'" data-ct-nudge="'+u.id+'" aria-pressed="'+was+'">'+CT.ic(was?'check':'bell')+'<span>'+(was?T('Đã nhắc','Reminded','通知済み'):T('Nhắc vào họp','Remind','参加を促す'))+'</span></button>';
    else tail='<button class="btn sm '+(was?'tonal':'outline')+'" data-ct-inv="'+u.id+'" aria-pressed="'+was+'">'+CT.ic(was?'check':'user_plus')+'<span>'+(was?T('Đã mời','Invited','招待済み'):T('Mời','Invite','招待'))+'</span></button>';
    var pm=CT.predict(u.role,'phone',{boardOff:boardOff,policy:pol}),pi=CT.predict(u.role,'ipad',{boardOff:boardOff,policy:pol});
    var sub=pm===pi?T('Vào: ','Joins as: ','参加：')+CT.mname(pm):T('Vào: ','Joins as: ','参加：')+CT.mname(pi)+' / '+CT.mname(pm);
    h+='<div class="ct-inv">'+CT.av(u.id,'')+'<div class="grow"><div class="bold ellipsis">'+esc(u.name)+'</div><div class="t-xs muted">'+CT.rname(u.role)+' · '+sub+'</div></div>'+tail+'</div>';
  });
  h+='</div>';
  TCN.render(sel,h);
};
document.addEventListener('click',function(e){
  var c=e.target.closest('[data-ct-copy]');
  if(c){CT.toast('Đã sao chép liên kết phòng. Người nhận vào đúng bước chọn chế độ.','Room link copied. Whoever opens it lands on the mode picker.','ルームのリンクをコピーしました。開いた人はモード選択画面に進みます。');return}
  var i=e.target.closest('[data-ct-inv]');
  if(i){var id=i.getAttribute('data-ct-inv'),a=CT.invited(),k=a.indexOf(id);if(k>=0)a.splice(k,1);else a.push(id);CT.setInvited(a);
    var box=i.closest('[data-invbox]');if(box)CT.fillInvite('#'+box.id,{mode:'prep'});
    window.dispatchEvent(new Event('ct:invite'));
    if(k<0)CT.toast(CT.nm(id)+' sẽ nhận thông báo “Cuộc họp đang diễn ra”.',CT.nm(id)+' will get a “Meeting in progress” notification.',CT.nm(id)+'に「会議が進行中」の通知が届きます。');return}
  var n=e.target.closest('[data-ct-nudge]');
  if(n){var id2=n.getAttribute('data-ct-nudge'),m=CT.store('nudged')||{};m[id2]=!m[id2];CT.store('nudged',m);
    var box2=n.closest('[data-invbox]');if(box2)CT.fillInvite('#'+box2.id,{mode:'live'});
    if(m[id2])CT.toast('Đã nhắc '+CT.nm(id2)+' vào họp.','Reminded '+CT.nm(id2)+' to join.',CT.nm(id2)+'に参加を促しました。');}
},false);
})();
