/* ec.js — logic dùng chung cho khu 04-editor-collab (EDIT / VER / CMT). Cần core.js, data.js đã tải. Không phụ thuộc thư viện. */
(function(){
'use strict';
if(!window.TCN||!TCN.t||!window.TCN_DATA)return;
var P=TCN.params;
function T(vi,en,ja){return TCN.t({vi:vi,en:en,ja:ja})}
function esc(s){return String(s==null?'':s).replace(/[&<>"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]})}
function $(s,r){return (r||document).querySelector(s)}
function $$(s,r){return Array.prototype.slice.call((r||document).querySelectorAll(s))}
var EC=window.EC={T:T,esc:esc,$:$,$$:$$,me:'u1'};

/* ---------- lưu tạm (an toàn khi không có localStorage) ---------- */
EC.ls={
  get:function(k,d){try{var v=localStorage.getItem('tcnp-'+k);return v==null?d:JSON.parse(v)}catch(e){return d}},
  set:function(k,v){try{localStorage.setItem('tcnp-'+k,JSON.stringify(v))}catch(e){}},
  del:function(k){try{localStorage.removeItem('tcnp-'+k)}catch(e){}}
};
EC.q=function(k){try{return new URLSearchParams(location.search).get(k)}catch(e){return null}};
EC.offline=function(){return P.offline==='1'};
EC.u=function(id){return TCN.user(id)};
EC.first=function(id){return TCN.user(id).name.split(' ')[0]};
EC.av=function(id,c){return TCN.avatar(TCN.user(id),c)};
EC.ic=function(n,c){return TCN.icon(n,c||'sm')};
EC.shake=function(el){el.classList.remove('shake');void el.offsetWidth;el.classList.add('shake')};
EC.roleName=function(r){return T({owner:'Chủ sở hữu',admin:'Quản trị viên',editor:'Người chỉnh sửa',commenter:'Người bình luận',viewer:'Người xem'}[r],{owner:'Owner',admin:'Admin',editor:'Editor',commenter:'Commenter',viewer:'Viewer'}[r],{owner:'オーナー',admin:'管理者',editor:'編集者',commenter:'コメント可',viewer:'閲覧者'}[r])};
EC.roleOf=function(id){return TCN.user(id).role};
EC.reRender=function(fn){window.addEventListener('tcn:params',fn)};

/* ---------- Nội dung mẫu: ghi chú "Họp kế hoạch quý 4" và 7 phiên bản ---------- */
var V=[
 {id:'v1',d:'d3',hm:'15:30',by:['u1'],lines:['# Họp kế hoạch quý 4','Mục tiêu: ra bản beta.']},
 {id:'v2',d:'d3',hm:'16:02',by:['u6'],name:{vi:'Bản nháp đầu',en:'First draft',ja:'初稿'},lines:['# Họp kế hoạch quý 4','Mục tiêu: ra bản beta.','## Chương trình','- Rà soát tiến độ sprint 12','- Giao diện tiếng Nhật']},
 {id:'v3',d:'d1',hm:'09:15',by:['u1'],lines:['# Họp kế hoạch quý 4','Mục tiêu: ra bản beta trước 30/11.','Ngân sách marketing: 20 triệu cho đợt beta.','## Chương trình','- Rà soát tiến độ sprint 12','- Giao diện tiếng Nhật']},
 {id:'v4',d:'d1',hm:'17:40',by:['u3'],lines:['# Họp kế hoạch quý 4','Mục tiêu: ra bản beta trước 30/11.','Ngân sách marketing: 20 triệu cho đợt beta.','## Chương trình','- Rà soát tiến độ sprint 12','- Giao diện tiếng Nhật: 田中さんが文言を確認します。']},
 {id:'v5',d:'d0',hm:'09:48',by:['u2','u3'],lines:['# Họp kế hoạch quý 4','Mục tiêu: ra bản beta trước 15/12.','## Chương trình','- Rà soát tiến độ sprint 12','- Giao diện tiếng Nhật: 田中さんが文言を確認します。','## Việc cần làm','[ ] Gửi báo giá cho Kuma','[ ] Chốt phạm vi bản 1.0','[ ] Đặt phòng họp tuần sau']},
 {id:'v6',d:'d0',hm:'11:05',by:['u1'],name:{vi:'Bản gửi khách',en:'Sent to client',ja:'顧客送付版'},lines:['# Họp kế hoạch quý 4','Mục tiêu: ra bản beta trước 15/12 cho Studio Hoa Mai và khách hàng Kuma.','## Chương trình','- Rà soát tiến độ sprint 12','- Giao diện tiếng Nhật: 田中さんが文言を確認します。','- Retro cuối quý: thứ Sáu 16:30, Phòng Sen · 3F','## Việc cần làm','[ ] Gửi báo giá cho Kuma','[ ] Chốt phạm vi bản 1.0','[ ] Đặt phòng họp tuần sau','[ ] 議事録を共有する']},
 {id:'v7',d:'d0',hm:'14:20',by:['u2'],lines:['# Họp kế hoạch quý 4','Mục tiêu: ra bản beta trước 15/12 cho Studio Hoa Mai và khách hàng Kuma.','## Chương trình','- Rà soát tiến độ sprint 12','- Giao diện tiếng Nhật: 田中さんが文言を確認します。','- Retro cuối quý: thứ Sáu 16:30, Phòng Sen · 3F','## Việc cần làm','[ ] Gửi báo giá cho Kuma','[ ] Chốt phạm vi bản 1.0','[x] Đặt phòng họp tuần sau','[ ] 議事録を共有する']}
];
V.forEach(function(v,i){var prev=i?V[i-1].lines.join('\n').length:0;v.n=v.lines.join('\n').length;v.delta=v.n-prev;v.idx=i});
EC.VER=V;
EC.CUR=V[V.length-1].lines;
EC.ver=function(id){return V.filter(function(v){return v.id===id})[0]||V[V.length-1]};
EC.dayLabel=function(d){return d==='d0'?T('Hôm nay · 25/10','Today · Oct 25','今日・10月25日'):d==='d1'?T('Hôm qua · 24/10','Yesterday · Oct 24','昨日・10月24日'):T('Thứ Năm · 22/10','Thu · Oct 22','10月22日（木）')};
EC.verTime=function(v){return v.d==='d0'?T('Hôm nay '+v.hm,'Today '+v.hm,'今日 '+v.hm):v.d==='d1'?T('Hôm qua '+v.hm,'Yesterday '+v.hm,'昨日 '+v.hm):T('22/10 '+v.hm,'Oct 22 '+v.hm,'10月22日 '+v.hm)};
EC.verName=function(v){return v.name?TCN.t(v.name):''};
EC.authors=function(v){return v.by.map(function(i){return TCN.user(i).name}).join(' · ')};
EC.deltaHTML=function(n){return '<span class="ec-delta '+(n>0?'up':n<0?'dn':'')+'">'+(n>0?'+':n<0?'−':'±')+Math.abs(n)+'</span>'};
/* Phiên bản đã tải về máy khi ngoại tuyến: bản cũ nhất chưa có */
EC.cached=function(v){return !EC.offline()||v.idx>=2};

/* ---------- Khối văn bản ---------- */
EC.parse=function(lines){return lines.map(function(s){
  if(/^# /.test(s))return{t:'h1',x:s.slice(2)};if(/^## /.test(s))return{t:'h2',x:s.slice(3)};if(/^- /.test(s))return{t:'li',x:s.slice(2)};
  if(/^\[ \] /.test(s))return{t:'cl',x:s.slice(4),d:0};if(/^\[x\] /.test(s))return{t:'cl',x:s.slice(4),d:1};return{t:'p',x:s}})};
function markText(x,threads){
  var hits=[];(threads||[]).forEach(function(th){var i=x.indexOf(th.anchor);if(i>=0&&th.anchor)hits.push({i:i,l:th.anchor.length,th:th})});
  hits.sort(function(a,b){return a.i-b.i});var out='',pos=0;
  hits.forEach(function(h){if(h.i<pos)return;out+=esc(x.slice(pos,h.i))+'<mark class="cm'+(h.th.status==='resolved'?' resolved':'')+'" data-th="'+h.th.id+'" tabindex="0" role="button">'+esc(x.substr(h.i,h.l))+'</mark>';pos=h.i+h.l});
  return out+esc(x.slice(pos));
}
var CHK=function(on){return '<span class="check-hit" contenteditable="false"><span class="check'+(on?' on':'')+'" data-lock role="checkbox" aria-checked="'+(on?'true':'false')+'">'+TCN.icon('check','sm')+'</span></span>'};
EC.blocksHTML=function(lines,o){
  o=o||{};var bl=EC.parse(lines),h='',inUl=false;
  bl.forEach(function(b){
    if(b.t!=='li'&&inUl){h+='</ul>';inUl=false}
    var x=markText(b.x,o.threads);
    if(b.t==='h1')h+='<h1>'+x+'</h1>';
    else if(b.t==='h2')h+='<h2>'+x+'</h2>';
    else if(b.t==='li'){if(!inUl){h+='<ul>';inUl=true}h+='<li>'+x+'</li>'}
    else if(b.t==='cl')h+='<div class="cl'+(b.d?' done':'')+'">'+CHK(b.d)+'<span class="tx">'+x+'</span></div>';
    else h+='<p>'+x+'</p>';
  });
  if(inUl)h+='</ul>';return h;
};
EC.noteStatic=function(lines,threads){return '<div class="ec-paper"><div class="editor ec-doc ro">'+EC.blocksHTML(lines||EC.CUR,{threads:threads||EC.threads()})+'</div></div>'};

/* ---------- Diff theo dòng + theo từ ---------- */
function lcsOps(a,b,eq){
  var n=a.length,m=b.length,dp=[],i,j;for(i=0;i<=n;i++){dp.push(new Array(m+1).fill(0))}
  for(i=n-1;i>=0;i--)for(j=m-1;j>=0;j--)dp[i][j]=eq(a[i],b[j])?dp[i+1][j+1]+1:Math.max(dp[i+1][j],dp[i][j+1]);
  var ops=[];i=0;j=0;
  while(i<n&&j<m){if(eq(a[i],b[j])){ops.push({k:'same',a:a[i],b:b[j]});i++;j++}else if(dp[i+1][j]>=dp[i][j+1]){ops.push({k:'del',a:a[i]});i++}else{ops.push({k:'add',b:b[j]});j++}}
  while(i<n)ops.push({k:'del',a:a[i++]});while(j<m)ops.push({k:'add',b:b[j++]});return ops;
}
EC.lcsOps=lcsOps;
EC.addedTokens=function(a,b){var ta=a.split(/(\s+)/).filter(Boolean),tb=b.split(/(\s+)/).filter(Boolean),f=[];lcsOps(ta,tb,function(x,y){return x===y}).forEach(function(o){if(o.k==='same')f.push(0);else if(o.k==='add')f.push(1)});return{tokens:tb,flags:f}};
function strip(s){return s.replace(/^(# |## |- |\[ \] |\[x\] )/,'')}
EC.wordDiff=function(a,b){
  var ta=a.split(/(\s+)/).filter(Boolean),tb=b.split(/(\s+)/).filter(Boolean);
  var ops=lcsOps(ta,tb,function(x,y){return x===y});
  function runs(kind,pick){var out='',buf='',cur='';ops.forEach(function(o){var t=o.k==='same'?'same':(o.k===kind?kind:'');if(!t)return;var x=pick(o);if(t!==cur){flush();cur=t}buf+=x});function flush(){if(!buf)return;out+=cur==='same'?esc(buf):'<span class="diff-'+(cur==='del'?'del':'add')+'">'+esc(buf)+'</span>';buf=''}flush();return out}
  return {left:runs('del',function(o){return o.a}),right:runs('add',function(o){return o.b})};
};
/* Trả về danh sách {k:'same'|'add'|'del'|'mod', a,b} theo dòng; del+add liền nhau ghép thành 'mod' */
EC.diff=function(A,B){
  var ops=lcsOps(A,B,function(x,y){return x===y}),out=[],i=0;
  while(i<ops.length){
    if(ops[i].k==='same'){out.push(ops[i]);i++;continue}
    var dels=[],adds=[];while(i<ops.length&&ops[i].k!=='same'){(ops[i].k==='del'?dels:adds).push(ops[i]);i++}
    var n=Math.min(dels.length,adds.length),k;
    for(k=0;k<n;k++)out.push({k:'mod',a:dels[k].a,b:adds[k].b});
    for(k=n;k<dels.length;k++)out.push(dels[k]);for(k=n;k<adds.length;k++)out.push(adds[k]);
  }
  return out;
};
EC.lineHTML=function(cls,g,x,t,extra){return '<div class="ec-dl '+cls+(t?' '+t:'')+(extra?' '+extra:'')+'"><span class="g" aria-hidden="true">'+g+'</span><span class="x">'+x+'</span></div>'};
EC.lineType=function(s){return /^# /.test(s)?'h1':/^## /.test(s)?'h2':''};
EC.linePrefix=function(s){return /^\[x\] /.test(s)?'☑ ':/^\[ \] /.test(s)?'☐ ':/^- /.test(s)?'• ':''};
EC.plain=function(s){return EC.linePrefix(s)+esc(strip(s))};
EC.diffSummary=function(ops){var a=0,d=0,m=0;ops.forEach(function(o){if(o.k==='add')a++;else if(o.k==='del')d++;else if(o.k==='mod')m++});return{add:a,del:d,mod:m,total:a+d+m}};

/* ---------- Bình luận (dữ liệu + lưu) ---------- */
function tm(vi,en,ja){return{vi:vi,en:en,ja:ja}}
var BASE_TH=[
 {id:'th1',anchor:'Mục tiêu: ra bản beta trước 15/12',status:'open',msgs:[
   {id:'m1',by:'u4',tm:tm('10 phút trước','10 min ago','10分前'),x:'Mục tiêu này có kịp không? Mình nghĩ nên dời ngày beta.'},
   {id:'m2',by:'u2',tm:tm('6 phút trước','6 min ago','6分前'),x:'Để Linh kiểm tra với dev rồi trả lời nhé.'}]},
 {id:'th2',anchor:'Giao diện tiếng Nhật',status:'resolved',by:'u1',at:tm('Hôm qua 18:05','Yesterday 18:05','昨日 18:05'),msgs:[
   {id:'m3',by:'u3',tm:tm('Hôm qua 17:52','Yesterday 17:52','昨日 17:52'),x:'@Quân Phạm 日本語のUI文言を確認してください。'},
   {id:'m4',by:'u1',tm:tm('Hôm qua 18:04','Yesterday 18:04','昨日 18:04'),x:'確認しました。ありがとうございます！'}]},
 {id:'th3',anchor:'Gửi báo giá cho Kuma',status:'open',msgs:[
   {id:'m5',by:'u6',tm:tm('1 giờ trước','1 h ago','1時間前'),x:'Báo giá bản có phí hay chỉ bản beta thôi nhỉ?'},
   {id:'m6',by:'u1',tm:tm('50 phút trước','50 min ago','50分前'),x:'Chỉ bản beta thôi, chưa tính phí. @Hà Lê xác nhận giúp mình nhé.'}]},
 {id:'th4',anchor:'Retro cuối quý',status:'open',msgs:[
   {id:'m7',by:'u3',tm:tm('2 giờ trước','2 h ago','2時間前'),x:'金曜は在宅の人がいるので、Meetのリンクも用意しましょう。'},
   {id:'m8',by:'u2',tm:tm('1 giờ trước','1 h ago','1時間前'),x:'Ok, Linh sẽ tạo link Meet và gắn vào sự kiện.'},
   {id:'m9',by:'u3',tm:tm('40 phút trước','40 min ago','40分前'),x:'ありがとう！助かります。'}]},
 {id:'th5',anchor:'Ngân sách marketing: 20 triệu',status:'open',msgs:[
   {id:'m10',by:'u4',tm:tm('Hôm qua 10:20','Yesterday 10:20','昨日 10:20'),x:'Con số này lấy từ đâu vậy? Mình cần đối chiếu với bảng ngân sách.'}]},
 {id:'th6',anchor:'Chốt phạm vi bản 1.0',status:'open',msgs:[
   {id:'m11',by:'u6',tm:tm('Hôm qua 14:00','Yesterday 14:00','昨日 14:00'),x:'',deleted:true},
   {id:'m12',by:'u2',tm:tm('Hôm qua 14:30','Yesterday 14:30','昨日 14:30'),x:'Mình đã chốt: bản 1.0 chỉ gồm lịch, ghi chú và chia sẻ.'},
   {id:'m13',by:'u1',tm:tm('Hôm qua 15:10','Yesterday 15:10','昨日 15:10'),x:'Đồng ý. Phần đính kèm để bản sau.'}]}
];
var TH_KEY='ec-th4';
EC.baseThreads=function(){return JSON.parse(JSON.stringify(BASE_TH))};
EC.threads=function(){var s=EC.ls.get(TH_KEY,null);return(s&&s.length)?s:EC.baseThreads()};
EC.saveThreads=function(a){EC.ls.set(TH_KEY,a)};
EC.resetThreads=function(){EC.ls.del(TH_KEY)};
EC.thread=function(id){return EC.threads().filter(function(t){return t.id===id})[0]};
EC.isOrphan=function(th,lines){return (lines||EC.CUR).join('\n').indexOf(th.anchor)<0};
EC.lastMsg=function(th){var m=th.msgs.filter(function(x){return !x.deleted});return m[m.length-1]||th.msgs[th.msgs.length-1]};
EC.firstMsg=function(th){return th.msgs.filter(function(x){return !x.deleted})[0]||th.msgs[0]};
EC.mentionsMe=function(th){return th.msgs.some(function(m){return !m.deleted&&m.x.indexOf('@'+TCN.user(EC.me).name)>=0})};
EC.canResolve=function(th){return TCN.can('editor')||(P.role==='commenter'&&th.msgs.some(function(m){return m.by===EC.me&&!m.deleted}))};
EC.canComment=function(){return TCN.can('commenter')};
EC.rich=function(x){
  var h=esc(x);TCN.data.users.slice().sort(function(a,b){return b.name.length-a.name.length}).forEach(function(u){
    var re=new RegExp('@'+u.name.replace(/[.*+?^${}()|[\]\\]/g,'\\$&'),'g');h=h.replace(re,'<span class="ec-mention'+(u.id===EC.me?' me':'')+'">@'+esc(u.name)+'</span>')});
  return h;
};
EC.threadCount=function(){var a=EC.threads(),o=0,r=0;a.forEach(function(t){t.status==='open'?o++:r++});return{open:o,res:r}};

/* ---------- Mention + ô soạn bình luận ---------- */
var ALIAS={u3:'tanaka yuko',u5:'sato ken'};
function norm(s){return String(s).toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g,'').replace(/đ/g,'d')}
EC.members=function(q){
  q=q||'';var n=norm(q);
  return TCN.data.users.filter(function(u){return u.id!==EC.me}).filter(function(u){return !q||norm(u.name).indexOf(n)>=0||(ALIAS[u.id]||'').indexOf(n)>=0||u.name.indexOf(q)>=0});
};
EC.hl=function(name,q){if(!q)return esc(name);var n=norm(name),i=n.indexOf(norm(q));if(i<0||n.length!==name.length)return esc(name);return esc(name.slice(0,i))+'<mark>'+esc(name.substr(i,q.length))+'</mark>'+esc(name.slice(i+q.length))};
EC.composer=function(host,o){
  o=o||{};
  host.innerHTML='<div class="ec-comp"><div class="ec-pop" hidden></div><div class="ec-cin" contenteditable="true" role="textbox" aria-multiline="true" data-ph=""></div>'+
   '<button type="button" class="icon-btn ec-at" aria-label="@">'+TCN.icon('at')+'</button><button type="button" class="btn primary ec-send">'+EC.ic('arrow_up')+'<span></span></button></div><div class="ec-hint-err" hidden></div>';
  var box=$('.ec-comp',host),inp=$('.ec-cin',host),pop=$('.ec-pop',host),err=$('.ec-hint-err',host),sendB=$('.ec-send',host),atB=$('.ec-at',host),sel=0,items=[],tok=null;
  inp.setAttribute('data-ph',TCN.t(o.ph||{vi:'Viết bình luận… gõ @ để nhắc đến ai đó',en:'Write a comment… type @ to mention someone',ja:'コメントを書く… @でメンション'}));
  $('span',sendB).textContent=TCN.t(o.send||{vi:'Gửi',en:'Send',ja:'送信'});
  atB.setAttribute('aria-label',T('Nhắc đến ai đó','Mention someone','メンション'));
  function value(){var t='',ids=[];(function walk(n){n.childNodes.forEach(function(c){if(c.nodeType===3)t+=c.nodeValue;else if(c.classList&&c.classList.contains('ec-mention')){t+=c.textContent;ids.push(c.getAttribute('data-u'))}else if(c.nodeName==='BR')t+='\n';else walk(c)})})(inp);return{text:t.replace(/ /g,' ').trim(),mentions:ids}}
  function token(){var s=getSelection();if(!s.rangeCount||!inp.contains(s.anchorNode))return null;var r=s.getRangeAt(0),n=r.startContainer;if(n.nodeType!==3)return null;var txt=n.nodeValue.slice(0,r.startOffset),m=/(^|\s| )@([^\s@]{0,24})$/.exec(txt);return m?{node:n,off:r.startOffset,q:m[2]}:null}
  function draw(){
    if(!tok){pop.hidden=true;return}
    items=EC.members(tok.q);sel=Math.min(sel,Math.max(0,items.length-1));
    var h='<div class="ec-ph">'+T('Thành viên xem được ghi chú này','Members who can view this note','このノートを閲覧できるメンバー')+(EC.offline()?' · '+T('đã tải','cached','取得済み'):'')+'</div>';
    if(!items.length)h+='<div class="ec-pe">'+T('Không có thành viên nào khớp «'+esc(tok.q)+'». Người chưa được xem ghi chú này sẽ không hiện trong danh sách.','No member matches “'+esc(tok.q)+'”. People who can’t view this note won’t appear here.','「'+esc(tok.q)+'」に一致するメンバーはいません。このノートを閲覧できない人は表示されません。')+'</div>';
    items.forEach(function(u,i){h+='<button type="button" class="ec-pi'+(i===sel?' on':'')+'" data-u="'+u.id+'">'+TCN.avatar(u,'sm')+'<span class="grow"><span class="bold">'+EC.hl(u.name,tok.q)+'</span><br><span class="t-xs muted">'+EC.roleName(u.role)+'</span></span></button>'});
    pop.innerHTML=h;pop.hidden=false;
  }
  function pick(id){
    if(!tok)return;var u=TCN.user(id),n=tok.node,full=n.nodeValue,start=tok.off-tok.q.length-1;
    var before=document.createTextNode(full.slice(0,start)),after=document.createTextNode(' '+full.slice(tok.off));
    var chip=document.createElement('span');chip.className='ec-mention'+(u.id===EC.me?' me':'');chip.contentEditable='false';chip.setAttribute('data-u',u.id);chip.textContent='@'+u.name;
    var par=n.parentNode;par.insertBefore(before,n);par.insertBefore(chip,n);par.insertBefore(after,n);par.removeChild(n);
    var r=document.createRange();r.setStart(after,1);r.collapse(true);var s=getSelection();s.removeAllRanges();s.addRange(r);
    tok=null;pop.hidden=true;inp.focus();sync();if(o.onMention)o.onMention(u);
  }
  function sync(){if(o.onInput)o.onInput(value());if(o.draftKey)EC.ls.set('ec-draft-'+o.draftKey,inp.innerHTML);err.hidden=true}
  inp.addEventListener('input',function(){tok=token();sel=0;draw();sync()});
  inp.addEventListener('keyup',function(e){if(['ArrowDown','ArrowUp','Enter','Escape'].indexOf(e.key)>=0)return;tok=token();draw()});
  inp.addEventListener('keydown',function(e){
    if(!pop.hidden&&items.length){if(e.key==='ArrowDown'){e.preventDefault();sel=(sel+1)%items.length;draw();return}if(e.key==='ArrowUp'){e.preventDefault();sel=(sel-1+items.length)%items.length;draw();return}if(e.key==='Enter'||e.key==='Tab'){e.preventDefault();pick(items[sel].id);return}}
    if(e.key==='Escape'&&!pop.hidden){pop.hidden=true;tok=null}
    if(e.key==='Enter'&&(e.metaKey||e.ctrlKey)){e.preventDefault();send()}
  });
  pop.addEventListener('pointerdown',function(e){e.preventDefault()});
  pop.addEventListener('click',function(e){var b=e.target.closest('.ec-pi');if(b)pick(b.getAttribute('data-u'))});
  atB.addEventListener('pointerdown',function(e){e.preventDefault()});
  atB.addEventListener('click',function(){inp.focus();var s=getSelection(),r;if(!s.rangeCount||!inp.contains(s.anchorNode)){r=document.createRange();r.selectNodeContents(inp);r.collapse(false);s.removeAllRanges();s.addRange(r)}document.execCommand('insertText',false,'@');tok=token();sel=0;draw();sync()});
  function send(){
    var v=value();
    if(!v.text){EC.shake(box);err.textContent=T('Nhập nội dung trước khi gửi','Write something before sending','内容を入力してから送信してください');err.hidden=false;inp.focus();return}
    if(o.onSend)o.onSend(v);api.clear();
  }
  sendB.addEventListener('click',send);
  var api={el:inp,box:box,focus:function(){inp.focus()},value:value,send:send,
    clear:function(){inp.innerHTML='';tok=null;pop.hidden=true;err.hidden=true;if(o.draftKey)EC.ls.del('ec-draft-'+o.draftKey)},
    setHTML:function(h){inp.innerHTML=h},
    typeText:function(s,ms,cb){inp.focus();var i=0;(function step(){if(i<s.length){document.execCommand('insertText',false,s.charAt(i++));tok=token();sel=0;draw();setTimeout(step,ms||70)}else if(cb)cb()})()},
    openPop:function(q){tok={node:inp.firstChild,off:0,q:q||''};draw()},pick:pick};
  if(o.draftKey){var d=EC.ls.get('ec-draft-'+o.draftKey,'');if(d){inp.innerHTML=d;api.restored=true}}
  return api;
};

/* ---------- Luồng bình luận: hiển thị + thao tác ---------- */
EC.threadView=function(host,id,o){
  o=o||{};var st={menu:null,del:null,edit:null,shut:false,comp:null};
  function all(){return EC.threads()}
  function get(){return all().filter(function(t){return t.id===id})[0]}
  function put(th){EC.saveThreads(all().map(function(t){return t.id===th.id?th:t}))}
  function tmL(m){return m.pending?'':TCN.t(m.tm)}
  function msg(m,th){
    if(m.deleted)return '<div class="ec-msg gone"><span class="ec-gone-ic">'+EC.ic('trash')+'</span><span class="muted t-sm">'+T('Bình luận đã xóa','Comment deleted','コメントは削除されました')+'</span></div>';
    var u=TCN.user(m.by),mine=m.by===EC.me,own=mine&&TCN.can('commenter'),canDel=own||TCN.can('admin'),h='';
    h+='<div class="ec-msg'+(m.fresh?' new':'')+'" data-m="'+m.id+'">'+TCN.avatar(u,'sm')+'<div class="ec-mb"><div class="ec-mh"><span class="bold">'+esc(u.name)+(mine?' <span class="muted t-xs">('+T('bạn','you','あなた')+')</span>':'')+'</span><span class="t-xs muted">'+tmL(m)+'</span>';
    if(m.edited)h+='<span class="t-xs muted">· '+T('đã sửa','edited','編集済み')+'</span>';
    if(m.pending)h+='<span class="ec-pend">'+EC.ic('clock')+T('Đang chờ gửi — sẽ gửi khi có mạng','Waiting to send — will send when online','送信待ち — 接続後に送信')+'</span>';
    if(canDel&&!th.locked)h+='<button type="button" class="icon-btn mbtn" data-act="menu" data-m="'+m.id+'" aria-label="'+T('Tùy chọn bình luận','Comment options','コメントのオプション')+'">'+EC.ic('more_v')+'</button>';
    h+='</div>';
    if(st.edit===m.id)h+='<textarea class="ec-edit" id="ecEd">'+esc(m.x)+'</textarea><div class="ec-acts"><button type="button" class="btn primary sm" data-act="saveedit">'+T('Lưu','Save','保存')+'</button><button type="button" class="btn text" data-act="canceledit">'+T('Hủy','Cancel','キャンセル')+'</button></div>';
    else h+='<div class="ec-mt">'+EC.rich(m.x)+'</div>';
    if(st.menu===m.id&&st.edit!==m.id){
      if(st.del===m.id)h+='<div class="ec-acts"><span class="t-sm bold">'+T('Xóa bình luận này?','Delete this comment?','このコメントを削除しますか？')+'</span><button type="button" class="btn text" data-act="delno">'+T('Hủy','Cancel','キャンセル')+'</button><button type="button" class="btn danger-soft sm" data-act="delyes">'+T('Xóa','Delete','削除')+'</button></div>';
      else h+='<div class="ec-acts">'+(own?'<button type="button" class="btn tonal sm" data-act="edit">'+EC.ic('edit')+T('Sửa','Edit','編集')+'</button>':'')+'<button type="button" class="btn danger-soft sm" data-act="del">'+EC.ic('trash')+T('Xóa','Delete','削除')+'</button>'+(!own?'<span class="t-xs muted">'+T('Quản trị viên xóa bình luận của người khác','Admins can delete others’ comments','管理者は他の人のコメントを削除できます')+'</span>':'')+'</div>';
    }
    return h+'</div></div>';
  }
  function render(){
    var th=get();if(!th){host.innerHTML='';return}
    var orph=EC.isOrphan(th,o.lines),res=th.status==='resolved',h='<div class="ec-th'+(res?' is-resolved':'')+'" data-th="'+th.id+'">';
    h+='<button type="button" class="ec-quote'+(orph?' orph':'')+'" data-act="jump"><span class="qb"></span><span class="grow"><span class="t-xs muted bold">'+(orph?T('Đoạn đã bị xóa','Paragraph was deleted','削除された段落'):T('Đoạn được bình luận','Commented paragraph','コメントされた段落'))+'</span><q>'+esc(th.anchor)+'</q></span>'+(orph?'':EC.ic('chevron_r'))+'</button>';
    if(res){
      var by=TCN.user(th.by||EC.me);
      h+='<div class="ec-resolved">'+EC.ic('check')+'<span class="grow">'+T('Đã xử lý bởi '+esc(by.name)+' · '+TCN.t(th.at||tm('vừa xong','just now','たった今')),'Resolved by '+esc(by.name)+' · '+TCN.t(th.at||tm('vừa xong','just now','たった今')),esc(by.name)+'さんが解決済み · '+TCN.t(th.at||tm('vừa xong','just now','たった今')))+'</span>'+(st.shut?'<button type="button" data-act="unshut">'+T('Xem lại','Show','表示')+'</button>':'')+'</div>';
    }else h+='<div class="ec-st"><span class="badge warn">'+EC.ic('flag')+T('Đang mở','Open','未解決')+'</span><span class="t-xs muted">'+T(th.msgs.filter(function(m){return !m.deleted}).length+' bình luận',th.msgs.filter(function(m){return !m.deleted}).length+' comments',th.msgs.filter(function(m){return !m.deleted}).length+'件のコメント')+'</span></div>';
    h+='<div class="ec-msgs'+(st.shut?' shut':'')+'"><div>'+th.msgs.map(function(m){return msg(m,th)}).join('')+'</div></div>';
    if(!st.shut){
      if(EC.canResolve(th)){
        h+='<div class="ec-acts">'+(res?'<button type="button" class="btn outline" data-act="reopen">'+EC.ic('refresh')+T('Mở lại luồng','Reopen thread','スレッドを再開')+'</button>':'<button type="button" class="btn tonal" data-act="resolve">'+EC.ic('check')+T('Đánh dấu đã xử lý','Mark as resolved','解決済みにする')+'</button>')+'</div>';
      }else if(TCN.can('commenter')&&!res)h+='<div class="ec-ro">'+EC.ic('info')+'<span>'+T('Bạn chỉ đánh dấu đã xử lý được luồng do chính bạn viết.','You can only resolve threads you’ve written in.','解決できるのは、自分が書き込んだスレッドだけです。')+'</span></div>';
      if(EC.canComment())h+='<div id="ecRep"></div>';
      else h+='<div class="ec-ro">'+EC.ic('lock')+'<span>'+T('Bạn chỉ có quyền xem nên không trả lời, không đánh dấu đã xử lý được.','You have view-only access, so you can’t reply or resolve.','閲覧のみの権限のため、返信や解決はできません。')+'</span></div>';
    }
    h+='</div>';
    host.innerHTML=h;TCN.icons(host);
    var rh=$('#ecRep',host);if(rh){st.comp=EC.composer(rh,{ph:{vi:res?'Trả lời sẽ mở lại luồng này…':'Trả lời…',en:res?'Replying reopens this thread…':'Reply…',ja:res?'返信するとスレッドが再開されます…':'返信…'},draftKey:'r-'+id,onSend:reply});if(st.comp.restored)TCN.toast({vi:'Đã khôi phục bản nháp của bạn',en:'Your draft was restored',ja:'下書きを復元しました'})}
    var ed=$('#ecEd',host);if(ed)ed.focus();
  }
  function reply(v){
    var th=get(),was=th.status;
    th.msgs.push({id:'m'+Date.now(),by:EC.me,tm:tm('vừa xong','just now','たった今'),x:v.text,fresh:1,pending:EC.offline()});
    if(was==='resolved'){th.status='open';delete th.by;delete th.at;st.shut=false;TCN.toast({vi:'Luồng đã được mở lại vì có trả lời mới',en:'Thread reopened by your reply',ja:'返信によりスレッドが再開されました'})}
    else if(EC.offline())TCN.toast({vi:'Đã lưu trên máy — sẽ gửi khi có mạng',en:'Saved on device — will send when online',ja:'端末に保存しました。接続後に送信します'});
    put(th);render();notify('reply',th);
    var l=$('.ec-msg.new:last-of-type',host);if(l&&l.scrollIntoView)l.scrollIntoView({block:'nearest',behavior:'smooth'});
    th.msgs.forEach(function(m){delete m.fresh});put(th);
  }
  function notify(t,th){if(o.onChange)o.onChange(t,th)}
  function snap(){return JSON.stringify(all())}
  function undoTo(s,type){EC.saveThreads(JSON.parse(s));st.shut=false;render();notify(type)}
  host.addEventListener('click',function(e){
    var b=e.target.closest('[data-act]');if(!b||!host.contains(b))return;var a=b.getAttribute('data-act'),th=get(),mid=b.getAttribute('data-m');
    if(a==='jump'){if(o.onJump)o.onJump(th);return}
    if(a==='menu'){st.menu=st.menu===mid?null:mid;st.del=null;render();return}
    if(a==='edit'){st.edit=st.menu;render();return}
    if(a==='canceledit'){st.edit=null;render();return}
    if(a==='saveedit'){var ed=$('#ecEd',host);if(!ed.value.trim()){ed.focus();return}var m=th.msgs.filter(function(x){return x.id===st.edit})[0];m.x=ed.value.trim();m.edited=1;put(th);st.edit=null;st.menu=null;render();TCN.toast({vi:'Đã lưu chỉnh sửa',en:'Edit saved',ja:'編集を保存しました'});notify('edit',th);return}
    if(a==='del'){st.del=st.menu;render();return}
    if(a==='delno'){st.del=null;render();return}
    if(a==='delyes'){
      var s0=snap(),m2=th.msgs.filter(function(x){return x.id===st.del})[0],others=th.msgs.filter(function(x){return !x.deleted&&x!==m2});
      if(!others.length){EC.saveThreads(all().filter(function(t){return t.id!==th.id}));st.del=st.menu=null;host.innerHTML='';TCN.toast({vi:'Đã xóa luồng bình luận',en:'Thread deleted',ja:'スレッドを削除しました'},{act:{vi:'Hoàn tác',en:'Undo',ja:'元に戻す'},fn:function(){undoTo(s0,'undo')}});notify('delthread',th);return}
      m2.deleted=1;m2.x='';put(th);st.del=st.menu=null;render();
      TCN.toast({vi:'Đã xóa bình luận',en:'Comment deleted',ja:'コメントを削除しました'},{act:{vi:'Hoàn tác',en:'Undo',ja:'元に戻す'},fn:function(){undoTo(s0,'undo')}});notify('del',th);return;
    }
    if(a==='resolve'){
      var s1=snap();th.status='resolved';th.by=EC.me;th.at=tm('vừa xong','just now','たった今');put(th);st.shut=true;render();
      TCN.toast({vi:'Đã đánh dấu đã xử lý — luồng thu gọn khỏi danh sách đang mở',en:'Marked as resolved — collapsed from the open list',ja:'解決済みにしました。未解決の一覧から折りたたまれます'},{act:{vi:'Hoàn tác',en:'Undo',ja:'元に戻す'},fn:function(){undoTo(s1,'undo')},ms:4200});
      setTimeout(function(){notify('resolve',th)},o.delay==null?650:o.delay);return;
    }
    if(a==='reopen'){var s2=snap();th.status='open';delete th.by;delete th.at;put(th);st.shut=false;render();TCN.toast({vi:'Đã mở lại luồng',en:'Thread reopened',ja:'スレッドを再開しました'},{act:{vi:'Hoàn tác',en:'Undo',ja:'元に戻す'},fn:function(){undoTo(s2,'undo')}});notify('reopen',th);return}
    if(a==='unshut'){st.shut=false;render();return}
  });
  render();
  return {render:render,get:get,setShut:function(v){st.shut=v;render()}};
};

/* ---------- Danh sách luồng (dùng ở CMT-LIST và khung bên của editor) ---------- */
EC.commentPanel=function(host,o){
  o=o||{};var tab=o.tab||'open',openId=o.open||null,flt='all',views={};
  function lines(){return o.lines?o.lines():EC.CUR}
  function list(){
    return EC.threads().filter(function(t){return (tab==='open')===(t.status==='open')}).filter(function(t){
      if(flt==='mine')return t.msgs.some(function(m){return m.by===EC.me&&!m.deleted});
      if(flt==='me')return EC.mentionsMe(t);if(flt==='orph')return EC.isOrphan(t,lines());return true});
  }
  function card(th){
    var f=EC.firstMsg(th),l=EC.lastMsg(th),orph=EC.isOrphan(th,lines()),cnt=th.msgs.filter(function(m){return !m.deleted}).length,u=TCN.user(f.by),isOpen=openId===th.id;
    var parts={};th.msgs.forEach(function(m){if(!m.deleted)parts[m.by]=1});
    return '<div class="ec-card'+(isOpen?' open':'')+'" data-th="'+th.id+'"><button type="button" class="ec-ch'+(th.status==='resolved'?' resolved':'')+(orph?' orph':'')+'" data-tog="'+th.id+'" aria-expanded="'+isOpen+'"><span class="qbar"></span><span class="grow"><span class="qt">'+(orph?EC.ic('alert')+' '+T('Đoạn đã xóa: ','Deleted paragraph: ','削除された段落：'):'“')+esc(th.anchor)+(orph?'':'”')+'</span>'+
      '<span class="row" style="gap:var(--s2);margin-top:4px;align-items:flex-start">'+TCN.avatar(u,'xs')+'<span class="clamp2 t-sm" style="flex:1;min-width:0">'+(f.x?EC.rich(f.x):'<span class="muted">'+T('Bình luận đã xóa','Comment deleted','削除されたコメント')+'</span>')+'</span></span>'+
      '<span class="row wrap" style="gap:var(--s2);margin-top:6px"><span class="avatar-stack">'+Object.keys(parts).slice(0,4).map(function(i){return EC.av(i,'xs')}).join('')+'</span><span class="t-xs muted">'+T(cnt+' bình luận',cnt+' comments',cnt+'件')+' · '+TCN.t(l.tm)+'</span>'+
      (th.status==='resolved'?'<span class="badge success">'+EC.ic('check')+T('Đã xử lý','Resolved','解決済み')+'</span>':'')+(orph?'<span class="badge danger">'+T('Mất neo','Detached','アンカーなし')+'</span>':'')+(EC.mentionsMe(th)?'<span class="badge warn">@ '+T('nhắc bạn','mentions you','あなた宛')+'</span>':'')+(l.pending?'<span class="ec-pend">'+EC.ic('clock')+T('Chờ gửi','Pending','送信待ち')+'</span>':'')+'</span></span>'+EC.ic(isOpen?'chevron_u':'chevron_d')+'</button>'+(isOpen?'<div class="ec-cb" id="ecTh-'+th.id+'"></div>':'')+'</div>';
  }
  function render(){
    var c=EC.threadCount(),ls=list();
    var h='<div class="segmented" id="ecTabs"><button type="button" class="'+(tab==='open'?'on':'')+'" data-tab="open">'+T('Đang mở','Open','未解決')+' · '+c.open+'</button><button type="button" class="'+(tab==='res'?'on':'')+'" data-tab="res">'+EC.ic('check')+T('Đã xử lý','Resolved','解決済み')+' · '+c.res+'</button></div>';
    h+='<div class="scroll-x" style="padding:var(--s3) 0 var(--s1)">'+[['all',T('Tất cả','All','すべて')],['mine',T('Tôi đã viết','Mine','自分のコメント')],['me',T('@ Nhắc tôi','@ Mentions me','自分宛て')],['orph',T('Mất neo','Detached','アンカーなし')]].map(function(x){return '<button type="button" class="chip tap'+(flt===x[0]?' sel':'')+'" data-flt="'+x[0]+'">'+x[1]+'</button>'}).join('')+'</div>';
    if(!ls.length){
      h+='<div class="empty" style="padding:var(--s8) var(--s4)"><div class="art">'+TCN.icon(tab==='open'?'comment':'check','lg')+'</div><h3>'+(c.open+c.res===0?T('Chưa có bình luận','No comments yet','コメントはまだありません'):tab==='open'?T('Không còn việc đang mở','Nothing open','未解決はありません'):T('Chưa có luồng đã xử lý','Nothing resolved yet','解決済みはまだありません'))+'</h3><p class="t-sm">'+(c.open+c.res===0?T('Chọn một đoạn chữ rồi chạm Bình luận.','Select some text, then tap Comment.','テキストを選んで「コメント」をタップします。'):tab==='open'&&flt==='all'?T('Mọi luồng đã được xử lý. Xem ở thẻ “Đã xử lý”.','Every thread is resolved. See the “Resolved” tab.','すべて解決済みです。「解決済み」タブをご覧ください。'):T('Thử bỏ bộ lọc.','Try clearing the filter.','フィルターを解除してみてください。'))+'</p></div>';
    }else h+='<div class="ec-list" style="margin-top:var(--s2)">'+ls.map(card).join('')+'</div>';
    host.innerHTML=h;TCN.icons(host);
    if(openId){var hh=$('#ecTh-'+openId,host);if(hh)views[openId]=EC.threadView(hh,openId,{lines:lines(),onJump:function(th){if(o.onJump)o.onJump(th)},onChange:function(t,th){if(t==='resolve'||t==='reopen'||t==='delthread'||t==='undo'){openId=null;slideOut(th&&th.id,function(){render();if(o.onChange)o.onChange(t,th)})}else{if(o.onChange)o.onChange(t,th);}}})}
  }
  function slideOut(id,cb){var el=id&&$('.ec-card[data-th="'+id+'"]',host);if(el&&P.motion!=='1'){el.classList.add('out');setTimeout(cb,360)}else cb()}
  host.addEventListener('click',function(e){
    var t=e.target.closest('[data-tog]');
    if(t){var id=t.getAttribute('data-tog');openId=openId===id?null:id;render();if(openId&&o.onOpen)o.onOpen(EC.thread(openId));var el=$('.ec-card[data-th="'+id+'"]',host);if(el&&openId&&el.scrollIntoView)el.scrollIntoView({block:'nearest',behavior:'smooth'});return}
    var tb=e.target.closest('[data-tab]');if(tb){tab=tb.getAttribute('data-tab');openId=null;render();return}
    var f=e.target.closest('[data-flt]');if(f){flt=f.getAttribute('data-flt');openId=null;render()}
  });
  render();
  return {render:render,open:function(id){var th=EC.thread(id);if(!th)return;tab=th.status==='open'?'open':'res';flt='all';openId=id;render()},tab:function(){return tab}};
};

/* ---------- Người đang xem ---------- */
EC.VIEWERS=[{id:'u2',st:'typing'},{id:'u3',st:'typing'},{id:'u6',st:'view'},{id:'u4',st:'view'}];
EC.stateLabel=function(s){return s==='typing'?T('Đang gõ','Typing','入力中'):s==='edit'?T('Đang sửa','Editing','編集中'):T('Đang xem','Viewing','閲覧中')};
EC.presenceRows=function(list,o){
  o=o||{};
  return list.map(function(v){var u=TCN.user(v.id);return '<button type="button" class="list-item ec-prow" data-u="'+v.id+'" style="min-height:64px"><span class="avatar" style="background:'+u.color+'">'+u.short+'<span class="dot" style="background:'+(v.st==='view'?'var(--ink-3)':'var(--success)')+'"></span></span><span class="txt"><span class="t1">'+esc(u.name)+'</span><span class="t2">'+EC.roleName(u.role)+' · '+EC.stateLabel(v.st)+(v.st==='typing'?' <span class="ec-dots"><i></i><i></i><i></i></span>':'')+'</span></span><span class="trail">'+(v.st==='typing'&&o.jump?'<span class="badge primary">'+EC.ic('arrow_r')+T('Tới con trỏ','Go to cursor','カーソルへ')+'</span>':'')+'</span></button>'}).join('');
};

/* ---------- Màn hình chỉ-là-sheet: nền ghi chú mờ + sheet tự mở; đóng → quay lại ---------- */
EC.sheetScreen=function(sheetId,fallback){
  var sh=document.getElementById(sheetId),go=false;
  function open(){TCN.open(sheetId)}
  setTimeout(open,350);
  new MutationObserver(function(){if(!sh.classList.contains('show')&&!go&&sh._was){go=true;TCN.back(fallback)}sh._was=sh.classList.contains('show')}).observe(sh,{attributes:true,attributeFilter:['class']});
  return {leave:function(){go=true}};
};

/* ---------- Bộ gõ mô phỏng: Telex / VNI / romaji→kana→kanji (dùng ở EDIT-IME) ---------- */
var TONES={a:'aáàảãạ','ă':'ăắằẳẵặ','â':'âấầẩẫậ',e:'eéèẻẽẹ','ê':'êếềểễệ',i:'iíìỉĩị',o:'oóòỏõọ','ô':'ôốồổỗộ','ơ':'ơớờởỡợ',u:'uúùủũụ','ư':'ưứừửữự',y:'yýỳỷỹỵ'};
var BASEV='aăâeêioôơuưy';
function isVowelAt(w,i){var c=w[i].c;if(BASEV.indexOf(c)<0)return false;if(c==='u'&&i>0&&w[i-1].c==='q')return false;if(c==='i'&&i>0&&w[i-1].c==='g'&&i<w.length-1&&BASEV.indexOf(w[i+1].c)>=0)return false;return true}
function composeVi(w,tone){
  var cl=[],i;for(i=0;i<w.length;i++)if(isVowelAt(w,i))cl.push(i);
  var pick=-1;
  if(tone&&cl.length){
    var mod=cl.filter(function(j){return 'ăâêôơư'.indexOf(w[j].c)>=0});
    if(mod.length)pick=mod[mod.length-1];else if(cl.length===1)pick=cl[0];
    else if(cl.length===2){var fin=cl[1]<w.length-1;pick=fin?cl[1]:(/^(oa|oe|uy)$/.test(w[cl[0]].c+w[cl[1]].c)?cl[1]:cl[0])}else pick=cl[1];
  }
  return w.map(function(x,j){var ch=x.c;if(j===pick&&TONES[ch])ch=TONES[ch].charAt(tone);return x.up?ch.toUpperCase():ch}).join('');
}
function lastVowel(w){for(var j=w.length-1;j>=0;j--)if(BASEV.indexOf(w[j].c)>=0)return j;return -1}
/* mode: 'telex' | 'vni' — trả về chuỗi tiếng Việt đã ghép từ chuỗi phím thô của MỘT từ */
EC.viWord=function(raw,mode){
  var w=[],tone=0,k;
  for(k=0;k<raw.length;k++){
    var ch=raw.charAt(k),lc=ch.toLowerCase(),up=ch!==lc,done=false,j,n=w.length,last=n?w[n-1].c:'';
    if(mode==='telex'){
      if(lc==='d'&&last==='d'){w[n-1].c='đ';done=true}
      else if((lc==='a'||lc==='e'||lc==='o')&&last===lc){w[n-1].c={a:'â',e:'ê',o:'ô'}[lc];done=true}
      else if(lc==='w'){
        j=lastVowel(w);
        if(j>0&&w[j].c==='o'&&w[j-1].c==='u'){w[j-1].c='ư';w[j].c='ơ';done=true}
        else if(j>=0&&{a:'ă',o:'ơ',u:'ư'}[w[j].c]){w[j].c={a:'ă',o:'ơ',u:'ư'}[w[j].c];done=true}
        else{w.push({c:'ư',up:up});done=true}
      }
      else if('sfrxj'.indexOf(lc)>=0&&lastVowel(w)>=0){tone='sfrxj'.indexOf(lc)+1;done=true}
      else if(lc==='z'&&lastVowel(w)>=0){tone=0;done=true}
    }else{
      if(lc==='9'){for(j=w.length-1;j>=0;j--)if(w[j].c==='d'){w[j].c='đ';done=true;break}}
      else if(lc==='6'){j=lastVowel(w);if(j>=0&&{a:'â',e:'ê',o:'ô'}[w[j].c]){w[j].c={a:'â',e:'ê',o:'ô'}[w[j].c];done=true}}
      else if(lc==='7'){j=lastVowel(w);if(j>0&&w[j].c==='o'&&w[j-1].c==='u'){w[j-1].c='ư';w[j].c='ơ';done=true}else if(j>=0&&{o:'ơ',u:'ư'}[w[j].c]){w[j].c={o:'ơ',u:'ư'}[w[j].c];done=true}}
      else if(lc==='8'){j=lastVowel(w);if(j>=0&&w[j].c==='a'){w[j].c='ă';done=true}}
      else if('12345'.indexOf(lc)>=0&&lastVowel(w)>=0){tone=parseInt(lc,10);done=true}
      else if(lc==='0'&&lastVowel(w)>=0){tone=0;done=true}
    }
    if(!done)w.push({c:lc,up:up&&k===0?true:up});
  }
  return composeVi(w,tone);
};
var KANA={a:'あ',i:'い',u:'う',e:'え',o:'お',ka:'か',ki:'き',ku:'く',ke:'け',ko:'こ',sa:'さ',shi:'し',si:'し',su:'す',se:'せ',so:'そ',ta:'た',chi:'ち',ti:'ち',tsu:'つ',tu:'つ',te:'て',to:'と',na:'な',ni:'に',nu:'ぬ',ne:'ね',no:'の',ha:'は',hi:'ひ',fu:'ふ',hu:'ふ',he:'へ',ho:'ほ',ma:'ま',mi:'み',mu:'む',me:'め',mo:'も',ya:'や',yu:'ゆ',yo:'よ',ra:'ら',ri:'り',ru:'る',re:'れ',ro:'ろ',wa:'わ',wo:'を',nn:'ん',ga:'が',gi:'ぎ',gu:'ぐ',ge:'げ',go:'ご',za:'ざ',ji:'じ',zi:'じ',zu:'ず',ze:'ぜ',zo:'ぞ',da:'だ',de:'で',do:'ど',ba:'ば',bi:'び',bu:'ぶ',be:'べ',bo:'ぼ',pa:'ぱ',pi:'ぴ',pu:'ぷ',pe:'ぺ',po:'ぽ',kya:'きゃ',kyu:'きゅ',kyo:'きょ',sha:'しゃ',shu:'しゅ',sho:'しょ',cha:'ちゃ',chu:'ちゅ',cho:'ちょ',nya:'にゃ',nyu:'にゅ',nyo:'にょ',hya:'ひゃ',hyu:'ひゅ',hyo:'ひょ',mya:'みゃ',myu:'みゅ',myo:'みょ',rya:'りゃ',ryu:'りゅ',ryo:'りょ',gya:'ぎゃ',gyu:'ぎゅ',gyo:'ぎょ',ja:'じゃ',ju:'じゅ',jo:'じょ',bya:'びゃ',byu:'びゅ',byo:'びょ',pya:'ぴゃ',pyu:'ぴゅ',pyo:'ぴょ','-':'ー'};
/* romaji → {kana, rest}: rest là phần romaji chưa thành kana (vd "n" đang chờ) */
EC.kana=function(s){
  s=s.toLowerCase();var i=0,out='';
  while(i<s.length){
    var m=null,l;for(l=3;l>=1;l--){var seg=s.substr(i,l);if(seg.length===l&&KANA[seg]){m=seg;break}}
    if(m==='nn'&&'aiueoy'.indexOf(s.charAt(i+2))>=0&&s.charAt(i+2)){out+='ん';i++;continue}
    if(m){out+=KANA[m];i+=m.length;continue}
    var c=s.charAt(i),nx=s.charAt(i+1);
    if(nx&&c===nx&&'kstcpgzdbhmr'.indexOf(c)>=0){out+='っ';i++;continue}
    if(c==='n'&&nx&&'aiueoyn'.indexOf(nx)<0){out+='ん';i++;continue}
    break;
  }
  return {kana:out,rest:s.slice(i)};
};
EC.KANJI={'かいぎ':['会議','開議','怪疑'],'ぎじろく':['議事録'],'たなか':['田中','田仲','店中'],'ゆうこ':['優子','祐子','有子'],'けいかく':['計画','経過'],'ほうこく':['報告','奉告'],'おねがいします':['お願いします'],'あした':['明日'],'きょう':['今日','強','教'],'らいしゅう':['来週'],'にほんご':['日本語','日本後'],'かんじ':['漢字','感じ','幹事'],'かんせい':['完成','感性','歓声'],'てすと':['テスト'],'ばんごう':['番号','晩御飯'],'ひょうじ':['表示','標示']};
EC.candidates=function(k){return (EC.KANJI[k]||[]).concat([k])};
/* ---------- Soạn bình luận mới gắn vào một đoạn (dùng ở EDIT-NOTE và CMT-NEW) ---------- */
EC.newComment=function(host,o){
  var anchor=o.anchor||'';
  if(!EC.canComment()){host.innerHTML='<div class="ec-ro">'+EC.ic('lock')+'<span>'+T('Bạn chỉ có quyền xem nên không có lệnh Bình luận.','You have view-only access, so there’s no Comment command.','閲覧のみの権限のため、コメントはできません。')+'</span></div>';return {setAnchor:function(){},comp:null}}
  host.innerHTML='<div class="ec-quote" id="ecNQ"><span class="qb"></span><span class="grow"><span class="t-xs muted bold">'+T('Đoạn được chọn','Selected text','選択したテキスト')+'</span><q id="ecNQt"></q></span></div><div style="height:var(--s3)"></div><div id="ecNC"></div>'+
   '<div class="ec-note-card'+(EC.offline()?' amber':'')+'" style="margin-top:var(--s3)">'+EC.ic(EC.offline()?'cloud_off':'info')+'<span>'+(EC.offline()?T('Đang ngoại tuyến: bình luận được giữ trên máy với dấu “đang chờ gửi” và gửi khi có mạng.','You’re offline: the comment stays on this device marked “waiting to send” and is sent when you’re back online.','オフライン中です。コメントは「送信待ち」として端末に保存され、接続後に送信されます。'):T('Các thành viên đang mở ghi chú sẽ thấy bình luận ngay.','Members who have this note open will see your comment right away.','ノートを開いているメンバーにすぐ表示されます。'))+'</span></div>';
  function setA(t){anchor=t;$('#ecNQt',host).textContent=t||T('(chưa chọn đoạn nào)','(nothing selected)','（未選択）')}
  setA(anchor);
  var c=EC.composer($('#ecNC',host),{draftKey:'new',onSend:function(v){
    if(!anchor){TCN.toast({vi:'Hãy chọn một đoạn chữ trước',en:'Select some text first',ja:'先にテキストを選択してください'});return}
    var th={id:'th'+Date.now(),anchor:anchor,status:'open',msgs:[{id:'m'+Date.now(),by:EC.me,tm:{vi:'vừa xong',en:'just now',ja:'たった今'},x:v.text,pending:EC.offline()}]};
    var a=EC.threads();a.push(th);EC.saveThreads(a);TCN.goal('comment-add');if(o.onPosted)o.onPosted(th);
  }});
  return {setAnchor:setA,comp:c};
};
})();
