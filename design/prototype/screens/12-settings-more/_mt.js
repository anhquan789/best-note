/* _mt.js — tiện ích dùng chung của khu 12-settings-more (phần meta/trợ giúp) và SET-HOME.
   Nạp SAU core.js. Không đổi assets/. Dùng TCNPrefs (prefs.js) khi có; mọi thứ bọc try/catch. */
(function(){
'use strict';
var MT={};window.MT=MT;
function $(s,r){return (r||document).querySelector(s)}
function $$(s,r){return Array.prototype.slice.call((r||document).querySelectorAll(s))}
MT.$=$;MT.$$=$$;
MT.t=function(a,b,c){return TCN.t({vi:a,en:b,ja:c})};
MT.T=function(o){return TCN.t(o)};
MT.esc=function(s){return String(s==null?'':s).replace(/[&<>"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]})};
MT.lsGet=function(k){try{return localStorage.getItem('tcnp-'+k)}catch(e){return null}};
MT.lsSet=function(k,v){try{localStorage.setItem('tcnp-'+k,v)}catch(e){}};
MT.lsDel=function(k){try{localStorage.removeItem('tcnp-'+k)}catch(e){}};
MT.isOff=function(){return TCN.params.offline==='1'};
MT.motion=function(){return TCN.params.motion!=='1'};
MT.needNet=function(){TCN.toast({vi:'Cần có mạng để làm việc này',en:'You need to be online for this',ja:'この操作にはネット接続が必要です'})};
MT.clip=function(txt,ok){try{navigator.clipboard.writeText(txt).then(ok,ok)}catch(e){ok&&ok()}};
MT.icon=function(n,c){return TCN.icon(n,c||'sm')};
MT.canAdmin=function(){return TCN.can('admin')};

/* nhãn giao diện cũ của khu 09 (tương phản cao, chữ đậm) + bấm cả hàng để bật công tắc */
(function(){var d=document.documentElement;if(MT.lsGet('hc')==='1')d.classList.add('sx-hc');if(MT.lsGet('bold')==='1')d.classList.add('sx-bold')})();
document.addEventListener('click',function(e){var r=e.target.closest('.sx-swrow');if(r&&!e.target.closest('.switch,.check,.check-hit,button,a,input')){var s=r.querySelector('.switch,.check');if(s)s.click()}});

/* ---------- giờ, ngày ---------- */
function use24(){var v=window.TCNPrefs?TCNPrefs.get('region.time24'):'auto';if(v==='24')return true;if(v==='12')return false;return TCN.params.lang!=='en'}
MT.clock=function(ms){var d=new Date(ms),h=d.getHours(),m=('0'+d.getMinutes()).slice(-2);if(use24())return ('0'+h).slice(-2)+':'+m;return (h%12||12)+':'+m+' '+(h<12?'AM':'PM')};
MT.dayLabel=function(ms){var d=new Date(ms),n=new Date(),a=new Date(n.getFullYear(),n.getMonth(),n.getDate()).getTime(),b=new Date(d.getFullYear(),d.getMonth(),d.getDate()).getTime(),diff=Math.round((a-b)/864e5);
  if(diff<=0)return MT.t('Hôm nay','Today','今日');if(diff===1)return MT.t('Hôm qua','Yesterday','昨日');
  var L=TCN.params.lang,M=['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][d.getMonth()];
  return L==='vi'?d.getDate()+'/'+(d.getMonth()+1)+'/'+d.getFullYear():L==='ja'?(d.getMonth()+1)+'月'+d.getDate()+'日':M+' '+d.getDate()+', '+d.getFullYear()};
MT.ago=function(ms){var s=Math.max(0,Math.round((Date.now()-ms)/1000));
  if(s<45)return MT.t('vừa xong','just now','たった今');var m=Math.round(s/60);if(m<60)return MT.t(m+' phút trước',m+' min ago',m+'分前');
  var h=Math.round(m/60);if(h<24)return MT.t(h+' giờ trước',h+' h ago',h+'時間前');var d=Math.round(h/24);return MT.t(d+' ngày trước',d+' d ago',d+'日前')};

/* ---------- tên nhóm, giá trị dễ đọc ---------- */
var G3={region:['Ngôn ngữ và khu vực','Language & region','言語と地域'],calendar:['Lịch','Calendar','カレンダー'],notes:['Ghi chú','Notes','ノート'],look:['Giao diện','Appearance','外観'],gestures:['Cử chỉ và phản hồi','Gestures & feedback','ジェスチャーとフィードバック'],privacy:['Quyền riêng tư và bảo mật','Privacy & security','プライバシーとセキュリティ'],data:['Dữ liệu và ngoại tuyến','Data & offline','データとオフライン'],workspace:['Không gian làm việc','Workspace','ワークスペース']};
MT.groupName=function(g){var a=G3[g]||[g,g,g];return MT.t(a[0],a[1],a[2])};
var V3={
 auto:['Theo hệ thống','System default','システム設定'],
 dmy:['Ngày/tháng/năm','Day/Month/Year','日/月/年'],mdy:['Tháng/ngày/năm','Month/Day/Year','月/日/年'],ymd:['Năm/tháng/ngày','Year/Month/Day','年/月/日'],
 '24':['24 giờ','24-hour','24時間'],'12':['12 giờ (AM/PM)','12-hour (AM/PM)','12時間（AM/PM）'],
 mon:['Thứ Hai','Monday','月曜日'],sun:['Chủ Nhật','Sunday','日曜日'],sat:['Thứ Bảy','Saturday','土曜日'],
 'Asia/Tokyo':['Tokyo (GMT+9)','Tokyo (GMT+9)','東京（GMT+9）'],'Asia/Ho_Chi_Minh':['TP. Hồ Chí Minh (GMT+7)','Ho Chi Minh City (GMT+7)','ホーチミン（GMT+7）'],'Europe/London':['London','London','ロンドン'],'America/New_York':['New York','New York','ニューヨーク'],
 month:['Tháng','Month','月'],week:['Tuần','Week','週'],day:['Ngày','Day','日'],agenda:['Danh sách','Agenda','予定リスト'],
 light:['Sáng','Light','ライト'],dark:['Tối','Dark','ダーク'],
 compact:['Gọn','Compact','コンパクト'],comfortable:['Vừa','Comfortable','標準'],spacious:['Thoáng','Spacious','ゆったり'],
 sharp:['Vuông vức','Sharp','シャープ'],soft:['Mềm','Soft','ソフト'],round:['Tròn','Round','丸'],
 R:['Phải','Right','右'],L:['Trái','Left','左'],
 trash:['Xóa (vào thùng rác)','Delete (to trash)','削除（ゴミ箱へ）'],pin:['Ghim','Pin','固定'],move:['Chuyển thư mục','Move to folder','フォルダーへ移動'],none:['Không làm gì','Do nothing','何もしない'],
 select:['Chọn nhiều ghi chú','Select several','複数選択'],menu:['Mở menu','Open menu','メニューを開く'],preview:['Xem nhanh','Quick look','クイックルック'],
 note:['Ghi chú mới','New note','新規ノート'],checklist:['Checklist mới','New checklist','新規チェックリスト'],event:['Sự kiện mới','New event','新規予定'],quick:['Ghi chú nhanh','Quick note','クイックノート'],
 viewer:['Người xem','Viewer','閲覧者'],commenter:['Người bình luận','Commenter','コメント可'],editor:['Người chỉnh sửa','Editor','編集者'],
 vi:['Tiếng Việt','Tiếng Việt','Tiếng Việt'],en:['English','English','English'],ja:['日本語','日本語','日本語']
};
function vt(v){var a=V3[v];return a?MT.t(a[0],a[1],a[2]):String(v)}
var ON=['Bật','On','オン'],OFF=['Tắt','Off','オフ'];
MT.onOff=function(b){var a=b?ON:OFF;return MT.t(a[0],a[1],a[2])};
MT.fmtVal=function(k,v){
  var d=window.TCNPrefs&&TCNPrefs.defs[k];if(!d)return String(v);
  if(d.type==='bool')return MT.onOff(v);
  var s=function(a,b,c){return MT.t(a,b,c)};
  switch(k){
   case 'look.theme':return v==='auto'?s('Theo hệ thống','System','システム'):vt(v);
   case 'look.accent':return v?('#'+String(v).replace('#','').toUpperCase()):s('Mặc định (teal mực)','Default (ink teal)','標準（インクティール）');
   case 'region.tz2':return v?vt(v):s('Không đặt','Not set','未設定');
   case 'cal.duration':return s(v+' phút',v+' min',v+'分');
   case 'cal.reminder':return v===0?s('Đúng giờ','At start time','開始時刻'):v===1440?s('1 ngày trước','1 day before','1日前'):s(v+' phút trước',v+' min before',v+'分前');
   case 'cal.workStart':case 'cal.workEnd':return v+':00';
   case 'notes.fontScale':case 'look.scale':return v+'%';
   case 'notes.lineHeight':return '×'+v;
   case 'notes.folder':var f=(TCN.data.folders||[]).filter(function(x){return x.id===v})[0];return f?f.name:s('Không đặt','Not set','未設定');
   case 'look.touch':return v+' px';
   case 'priv.lockDelay':return v===0?s('Ngay lập tức','Immediately','すぐに'):v>=60?s((v/60)+' phút',(v/60)+' min',(v/60)+'分'):s(v+' giây',v+' sec',v+'秒');
   case 'data.offlineMonths':return v===0?s('Không tải trước','Off','先読みなし'):s(v+' tháng',v+(v>1?' months':' month'),v+'か月');
   case 'data.offlineWs':var ws=(v||[]).map(function(id){var w=(TCN.data.workspaces||[]).filter(function(x){return x.id===id})[0];return w?w.name:id});return ws.length?ws.join(', '):s('Không có','None','なし');
   case 'data.autoClear':return v===0?s('Không bao giờ','Never','しない'):s(v+' ngày',v+' days',v+'日');
   case 'ws.trashDays':return s(v+' ngày',v+' days',v+'日');
  }
  return vt(v);
};
MT.keyLabel=function(k){var d=TCNPrefs.defs[k];return d?TCNPrefs.text(d.label):k};
MT.scopeShort=function(sc){var s=TCNPrefs.scopes[sc];return s?TCNPrefs.text(s.s):sc};
MT.scopeLong=function(sc){var s=TCNPrefs.scopes[sc];return s?TCNPrefs.text(s.t):sc};
MT.scopeIcon=function(sc){var s=TCNPrefs.scopes[sc];return s?s.icon:'cloud'};
MT.badge=function(k){return window.TCNPrefs?TCNPrefs.badge(k):''};
MT.scopeBadge=function(sc){var ic=TCN.icon(MT.scopeIcon(sc),'sm');return '<span class="scope-badge scope-'+sc+'" title="'+MT.esc(MT.scopeLong(sc))+'">'+ic+MT.esc(MT.scopeShort(sc))+'</span>'};

/* màn hình đích của từng khóa cài đặt */
MT.targetFor=function(k){
  var m={'lang':'SCR-SET-LANG','look.theme':'SCR-SET-APPEARANCE','look.scale':'SCR-SET-TEXT','look.motion':'SCR-SET-TEXT','look.onehand':'SCR-SET-REACH','look.hand':'SCR-SET-REACH','priv.applock':'SCR-SET-APPLOCK','priv.lockDelay':'SCR-SET-APPLOCK','priv.hideSwitcher':'SCR-SET-SECURITY','data.wifiOnly':'SCR-SET-SYNC','data.lowData':'SCR-SET-SYNC','data.offlineMonths':'SCR-SET-OFFLINE','data.offlineWs':'SCR-SET-OFFLINE','data.autoClear':'SCR-SET-STORAGE'};
  if(m[k])return m[k];var g=TCNPrefs.defs[k].group;
  return {region:'SCR-SET-REGION',calendar:'SCR-SET-CALENDAR',notes:'SCR-SET-NOTES',look:'SCR-SET-PERSONALIZE',gestures:'SCR-SET-GESTURES',privacy:'SCR-SET-SECURITY',data:'SCR-SET-SYNC',workspace:'SCR-SET-WSADMIN'}[g]||'SCR-SET-HOME'};

/* ---------- hoàn tác nhiều bước ---------- */
MT.undoN=function(n){var c=0;for(var i=0;i<n;i++){if(TCNPrefs.undo())c++;else break}return c};
MT.toastUndo=function(msg,n){TCN.toast(msg,{ms:5200,act:{vi:'Hoàn tác',en:'Undo',ja:'元に戻す'},fn:function(){MT.undoN(n||1)}})};

/* ---------- gọi hàm vẽ lại khi đổi ngôn ngữ/vai trò hoặc kho cài đặt đổi (từ bất kỳ khung nào) ---------- */
MT.watch=function(fn){var raf=0;function go(){cancelAnimationFrame(raf);raf=requestAnimationFrame(fn)}
  window.addEventListener('tcn:params',go);if(window.TCNPrefs)TCNPrefs.on(go);return go};

/* ---------- giữ để xác nhận ---------- */
MT.hold=function(btn,ms,done){
  var fill=btn.querySelector('.fill'),t0=0,raf=0,on=false;
  function frame(now){if(!on)return;var p=Math.min(1,(now-t0)/ms);fill.style.width=(p*100)+'%';btn.classList.toggle('go',p>.42);if(p>=1){on=false;btn.classList.remove('go');done();setTimeout(function(){fill.style.width='0'},300);return}raf=requestAnimationFrame(frame)}
  function start(e){if(btn.disabled)return;e.preventDefault();on=true;t0=performance.now();raf=requestAnimationFrame(frame)}
  function stop(){if(!on)return;on=false;cancelAnimationFrame(raf);fill.style.transition='width .25s';fill.style.width='0';btn.classList.remove('go');setTimeout(function(){fill.style.transition=''},260)}
  btn.addEventListener('pointerdown',start);['pointerup','pointerleave','pointercancel'].forEach(function(n){btn.addEventListener(n,stop)});
  btn.addEventListener('keydown',function(e){if((e.key===' '||e.key==='Enter')&&!on){start(e);}});
  btn.addEventListener('keyup',function(e){if(e.key===' '||e.key==='Enter')stop()});
  if(TCN.params.motion==='1')btn.addEventListener('click',function(){if(!btn.disabled)done()});
};

/* ---------- hiệu ứng nhỏ ---------- */
MT.pulse=function(el){if(!el||TCN.params.motion==='1'||!el.animate)return;el.animate([{transform:'scale(1)'},{transform:'scale(1.08)'},{transform:'scale(1)'}],{duration:420,easing:'cubic-bezier(.34,1.56,.64,1)'})};
})();
