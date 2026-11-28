/* _ac.js — logic dùng chung của khu "Tài khoản · Bảo mật · Riêng tư · Quản trị không gian" (T205r, khu 12). Đặt tên toàn cục: AC.
   Nạp SAU core.js và prefs.js. Không sửa assets/. Trạng thái riêng lưu localStorage khóa "tcnp-ac-*" (bọc try/catch). */
(function(){
'use strict';
var AC=window.AC={hooks:{}};
function $(s,r){return (r||document).querySelector(s)}
function $$(s,r){return Array.prototype.slice.call((r||document).querySelectorAll(s))}
AC.$=$;AC.$$=$$;
AC.t=function(a,b,c){return TCN.t({vi:a,en:b,ja:c})};
AC.T=function(vi,en,ja){return {vi:vi,en:en,ja:ja}};
AC.esc=function(s){return String(s).replace(/[&<>"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]})};
AC.ls=function(k,d){try{var v=localStorage.getItem('tcnp-ac-'+k);return v==null?d:JSON.parse(v)}catch(e){return d}};
AC.lsSet=function(k,v){try{localStorage.setItem('tcnp-ac-'+k,JSON.stringify(v))}catch(e){}};
AC.lsDel=function(k){try{localStorage.removeItem('tcnp-ac-'+k)}catch(e){}};
AC.offline=function(){return TCN.params.offline==='1'};
AC.needNet=function(){TCN.toast({vi:'Cần có mạng để làm việc này. Hãy thử lại khi đã có mạng.',en:'You need to be online for this. Try again once you’re connected.',ja:'この操作にはネット接続が必要です。接続後にもう一度お試しください。'})};
var touched=false;document.addEventListener('pointerdown',function(){touched=true},true);document.addEventListener('keydown',function(){touched=true},true);
AC.vibrate=function(ms){try{if(touched&&TCNPrefs.get('fb.haptics')&&navigator.vibrate)navigator.vibrate(ms||30)}catch(e){}};

/* nền tảng (iOS/Android) và "máy này" theo tham số dev của lab */
AC.plat=function(){var o=AC.ls('plat','');if(o)return o;var d=String(TCN.params.dev||'');if(/^(pixel|android|fold)/.test(d))return 'android';return 'ios'};
AC.thisDev=function(){var d=String(TCN.params.dev||'');if(/^ipad/.test(d))return 'ipad';if(/^(pixel|android|fold)/.test(d))return 'pixel';if(d==='web')return 'web';return 'iphone'};

/* ----- nhãn phạm vi (đúng định dạng TCNPrefs.badge; cho phép đổi chữ) ----- */
AC.scope=function(scope,label){var sc=TCNPrefs.scopes[scope];var ic=(window.TCN_ICONS&&TCN_ICONS[sc.icon])?'<svg class="ic sm" viewBox="0 0 24 24" aria-hidden="true">'+TCN_ICONS[sc.icon]+'</svg>':'';return '<span class="scope-badge scope-'+scope+'" title="'+AC.esc(TCNPrefs.text(sc.t))+'">'+ic+AC.esc(label?TCN.t(label):TCNPrefs.text(sc.s))+'</span>'};

/* ----- nhãn giá trị của các khóa enum dùng trong khu này ----- */
AC.enumLabels={
 'priv.lockDelay':{0:AC.T('Ngay lập tức','Immediately','すぐ'),30:AC.T('30 giây','30 sec','30秒'),60:AC.T('1 phút','1 min','1分'),300:AC.T('5 phút','5 min','5分')},
 'ws.inviteRole':{viewer:AC.T('Người xem','Viewer','閲覧者'),commenter:AC.T('Người bình luận','Commenter','コメント可'),editor:AC.T('Người chỉnh sửa','Editor','編集者')},
 'ws.trashDays':{7:AC.T('7 ngày','7 days','7日'),30:AC.T('30 ngày','30 days','30日'),90:AC.T('90 ngày','90 days','90日')}
};
AC.valText=function(k,v){var d=TCNPrefs.defs[k];if(d&&d.type==='bool')return v?AC.t('bật','on','オン'):AC.t('tắt','off','オフ');var m=AC.enumLabels[k];if(m&&m[v])return TCN.t(m[v]);return String(v)};

/* ----- đồng bộ giao diện với kho cài đặt ----- */
AC.syncPrefs=function(root){
  root=root||document;
  $$('[data-pref]',root).forEach(function(el){var v=!!TCNPrefs.get(el.getAttribute('data-pref'));el.classList.toggle('on',v);el.setAttribute('aria-checked',v?'true':'false')});
  $$('[data-pref-enum]',root).forEach(function(g){var k=g.getAttribute('data-pref-enum'),v=String(TCNPrefs.get(k));$$('button',g).forEach(function(b){var on=b.getAttribute('data-v')===v;b.classList.toggle('on',on);b.setAttribute('aria-pressed',on?'true':'false')})});
  $$('[data-dot]',root).forEach(function(d){d.classList.toggle('hide',TCNPrefs.isDefault(d.getAttribute('data-dot')))});
  $$('[data-reset]',root).forEach(function(b){b.classList.toggle('hide',TCNPrefs.isDefault(b.getAttribute('data-reset')))});
  $$('[data-badge]',root).forEach(function(b){var k=b.getAttribute('data-badge');var lb=b.getAttribute('data-badge-label');b.innerHTML=lb?AC.scope(TCNPrefs.defs[k].scope,{vi:b.getAttribute('data-badge-label'),en:b.getAttribute('data-badge-label-en'),ja:b.getAttribute('data-badge-label-ja')}):TCNPrefs.badge(k)});
};
var changeFns=[];
AC.onChange=function(f){changeFns.push(f)};
function fanout(k){AC.syncPrefs();changeFns.forEach(function(f){try{f(k)}catch(e){console.error(e)}})}
AC.undoLast=function(){TCNPrefs.undo()};
AC.toastUndo=function(msg){TCN.toast(msg,{act:AC.T('Hoàn tác','Undo','元に戻す'),fn:AC.undoLast,ms:4200})};

/* ghi một giá trị, có hook chặn/đổi hướng, toast "Hoàn tác" */
AC.commit=function(k,v){
  var h=AC.hooks[k];
  if(h){var r=h(v);if(r===false){AC.syncPrefs();return false}}
  var def=TCNPrefs.defs[k];
  if(TCNPrefs.set(k,v)){
    AC.toastUndo({vi:'Đã đổi “'+TCNPrefs.text(def.label)+'”: '+AC.valText(k,v),en:'Changed “'+TCNPrefs.text(def.label)+'”: '+AC.valText(k,v),ja:'「'+TCNPrefs.text(def.label)+'」を変更：'+AC.valText(k,v)});
  }
  AC.syncPrefs();return true;
};
/* đặt lại nhiều khóa một lần, Hoàn tác khôi phục từng khóa */
AC.resetKeys=function(keys){
  var prev={};var any=false;keys.forEach(function(k){prev[k]=TCNPrefs.get(k)});
  keys.forEach(function(k){if(TCNPrefs.reset(k))any=true});
  AC.syncPrefs();
  if(!any){TCN.toast({vi:'Mọi mục đã ở mặc định',en:'Everything is already at default',ja:'すべて既定のままです'});return}
  TCN.toast({vi:'Đã đặt lại về mặc định',en:'Reset to defaults',ja:'既定に戻しました'},{act:AC.T('Hoàn tác','Undo','元に戻す'),fn:function(){keys.forEach(function(k){TCNPrefs.set(k,prev[k])});AC.syncPrefs()},ms:4200});
};

/* sự kiện chung: bật/tắt công tắc, chọn enum, đặt lại một khóa, chạm cả hàng */
document.addEventListener('tcn:change',function(e){
  var t=e.target;if(!t||!t.closest)return;
  var sw=t.closest('[data-pref]');
  if(sw){AC.commit(sw.getAttribute('data-pref'),sw.classList.contains('on'));return}
  var g=t.closest('[data-pref-enum]');
  if(g){var k=g.getAttribute('data-pref-enum');var b=t.closest('button');var raw=b?b.getAttribute('data-v'):null;if(raw==null)return;var opts=TCNPrefs.defs[k].options||[];var val=raw;opts.forEach(function(o){if(String(o)===raw)val=o});AC.commit(k,val)}
});
document.addEventListener('click',function(e){
  var rs=e.target.closest('[data-reset]');
  if(rs){e.preventDefault();var k=rs.getAttribute('data-reset');var from=TCNPrefs.get(k);TCNPrefs.reset(k);AC.syncPrefs();AC.toastUndo({vi:'Đã đặt lại “'+TCNPrefs.text(TCNPrefs.defs[k].label)+'”',en:'Reset “'+TCNPrefs.text(TCNPrefs.defs[k].label)+'”',ja:'「'+TCNPrefs.text(TCNPrefs.defs[k].label)+'」をリセットしました'});return}
  var row=e.target.closest('.ac-swrow');
  if(row&&!e.target.closest('.switch,button,a,input,[data-go],[data-open],[data-reset]')){var s=$('.switch',row);if(s)s.click()}
});
document.addEventListener('keydown',function(e){
  var s=e.target&&e.target.classList&&e.target.classList.contains('switch')?e.target:null;
  if(s&&(e.key===' '||e.key==='Enter')){e.preventDefault();s.click()}
});
TCNPrefs.on(function(k){fanout(k)});
window.addEventListener('tcn:params',function(){AC.syncPrefs()});
window.addEventListener('storage',function(){AC.syncPrefs()});
document.addEventListener('DOMContentLoaded',function(){AC.syncPrefs()});

/* ----- sức khỏe tài khoản (dùng ở SET-ACCOUNT; các màn khác đặt cờ) ----- */
AC.health=function(){return {email:true,lock:!!TCNPrefs.get('priv.applock'),devices:!!AC.ls('devChecked',false),privacy:!!AC.ls('privChecked',false)}};

/* ----- thiết bị đã đăng nhập (mẫu) ----- */
AC.DEV=[
 {id:'ipad',kind:'tablet',name:'iPad Pro 11"',os:AC.T('iPadOS 18.1 · app 1.0.0','iPadOS 18.1 · app 1.0.0','iPadOS 18.1 · アプリ 1.0.0'),loc:AC.T('Hà Nội, Việt Nam','Hanoi, Vietnam','ハノイ（ベトナム）'),last:AC.T('10 phút trước','10 minutes ago','10分前'),pos:{x:56,y:34}},
 {id:'iphone',kind:'phone',name:'iPhone 15',os:AC.T('iOS 18.1 · app 1.0.0','iOS 18.1 · app 1.0.0','iOS 18.1 · アプリ 1.0.0'),loc:AC.T('Hà Nội, Việt Nam','Hanoi, Vietnam','ハノイ（ベトナム）'),last:AC.T('2 giờ trước','2 hours ago','2時間前'),pos:{x:56,y:34}},
 {id:'pixel',kind:'phone',name:'Pixel 7a',os:AC.T('Android 15 · app 1.0.0','Android 15 · app 1.0.0','Android 15 · アプリ 1.0.0'),loc:AC.T('TP. Hồ Chí Minh, Việt Nam','Ho Chi Minh City, Vietnam','ホーチミン（ベトナム）'),last:AC.T('3 ngày trước','3 days ago','3日前'),pos:{x:60,y:62}},
 {id:'web',kind:'web',name:AC.T('Trình duyệt web','Web browser','Webブラウザ'),os:AC.T('Chrome trên macOS','Chrome on macOS','macOS の Chrome'),loc:AC.T('Hà Nội, Việt Nam','Hanoi, Vietnam','ハノイ（ベトナム）'),last:AC.T('Hôm qua 21:40','Yesterday 9:40 PM','昨日 21:40'),pos:{x:56,y:34}},
 {id:'unk',kind:'web',stranger:true,name:AC.T('Chrome trên Windows','Chrome on Windows','Windows の Chrome'),os:AC.T('Windows 11 · trình duyệt web','Windows 11 · web browser','Windows 11 · Webブラウザ'),loc:AC.T('Mumbai, Ấn Độ (gần đúng)','Mumbai, India (approx.)','ムンバイ（インド・おおよそ）'),last:AC.T('Hôm nay 03:12','Today 3:12 AM','今日 3:12'),pos:{x:28,y:52}}
];
function devState(){return {gone:AC.ls('devgone',[]),ok:AC.ls('devok',[])}}
/* SET-DEVICES gọi AC.devInit(state) khi mở: đổi ?state= thì xóa thao tác cũ để thử lại từ đầu */
AC.devInit=function(st){if(AC.ls('devstate','')!==st){AC.lsSet('devstate',st);AC.lsSet('devgone',[]);AC.lsSet('devok',[]);AC.lsDel('strange')}};
AC.devs=function(st){
  st=st||AC.ls('devstate','default');var ds=devState();var me=AC.thisDev();
  return AC.DEV.filter(function(d){
    if(d.id===me)return true;
    if(ds.gone.indexOf(d.id)>=0)return false;
    if(st==='empty')return false;
    if(d.stranger&&st!=='alert')return false;
    return true;
  });
};
AC.devGone=function(id){var ds=devState();if(ds.gone.indexOf(id)<0)ds.gone.push(id);AC.lsSet('devgone',ds.gone)};
AC.devOk=function(id){var ds=devState();if(ds.ok.indexOf(id)<0)ds.ok.push(id);AC.lsSet('devok',ds.ok)};
AC.devIsOk=function(id){return devState().ok.indexOf(id)>=0};
AC.devReset=function(){AC.lsSet('devgone',[]);AC.lsSet('devok',[]);AC.lsDel('strange')};

/* biểu tượng nhận diện (vẽ riêng, không có trong icons.js) */
AC.faceSvg='<svg class="ic lg" viewBox="0 0 24 24" aria-hidden="true"><path d="M4 8V6.5A2.5 2.5 0 016.5 4H8M16 4h1.500A2.500 2.500 0 0120 6.500V8M20 16v1.500a2.500 2.500 0 01-2.500 2.500H16M8 20H6.500A2.500 2.500 0 014 17.500V16"/><path d="M9 9.500v1.200M15 9.500v1.200M12 9.500v3.200h-1M9 15.200c1.800 1.500 4.200 1.500 6 0"/></svg>';
AC.fingerSvg='<svg class="ic lg" viewBox="0 0 24 24" aria-hidden="true"><path d="M6.500 8.500A6.500 6.500 0 0112 5.500c3.600 0 6.500 2.700 6.500 6.100v1.400"/><path d="M5.500 12.500c0-1 .1-1.800.4-2.600M9 18c-.9-1.200-1.500-2.700-1.500-4.400a4.500 4.500 0 019 0c0 1.200.2 2.400.7 3.400M12 12.500v1.600c0 2.200.8 4.200 2.200 5.700M9.500 20.200c-.4-.5-.8-1-1-1.500"/></svg>';
AC.bioIcon=function(){return AC.plat()==='android'?AC.fingerSvg:AC.faceSvg};
AC.bioName=function(){return AC.plat()==='android'?AC.t('vân tay','fingerprint','指紋'):'Face ID'};
})();
