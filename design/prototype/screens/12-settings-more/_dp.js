/* _dp.js — thư viện dùng chung cho 6 màn Cài đặt của khu 12-settings-more (REGION, CALENDAR, NOTES, STORAGE, OFFLINE, SYNC), T205r.
   Cần core.js + prefs.js đã tải. Cung cấp: dựng hàng cài đặt (nhãn phạm vi, đã đổi, đặt lại), chip/công tắc gắn kho TCNPrefs, hoàn tác bằng toast,
   kéo liên tục (DP.live), định dạng ngày/giờ/múi giờ theo cài đặt, "dock" khung xem trước (inline ↔ cột phải ≥ 840dp). */
(function(){
'use strict';
if(!window.TCN||!window.TCNPrefs)return;
var TCN=window.TCN,PF=window.TCNPrefs,P=TCN.params;
var DP=window.DP={};
function Q(s,r){return (r||document).querySelector(s)}
function QA(s,r){return Array.prototype.slice.call((r||document).querySelectorAll(s))}
DP.$=Q;DP.$$=QA;
DP.t=function(vi,en,ja){return TCN.t({vi:vi,en:en,ja:ja})};
DP.L=function(o){return TCN.t(o)};
DP.esc=function(s){return String(s==null?'':s).replace(/[&<>"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]})};
DP.z=function(n){return n<10?'0'+n:''+n};
DP.ic=function(n,c){return TCN.icon(n,c||'')};
DP.lang=function(){return TCN.lang()};
DP.needNet=function(){TCN.toast({vi:'Cần có mạng để làm việc này',en:'You need to be online for this',ja:'この操作にはネット接続が必要です'})};
DP.offline=function(){return P.offline==='1'};
DP.same=function(a,b){return JSON.stringify(a)===JSON.stringify(b)};

/* ---------- lưu trạng thái mô phỏng riêng của màn hình (an toàn khi không có localStorage) ---------- */
var MEM={};
DP.ls=function(k,v){var key='tcnp-dp-'+k;
  try{if(v===undefined){var r=localStorage.getItem(key);return r==null?null:JSON.parse(r)}
    if(v===null)localStorage.removeItem(key);else localStorage.setItem(key,JSON.stringify(v))}
  catch(e){if(v===undefined)return MEM[k]===undefined?null:MEM[k];MEM[k]=(v===null?undefined:v)}};

/* ---------- cài đặt: nhãn, đặt, hoàn tác ---------- */
DP.label=function(k){return PF.defs[k]?PF.text(PF.defs[k].label):k};
function lbl3(k){return PF.defs[k].label}
DP.scopeText=function(k){var d=PF.defs[k];return d?PF.text(PF.scopes[d.scope].t):''};
DP.undo=function(){return PF.undo()};
function txt3(o,l){return typeof o==='string'?o:(o[l]||o.en||o.vi)}
DP.toastChange=function(k,txt){
  var d=PF.defs[k],L3=lbl3(k),m={};['vi','en','ja'].forEach(function(l){m[l]=(l==='vi'?'Đã đổi: ':l==='ja'?'変更：':'Changed: ')+L3[l]+(txt?' → '+txt3(txt,l):'')});
  TCN.toast(m,{act:{vi:'Hoàn tác',en:'Undo',ja:'元に戻す'},fn:function(){PF.undo()},ms:3600});
};
DP.set=function(k,v,o){o=o||{};var ch=PF.set(k,v);if(ch&&!o.quiet)DP.toastChange(k,o.txt);return ch};
/* kéo liên tục: ghi tạm không nhật ký, rồi gộp thành MỘT bước hoàn tác khi dừng 0,7 giây hoặc khi nhả tay */
var LIVE={};
DP.live=function(k,v){var s=LIVE[k]||(LIVE[k]={orig:PF.get(k)});PF.set(k,v,{silent:true});clearTimeout(s.t);s.t=setTimeout(function(){DP.flush(k)},700)};
DP.flush=function(k,txt){var s=LIVE[k];if(!s)return;clearTimeout(s.t);delete LIVE[k];var cur=PF.get(k);if(DP.same(cur,s.orig))return;PF.set(k,s.orig,{silent:true});DP.set(k,cur,{txt:txt})};
DP.resetKey=function(k){if(PF.isDefault(k))return;PF.reset(k);var m={};['vi','en','ja'].forEach(function(l){m[l]=(l==='vi'?'Đã đặt lại: ':l==='ja'?'リセットしました：':'Reset: ')+lbl3(k)[l]});TCN.toast(m,{act:{vi:'Hoàn tác',en:'Undo',ja:'元に戻す'},fn:function(){PF.undo()},ms:3600})};

/* ---------- dựng HTML ---------- */
DP.meta=function(k){
  return '<div class="dp-meta" data-dp-meta="'+k+'"><button class="dp-scope" data-dp-scope="'+k+'" aria-label="'+DP.esc(DP.t('Phạm vi: ','Scope: ','範囲：')+DP.scopeText(k))+'">'+PF.badge(k)+'</button>'+
   '<span class="dp-chg"><i></i>'+DP.t('Đã đổi','Changed','変更済み')+'</span>'+
   '<button class="dp-reset" data-dp-reset="'+k+'" aria-label="'+DP.esc(DP.t('Đặt lại về mặc định: ','Reset to default: ','既定に戻す：')+DP.label(k))+'">'+DP.ic('refresh')+DP.t('Đặt lại','Reset','リセット')+'</button></div>'};
DP.refreshMeta=function(){QA('[data-dp-meta]').forEach(function(m){m.classList.toggle('chg',!PF.isDefault(m.getAttribute('data-dp-meta')))})};
/* o: {k, ic, icc, t:{vi,en,ja}, d:{…}, ctl (html bên phải tiêu đề), body (html bên dưới), sw (cả hàng bấm được), id, cls, noMeta, val} */
DP.row=function(o){
  var h='<div class="dp-row'+(o.cls?' '+o.cls:'')+'"'+(o.id?' id="'+o.id+'"':'')+'><div class="dp-rh"'+(o.sw?' data-dp-swrow':'')+'>';
  if(o.ic)h+='<span class="lead'+(o.icc?' '+o.icc:'')+'">'+DP.ic(o.ic)+'</span>';
  h+='<div class="dp-rt"><div class="dp-t1">'+DP.L(o.t)+'</div>'+(o.d?'<div class="dp-t2">'+DP.L(o.d)+'</div>':'')+'</div>'+(o.ctl||'')+'</div>';
  if(o.body)h+='<div class="dp-rb">'+o.body+'</div>';
  if(o.k&&!o.noMeta)h+=DP.meta(o.k);
  return h+'</div>'};
DP.sw=function(k,aria){return '<span class="switch-hit"><span class="switch" role="switch" tabindex="0" aria-checked="false" data-dp-sw="'+k+'" aria-label="'+DP.esc(aria||DP.label(k))+'"></span></span>'};
DP.syncSwitches=function(){QA('[data-dp-sw]').forEach(function(s){var on=!!PF.get(s.getAttribute('data-dp-sw'));s.classList.toggle('on',on);s.setAttribute('aria-checked',on)})};
var OPTS={};
/* chip chọn một: opts [{v, l:{vi,en,ja}|string, ic}] — chọn thì ghi vào kho */
DP.chips=function(k,opts,o){o=o||{};OPTS[k]=opts;
  return '<div class="dp-chips'+(o.cls?' '+o.cls:' scroll')+'" role="radiogroup" aria-label="'+DP.esc(DP.label(k))+'" data-dp-chips="'+k+'">'+opts.map(function(x,i){
    return '<button class="chip tap" role="radio" aria-checked="false" data-i="'+i+'">'+(x.ic?DP.ic(x.ic,'sm'):'')+'<span>'+DP.L(x.l)+'</span></button>'}).join('')+'</div>'};
DP.syncChips=function(){QA('[data-dp-chips]').forEach(function(g){var k=g.getAttribute('data-dp-chips'),cur=PF.get(k),os=OPTS[k]||[];
  QA('.chip',g).forEach(function(c){var on=DP.same(os[+c.getAttribute('data-i')].v,cur);c.classList.toggle('sel',on);c.setAttribute('aria-checked',on)})})};
DP.optLabel=function(k,v){var os=OPTS[k]||[];for(var i=0;i<os.length;i++)if(DP.same(os[i].v,v))return os[i].l;return String(v)};

/* ---------- sự kiện chung ---------- */
var inited=false;
DP.init=function(){
  if(inited)return;inited=true;
  document.addEventListener('click',function(e){
    var t=e.target;
    var sc=t.closest('[data-dp-scope]');
    if(sc){var k=sc.getAttribute('data-dp-scope'),d=PF.defs[k],s=PF.scopes[d.scope];
      TCN.toast(s.t,{act:{vi:'Chi tiết',en:'Details',ja:'詳細'},fn:function(){TCN.go('SCR-SET-SCOPES')},ms:4200});return}
    var rs=t.closest('[data-dp-reset]');if(rs){DP.resetKey(rs.getAttribute('data-dp-reset'));return}
    var ch=t.closest('[data-dp-chips] .chip');
    if(ch){var g=ch.parentNode,k2=g.getAttribute('data-dp-chips'),os=OPTS[k2]||[],o=os[+ch.getAttribute('data-i')];if(o)DP.set(k2,o.v,{txt:o.l});return}
    var row=t.closest('[data-dp-swrow]');
    if(row&&!t.closest('.switch,.switch-hit,button,a,input,select')){var sw=row.querySelector('.switch');if(sw)sw.click()}
  });
  document.addEventListener('tcn:change',function(e){var s=e.target&&e.target.closest&&e.target.closest('[data-dp-sw]');if(!s)return;
    var k=s.getAttribute('data-dp-sw'),on=s.classList.contains('on');DP.set(k,on,{txt:on?{vi:'Bật',en:'On',ja:'オン'}:{vi:'Tắt',en:'Off',ja:'オフ'}})});
  document.addEventListener('keydown',function(e){var s=e.target&&e.target.closest&&e.target.closest('[role=switch]');if(s&&(e.key===' '||e.key==='Enter')){e.preventDefault();s.click()}});
  PF.on(function(){DP.refreshMeta();DP.syncSwitches();DP.syncChips()});
  /* menu "…" của thanh tiêu đề: đặt lại cả nhóm */
  document.addEventListener('click',function(e){var b=e.target.closest('[data-dp-resetgroup]');if(!b)return;
    var g=b.getAttribute('data-dp-resetgroup').split(','),ks=PF.order.filter(function(k){return g.indexOf(PF.defs[k].group)>=0&&!PF.isDefault(k)});
    var d=Q('#dDpReset');if(!d)return;
    d.innerHTML='<h3>'+DP.t('Đặt lại nhóm này?','Reset this group?','このグループをリセットしますか？')+'</h3><p>'+(ks.length?DP.t(ks.length+' cài đặt đã đổi sẽ về mặc định. Bạn có thể xem lại trong nhật ký cài đặt.',ks.length+' changed setting(s) will go back to their defaults. You can review them in the settings log.','変更した'+ks.length+'件の設定が既定に戻ります。設定ログで確認できます。'):DP.t('Mọi cài đặt trong nhóm này đang là mặc định rồi.','Everything in this group is already at its default.','このグループはすべて既定のままです。'))+'</p><div class="d-actions"><button class="btn text" data-close>'+DP.t('Hủy','Cancel','キャンセル')+'</button>'+(ks.length?'<button class="btn primary" id="dpDoReset">'+DP.t('Đặt lại','Reset','リセット')+'</button>':'')+'</div>';
    var bt=Q('#dpDoReset');if(bt)bt.addEventListener('click',function(){ks.forEach(function(k){PF.reset(k)});TCN.close();TCN.toast({vi:'Đã đặt lại '+ks.length+' cài đặt',en:ks.length+' setting(s) reset',ja:ks.length+'件の設定をリセットしました'})});
    setTimeout(function(){TCN.open('dDpReset')},0)},true);
};

/* ---------- dock: một khung xem trước, nằm trong dòng (hẹp) hoặc cột phải (≥ 840dp) ---------- */
var mq=window.matchMedia?window.matchMedia('(min-width:840px)'):null,docks=[];
function placeDocks(){docks.forEach(function(d){var wide=mq&&mq.matches,host=wide?d.aside:d.inline;if(host&&d.node&&d.node.parentNode!==host)host.appendChild(d.node)})}
DP.dock=function(node,inline,aside){docks=docks.filter(function(d){return document.contains(d.node)});docks.push({node:node,inline:inline,aside:aside});placeDocks();
  if(mq&&!DP._mq){DP._mq=true;(mq.addEventListener?mq.addEventListener('change',placeDocks):mq.addListener(placeDocks))}};

/* ---------- ngày giờ theo cài đặt ---------- */
var DOWL={vi:['Chủ Nhật','Thứ Hai','Thứ Ba','Thứ Tư','Thứ Năm','Thứ Sáu','Thứ Bảy'],en:['Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'],ja:['日曜日','月曜日','火曜日','水曜日','木曜日','金曜日','土曜日']};
var DOWS={vi:['CN','T2','T3','T4','T5','T6','T7'],en:['Sun','Mon','Tue','Wed','Thu','Fri','Sat'],ja:['日','月','火','水','木','金','土']};
var MEN3=['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
DP.dowS=function(i,l){return DOWS[l||DP.lang()][i]};
DP.dowL=function(i,l){return DOWL[l||DP.lang()][i]};
DP.today=new Date(2026,9,26);   /* "hôm nay" của prototype: Thứ Hai 26/10/2026 */
DP.fmtDate=function(d,l,fmt){
  var y=d.getFullYear(),m=d.getMonth()+1,n=d.getDate(),w=d.getDay(),z=DP.z;
  if(!fmt||fmt==='auto'){
    if(l==='vi')return DOWL.vi[w]+', '+n+'/'+m+'/'+y;
    if(l==='ja')return y+'年'+m+'月'+n+'日（'+DOWS.ja[w]+'）';
    return DOWS.en[w]+', '+MEN3[m-1]+' '+n+', '+y}
  var num=fmt==='dmy'?z(n)+'/'+z(m)+'/'+y:fmt==='mdy'?z(m)+'/'+z(n)+'/'+y:y+(l==='ja'?'/':'-')+z(m)+(l==='ja'?'/':'-')+z(n);
  if(l==='ja')return num+'（'+DOWS.ja[w]+'）';
  return (l==='vi'?DOWL.vi[w]:DOWS.en[w])+', '+num};
DP.is24=function(l,mode){mode=mode||PF.get('region.time24');return mode==='24'?true:mode==='12'?false:l!=='en'};
DP.fmtTime=function(min,l,mode){min=((Math.round(min)%1440)+1440)%1440;var h=Math.floor(min/60),mm=min%60,a=h<12,h12=h%12||12,z=DP.z;
  if(DP.is24(l,mode))return z(h)+':'+z(mm);
  if(l==='vi')return h12+':'+z(mm)+' '+(a?'SA':'CH');
  if(l==='ja')return (a?'午前':'午後')+h12+':'+z(mm);
  return h12+':'+z(mm)+' '+(a?'AM':'PM')};
DP.fmtHour=function(h,l,mode){return DP.fmtTime(h*60,l,mode)};
DP.firstDay=function(){var f=PF.get('region.firstDay');return f==='mon'?1:f==='sun'?0:f==='sat'?6:(DP.lang()==='vi'?1:0)};
DP.firstDayName=function(i){return {1:{vi:'Thứ Hai',en:'Monday',ja:'月曜日'},0:{vi:'Chủ Nhật',en:'Sunday',ja:'日曜日'},6:{vi:'Thứ Bảy',en:'Saturday',ja:'土曜日'}}[i]};
DP.durText=function(m){var h=Math.floor(m/60),mm=m%60,l=DP.lang();
  if(l==='vi')return (h?h+' giờ':'')+(h&&mm?' ':'')+(mm?mm+' phút':'');if(l==='ja')return (h?h+'時間':'')+(mm?mm+'分':'');
  return (h?h+' hr':'')+(h&&mm?' ':'')+(mm?mm+' min':'')};
DP.mbText=function(mb){var l=DP.lang();if(mb>=1024){var g=(mb/1024).toFixed(1);return (l==='vi'?g.replace('.',','):g)+' GB'}var v=Math.round(mb*10)/10;return (l==='vi'&&v%1?String(v).replace('.',','):String(v))+' MB'};
/* tuần ISO của dòng có Thứ Năm */
DP.isoWeek=function(d){var t=new Date(Date.UTC(d.getFullYear(),d.getMonth(),d.getDate()));var dn=t.getUTCDay()||7;t.setUTCDate(t.getUTCDate()+4-dn);var y0=new Date(Date.UTC(t.getUTCFullYear(),0,1));return Math.ceil(((t-y0)/864e5+1)/7)};
DP.TZ={'Asia/Ho_Chi_Minh':{off:420,n:{vi:'TP. Hồ Chí Minh',en:'Ho Chi Minh City',ja:'ホーチミン'},ab:'ICT'},'Asia/Tokyo':{off:540,n:{vi:'Tokyo',en:'Tokyo',ja:'東京'},ab:'JST'},'Europe/London':{off:0,n:{vi:'London',en:'London',ja:'ロンドン'},ab:'GMT'},'America/New_York':{off:-240,n:{vi:'New York',en:'New York',ja:'ニューヨーク'},ab:'EDT'}};
DP.HN={off:420,n:{vi:'Hà Nội',en:'Hanoi',ja:'ハノイ'},ab:'ICT'};

DP.footLinks=function(){return '<div class="dp-foot"><button class="btn tonal" data-go="SCR-SET-LOG">'+DP.ic('history','sm')+'<span>'+DP.t('Nhật ký cài đặt','Settings log','設定ログ')+'</span></button><button class="btn outline" data-go="SCR-SET-SCOPES">'+DP.ic('info','sm')+'<span>'+DP.t('Phạm vi cài đặt','Settings scopes','設定の範囲')+'</span></button></div>'};
})();
