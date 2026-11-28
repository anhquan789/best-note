/* TCNPrefs — kho "cài đặt" dùng chung (prototype). Mỗi cài đặt có PHẠM VI: account (đồng bộ mọi máy), device (chỉ máy này),
   workspace (cả không gian, cần quyền quản trị). Lưu localStorage 'tcnp-prefs-v1', đồng bộ giữa các khung bằng BroadcastChannel,
   có nhật ký thay đổi + hoàn tác + đặt lại. Các khóa "nhìn thấy" (look.*, lang) còn gọi TCN.request để đổi cả prototype ngay.
   Hợp đồng: GUIDE.md mục 9. Không phụ thuộc core.js (dùng TCN nếu có). */
(function(){
'use strict';
var KEY='tcnp-prefs-v1',CH='tcn-prefs-v1';
function T(vi,en,ja){return {vi:vi,en:en,ja:ja}}
/* key, scope, mặc định, nhóm, nhãn, kiểu, (lựa chọn) */
var D=[
 ['lang','account','vi','region',T('Ngôn ngữ giao diện','Interface language','表示言語'),'enum',['vi','en','ja']],
 ['region.dateFmt','account','auto','region',T('Định dạng ngày','Date format','日付の形式'),'enum',['auto','dmy','mdy','ymd']],
 ['region.time24','account','auto','region',T('Đồng hồ 24 giờ','24-hour clock','24時間表示'),'enum',['auto','24','12']],
 ['region.firstDay','account','auto','region',T('Ngày đầu tuần','First day of the week','週の始まり'),'enum',['auto','mon','sun','sat']],
 ['region.tz2','account','','region',T('Múi giờ thứ hai','Second time zone','2つ目のタイムゾーン'),'enum',['','Asia/Tokyo','Asia/Ho_Chi_Minh','Europe/London','America/New_York']],
 ['cal.view','account','month','calendar',T('Kiểu xem mặc định','Default view','既定のビュー'),'enum',['month','week','day','agenda']],
 ['cal.duration','account',60,'calendar',T('Thời lượng sự kiện mặc định (phút)','Default event length (min)','予定の既定の長さ（分）'),'enum',[15,30,45,60,90,120]],
 ['cal.reminder','account',15,'calendar',T('Lời nhắc mặc định (phút trước)','Default reminder (min before)','既定のリマインダー（分前）'),'enum',[0,5,10,15,30,60,1440]],
 ['cal.workStart','account',9,'calendar',T('Giờ làm việc: bắt đầu','Working hours: start','勤務時間：開始'),'number'],
 ['cal.workEnd','account',18,'calendar',T('Giờ làm việc: kết thúc','Working hours: end','勤務時間：終了'),'number'],
 ['cal.weekNum','account',false,'calendar',T('Hiện số tuần','Show week numbers','週番号を表示'),'bool'],
 ['notes.folder','account','','notes',T('Thư mục mặc định cho ghi chú mới','Default folder for new notes','新規ノートの既定フォルダー'),'enum',['','f1','f2','f3']],
 ['notes.fontScale','account',100,'notes',T('Cỡ chữ trong trình soạn thảo (%)','Editor text size (%)','エディターの文字サイズ（％）'),'number'],
 ['notes.lineHeight','account',1.65,'notes',T('Giãn dòng','Line spacing','行間'),'number'],
 ['notes.autoChecklist','account',true,'notes',T('Gõ “[]” tự thành checklist','Type “[]” to start a checklist','「[]」でチェックリスト'),'bool'],
 ['notes.spell','account',true,'notes',T('Kiểm tra chính tả','Spell check','スペルチェック'),'bool'],
 ['notes.openLast','account',false,'notes',T('Mở lại ghi chú đang sửa dở khi vào app','Reopen the last note on launch','起動時に最後のノートを開く'),'bool'],
 ['look.theme','device','light','look',T('Giao diện','Appearance','外観'),'enum',['light','dark','auto']],
 ['look.accent','account','','look',T('Màu nhấn','Accent color','アクセントカラー'),'string'],
 ['look.density','device','comfortable','look',T('Mật độ','Density','密度'),'enum',['compact','comfortable','spacious']],
 ['look.radius','device','soft','look',T('Độ bo góc','Corner radius','角の丸み'),'enum',['sharp','soft','round']],
 ['look.touch','device','48','look',T('Vùng chạm tối thiểu','Minimum touch target','最小タップ領域'),'enum',['48','56','64']],
 ['look.onehand','device',false,'look',T('Chế độ một tay','One-handed mode','片手モード'),'bool'],
 ['look.hand','device','R','look',T('Tay thuận','Dominant hand','利き手'),'enum',['R','L']],
 ['look.motion','device',false,'look',T('Giảm chuyển động','Reduce motion','視覚効果を減らす'),'bool'],
 ['look.scale','device','100','look',T('Cỡ chữ hệ thống (%)','System text size (%)','システムの文字サイズ（％）'),'number'],
 ['gest.swipeL','device','trash','gestures',T('Vuốt trái trên ghi chú','Swipe left on a note','ノートを左にスワイプ'),'enum',['trash','pin','move','none']],
 ['gest.swipeR','device','pin','gestures',T('Vuốt phải trên ghi chú','Swipe right on a note','ノートを右にスワイプ'),'enum',['pin','trash','move','none']],
 ['gest.long','device','select','gestures',T('Nhấn giữ một ghi chú','Long-press a note','ノートを長押し'),'enum',['select','menu','preview']],
 ['gest.fab','device','note','gestures',T('Nút + chạm một lần','Tap the + button','＋ボタンのタップ'),'enum',['note','checklist','event','quick']],
 ['fb.haptics','device',true,'gestures',T('Rung phản hồi','Haptic feedback','触覚フィードバック'),'bool'],
 ['fb.sounds','device',false,'gestures',T('Âm thanh thao tác','Interface sounds','操作音'),'bool'],
 ['priv.applock','device',false,'privacy',T('Khóa ứng dụng','App lock','アプリロック'),'bool'],
 ['priv.lockDelay','device',60,'privacy',T('Khóa sau (giây)','Lock after (sec)','ロックまでの時間（秒）'),'enum',[0,30,60,300]],
 ['priv.hideSwitcher','device',true,'privacy',T('Ẩn nội dung khi chuyển app','Hide content in app switcher','アプリ切替で内容を隠す'),'bool'],
 ['data.wifiOnly','device',false,'data',T('Chỉ đồng bộ bằng Wi-Fi','Sync on Wi-Fi only','Wi-Fiのみで同期'),'bool'],
 ['data.lowData','device',false,'data',T('Tiết kiệm dữ liệu','Low-data mode','データ節約'),'bool'],
 ['data.offlineMonths','device',2,'data',T('Tải trước lịch (tháng)','Pre-download calendar (months)','カレンダーの先読み（月）'),'enum',[0,1,2,6]],
 ['data.offlineWs','device',['w1'],'data',T('Không gian tải sẵn để dùng offline','Workspaces kept offline','オフライン用に保持するワークスペース'),'list'],
 ['data.autoClear','device',30,'data',T('Tự xóa bộ nhớ đệm cũ sau (ngày)','Auto-clear cache after (days)','古いキャッシュの自動削除（日）'),'enum',[7,30,90,0]],
 ['ws.inviteRole','workspace','editor','workspace',T('Vai trò mặc định của người được mời','Default role for invitees','招待メンバーの既定の役割'),'enum',['viewer','commenter','editor']],
 ['ws.membersInvite','workspace',false,'workspace',T('Người chỉnh sửa được mời thêm','Editors can invite people','編集者がメンバーを招待可能'),'bool'],
 ['ws.publicLinks','workspace',true,'workspace',T('Cho phép liên kết công khai','Allow public links','公開リンクを許可'),'bool'],
 ['ws.trashDays','workspace',30,'workspace',T('Giữ thùng rác (ngày)','Keep trash (days)','ゴミ箱の保存期間（日）'),'enum',[7,30,90]],
 ['ws.dailyShared','workspace',true,'workspace',T('Ghi chú hằng ngày dùng chung','Shared daily notes','デイリーノートを共有'),'bool']
];
var DEFS={},ORDER=[];D.forEach(function(r){DEFS[r[0]]={key:r[0],scope:r[1],def:r[2],group:r[3],label:r[4],type:r[5],options:r[6]||null};ORDER.push(r[0])});
var VIS={'lang':function(v){return {lang:v}},'look.theme':function(v){return {theme:v}},'look.accent':function(v){return {accent:String(v).replace('#','')}},'look.density':function(v){return {density:v}},'look.radius':function(v){return {radius:v}},'look.touch':function(v){return {touch:v}},'look.onehand':function(v){return {onehand:v?'1':'0'}},'look.hand':function(v){return {hand:v}},'look.motion':function(v){return {motion:v?'1':'0'}},'look.scale':function(v){return {scale:String(v)}}};
function load(){try{var s=JSON.parse(localStorage.getItem(KEY));if(s&&s.v===1)return s}catch(e){}return {v:1,values:{},hist:[]}}
var S=load(),subs=[],bc=window.BroadcastChannel?new BroadcastChannel(CH):null;
function save(){try{localStorage.setItem(KEY,JSON.stringify(S))}catch(e){}}
function eq(a,b){return JSON.stringify(a)===JSON.stringify(b)}
var RANK=['viewer','commenter','editor','admin','owner'];
function canEdit(k){var d=DEFS[k];if(!d||d.scope!=='workspace')return true;var T=window.TCN,r=(T&&T.params&&T.params.role)||'owner',i=RANK.indexOf(r);return k==='ws.membersInvite'?i>=4:i>=3}
function get(k){if(!DEFS[k])return undefined;return k in S.values?S.values[k]:DEFS[k].def}
function notify(k){subs.forEach(function(f){try{f(k,get(k))}catch(e){console.error(e)}})}
function applyVisual(k,v){if(VIS[k]&&window.TCN&&TCN.request){try{TCN.request(VIS[k](v))}catch(e){}}}
function set(k,v,opt){
  if(!DEFS[k])return false;opt=opt||{};var from=get(k);if(eq(from,v))return false;
  if(eq(v,DEFS[k].def))delete S.values[k];else S.values[k]=v;
  if(!opt.silent){S.hist.push({t:opt.t||Date.now(),k:k,from:from,to:v});if(S.hist.length>200)S.hist.shift()}
  save();if(!opt.noApply)applyVisual(k,v);notify(k);if(bc)bc.postMessage({k:k,v:v});return true}
function reset(k){if(!canEdit(k))return false;return set(k,DEFS[k]?DEFS[k].def:undefined)}
function resetScope(scope){ORDER.forEach(function(k){if(!scope||DEFS[k].scope===scope||DEFS[k].group===scope)reset(k)})}
function changed(){return ORDER.filter(function(k){return k in S.values})}
function undo(){var h=S.hist[S.hist.length-1];if(!h||!canEdit(h.k)){return null}S.hist.pop();if(eq(h.from,DEFS[h.k].def))delete S.values[h.k];else S.values[h.k]=h.from;save();applyVisual(h.k,h.from);notify(h.k);if(bc)bc.postMessage({k:h.k,v:h.from});return h}
if(bc)bc.onmessage=function(e){var m=e.data;if(!m)return;S=load();notify(m.k)};
window.addEventListener('storage',function(e){if(e.key===KEY){S=load();notify('*')}});
var SC={account:{icon:'cloud',t:T('Theo tài khoản — đồng bộ mọi máy của bạn','Account — syncs to all your devices','アカウント — すべての端末に同期'),s:T('Tài khoản','Account','アカウント')},
 device:{icon:'phone',t:T('Chỉ máy này — không đổi các máy khác','This device only','この端末のみ'),s:T('Máy này','This device','この端末')},
 workspace:{icon:'users',t:T('Cả không gian — mọi thành viên; cần quyền Quản trị viên','Whole workspace — all members; Admin required','ワークスペース全体 — 管理者が必要'),s:T('Không gian','Workspace','ワークスペース')}};
function L(o){var l=(window.TCN&&TCN.lang&&TCN.lang())||'vi';return o[l]||o.en||o.vi}
function badge(k){var d=DEFS[k];if(!d)return '';var sc=SC[d.scope];var ic=(window.TCN_ICONS&&TCN_ICONS[sc.icon])?'<svg class="ic sm" viewBox="0 0 24 24" aria-hidden="true">'+TCN_ICONS[sc.icon]+'</svg>':'';return '<span class="scope-badge scope-'+d.scope+'" title="'+L(sc.t).replace(/"/g,'&quot;')+'">'+ic+L(sc.s)+'</span>'}
window.TCNPrefs={canEdit:canEdit,defs:DEFS,order:ORDER,get:get,set:set,reset:reset,resetScope:resetScope,changed:changed,undo:undo,history:function(){return S.hist.slice()},on:function(f){subs.push(f)},scopes:SC,badge:badge,text:L,isDefault:function(k){return !(k in S.values)},clearAll:function(){changed().forEach(function(k){reset(k)});var keep={};changed().forEach(function(k){keep[k]=S.values[k]});S={v:1,values:keep,hist:[]};save();notify('*')},
 mirror:function(p){var m={theme:'look.theme',accent:'look.accent',density:'look.density',radius:'look.radius',touch:'look.touch',hand:'look.hand',scale:'look.scale',lang:'lang'};Object.keys(p||{}).forEach(function(k){if(m[k])set(m[k],String(p[k]),{noApply:true});else if(k==='onehand')set('look.onehand',p[k]==='1'||p[k]===1||p[k]===true,{noApply:true});else if(k==='motion')set('look.motion',p[k]==='1'||p[k]===1||p[k]===true,{noApply:true})})},
 restore:function(P,DEF){var o={};Object.keys(VIS).forEach(function(k){if(k in S.values){var q=VIS[k](S.values[k]);Object.keys(q).forEach(function(n){if(String(P[n])===String(DEF[n]))o[n]=q[n]})}});return o}};
})();
