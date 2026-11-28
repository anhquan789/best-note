/* TCNLive — lõi đồng bộ "họp trực tiếp" giữa nhiều khung/tab cùng trình duyệt (BroadcastChannel + localStorage).
   Mô phỏng: nhiều thiết bị cùng một bảng vẽ + biên bản. Không có máy chủ. Mỗi khung gọi TCNLive.connect(meId, {role, device}).
   Hợp đồng đầy đủ: GUIDE.md mục 8. Không phụ thuộc core.js (dùng được ở trang riêng như meeting-stage.html). */
(function(){
'use strict';
var CH='tcn-live-v1',KEY='tcnp-live-state',ROLES=['viewer','commenter','editor','admin','owner'];
var DATA=window.TCN_DATA||{users:[]};
function rank(r){return ROLES.indexOf(r)}
function U(id){return DATA.users.filter(function(u){return u.id===id})[0]||{id:id,name:id,short:'?',color:'#888'}}
function now(){return Date.now()}
function uid(p){return p+Math.random().toString(36).slice(2,8)}
var AGENDA=[{id:'a1',t:{vi:'Phạm vi bản 1.0',en:'Release 1.0 scope',ja:'1.0のスコープ'},min:10},{id:'a2',t:{vi:'Rủi ro và lệch giờ Hà Nội–Tokyo',en:'Risks and Hanoi–Tokyo time gap',ja:'リスクとハノイ・東京の時差'},min:10},{id:'a3',t:{vi:'Việc cần làm tuần này',en:'Action items this week',ja:'今週のアクション'},min:5}];
function fresh(){return{v:1,rev:0,session:{id:'m1',title:'Họp kế hoạch quý 4',event:'e1',host:'u1',started:now(),status:'live',boardLocked:false,spotlight:null,agendaIdx:0,reactionsOff:false,drawPolicy:'editors',agenda:AGENDA},
  participants:{},frames:[{id:'f1',title:'Sơ đồ phạm vi'},{id:'f2',title:'Lịch phát hành'}],strokes:[],stickies:[],minutes:[],reactions:[],hands:[]}}
function load(){try{var s=JSON.parse(localStorage.getItem(KEY));if(s&&s.v===1)return s}catch(e){}return null}
var S=load()||fresh();
var saveT=null;function save(){clearTimeout(saveT);saveT=setTimeout(function(){try{S.rev++;localStorage.setItem(KEY,JSON.stringify(S))}catch(e){}},120)}
/* ---------- dispatch: áp dụng op lên S ---------- */
function apply(op){
  var s=S,p;
  switch(op.k){
  case 'join':s.participants[op.u]={mode:op.mode,device:op.device,since:s.participants[op.u]?s.participants[op.u].since:now(),seen:now(),online:true,drawing:false,typing:false};break;
  case 'leave':if(s.participants[op.u]){s.participants[op.u].online=false;s.participants[op.u].drawing=false;s.participants[op.u].typing=false}s.hands=s.hands.filter(function(x){return x!==op.u});break;
  case 'mode':if(s.participants[op.u])s.participants[op.u].mode=op.mode;break;
  case 'busy':if(s.participants[op.u]){s.participants[op.u].drawing=!!op.drawing;s.participants[op.u].typing=!!op.typing;s.participants[op.u].seen=now()}break;
  case 'stroke':if(!s.strokes.some(function(x){return x.id===op.s.id}))s.strokes.push(op.s);break;
  case 'strokeDel':s.strokes=s.strokes.filter(function(x){return x.id!==op.id});break;
  case 'sticky':var ex=s.stickies.filter(function(x){return x.id===op.s.id})[0];if(ex)Object.assign(ex,op.s);else s.stickies.push(op.s);break;
  case 'stickyDel':s.stickies=s.stickies.filter(function(x){return x.id!==op.id});break;
  case 'minute':var m=s.minutes.filter(function(x){return x.id===op.m.id})[0];if(m)Object.assign(m,op.m);else s.minutes.push(op.m);break;
  case 'minuteDel':s.minutes=s.minutes.filter(function(x){return x.id!==op.id});break;
  case 'react':s.reactions.push(op.r);if(s.reactions.length>60)s.reactions.shift();break;
  case 'hand':s.hands=s.hands.filter(function(x){return x!==op.u});if(op.on)s.hands.push(op.u);break;
  case 'session':Object.assign(s.session,op.patch);break;
  case 'frame':if(!s.frames.some(function(f){return f.id===op.f.id}))s.frames.push(op.f);break;
  case 'reset':S=fresh();break;
  }
}
var EPH={'live':1,'cursor':1,'laser':1};
/* ---------- kết nối ---------- */
function connect(me,opts){
  opts=opts||{};var role=opts.role||'owner',device=opts.device||'phone';
  var bc=window.BroadcastChannel?new BroadcastChannel(CH):null;
  var L={me:me,role:role,device:device,cursors:{},laser:null,liveStrokes:{},_h:{}};
  function on(t,fn){(L._h[t]=L._h[t]||[]).push(fn);return L}
  function emit(t,d){(L._h[t]||[]).concat(L._h['*']||[]).forEach(function(f){try{f(d,t)}catch(e){console.error(e)}})}
  L.on=on;
  function send(op,local){op.from=op.from||me;if(L._bot)op._bot=true;if(!EPH[op.k]){apply(op);save();if(local!==false)emit(op.k,op)}if(bc)bc.postMessage(op);return op}
  if(bc)bc.onmessage=function(e){var op=e.data;if(!op||op.from===me&&!op._bot)return;
    if(op.k==='live'){L.liveStrokes[op.id]=op;if(op.end)delete L.liveStrokes[op.id];emit('live',op);return}
    if(op.k==='cursor'){L.cursors[op.from]={x:op.x,y:op.y,t:now(),f:op.f};emit('cursor',op);return}
    if(op.k==='laser'){L.laser=op.off?null:{u:op.from,x:op.x,y:op.y,t:now(),f:op.f};emit('laser',op);return}
    apply(op);emit(op.k,op);emit('change',op)};
  window.addEventListener('storage',function(e){if(e.key===KEY&&e.newValue){var n=load();if(n&&n.rev>S.rev){S=n;emit('change',{k:'sync'})}}});
  /* trạng thái & quyền */
  L.state=function(){return S};
  L.session=function(){return S.session};
  L.user=function(id){return U(id||me)};
  L.part=function(id){return S.participants[id||me]||null};
  L.mode=function(){var p=L.part();return p?p.mode:null};
  L.isHost=function(){return S.session.host===me};
  L.isCoHost=function(){return L.isHost()||rank(role)>=rank('admin')};
  L.canDraw=function(){var se=S.session;if(rank(role)<rank('editor'))return false;if(L.mode()!=='draw')return false;if(se.boardEnabled===false)return false;if(se.drawPolicy==='host'&&!L.isCoHost())return false;return !se.boardLocked||L.isCoHost()};
  L.canType=function(){return rank(role)>=rank('editor')&&(L.mode()==='draw'||L.mode()==='type')};
  L.canComment=function(){return rank(role)>=rank('commenter')};
  L.canReact=function(){return !S.session.reactionsOff||L.isCoHost()};
  L.suggestMode=function(){if(rank(role)<rank('editor'))return 'watch';return device==='ipad'?'draw':device==='phone'?'type':'watch'};
  L.allowedModes=function(){var a=['watch'];if(rank(role)>=rank('editor')){a.push('type','draw')}return a};
  /* thao tác */
  L.join=function(mode){return send({k:'join',u:me,mode:mode||L.suggestMode(),device:device})};
  L.leave=function(){return send({k:'leave',u:me})};
  L.setMode=function(m){if(L.allowedModes().indexOf(m)<0)return false;send({k:'mode',u:me,mode:m});return true};
  L.busy=function(d,t){send({k:'busy',u:me,drawing:d,typing:t})};
  L.strokeLive=function(id,f,tool,color,w,pts,end){var op={k:'live',id:id,from:me,u:me,f:f,tool:tool,color:color,w:w,pts:pts,end:!!end};if(bc)bc.postMessage(op)};
  L.addStroke=function(s){s.id=s.id||uid('s');s.u=s.u||me;s.t=s.t||now();send({k:'stroke',s:s});return s};
  L.delStroke=function(id){send({k:'strokeDel',id:id})};
  L.undoMine=function(f){for(var i=S.strokes.length-1;i>=0;i--){var s=S.strokes[i];if(s.u===me&&(!f||s.f===f)){L.delStroke(s.id);return s}}return null};
  L.sticky=function(s){var ex=s.id&&S.stickies.filter(function(x){return x.id===s.id})[0];s.id=s.id||uid('n');if(!ex)s.u=s.u||me;send({k:'sticky',s:s});return s};
  L.delSticky=function(id){send({k:'stickyDel',id:id})};
  L.lock=function(id){var st=S.stickies.filter(function(x){return x.id===id})[0];if(st&&st.lock&&st.lock!==me&&now()-st.lockT<8000)return false;L.sticky({id:id,lock:me,lockT:now()});return true};
  L.unlock=function(id){L.sticky({id:id,lock:null})};
  L.minute=function(m){var ex=m.id&&S.minutes.filter(function(x){return x.id===m.id})[0];m.id=m.id||uid('m');if(!ex){m.u=m.u||me;m.t=m.t||now()}send({k:'minute',m:m});return m};
  L.delMinute=function(id){send({k:'minuteDel',id:id})};
  L.react=function(e){send({k:'react',r:{id:uid('r'),u:me,e:e,t:now()}})};
  L.hand=function(on){send({k:'hand',u:me,on:on})};
  L.cursor=function(x,y,f){if(bc)bc.postMessage({k:'cursor',from:me,x:x,y:y,f:f})};
  L.laserTo=function(x,y,f,off){if(bc)bc.postMessage({k:'laser',from:me,x:x,y:y,f:f,off:!!off})};
  L.patchSession=function(p){send({k:'session',patch:p})};
  L.spotlight=function(on,f){L.patchSession({spotlight:on?{u:me,f:f||'f1',t:now()}:null})};
  L.lockBoard=function(v){L.patchSession({boardLocked:!!v})};
  L.addFrame=function(title){var f={id:uid('f'),title:title};send({k:'frame',f:f});return f};
  L.agenda=function(i){L.patchSession({agendaIdx:i})};
  L.end=function(){L.patchSession({status:'ended',ended:now()})};
  L.reset=function(){send({k:'reset'});emit('change',{k:'reset'})};
  L.close=function(){L.leave();if(bc)bc.close()};
  L.stats=function(){var c={};S.strokes.forEach(function(s){c[s.u]=c[s.u]||{strokes:0,notes:0,minutes:0};c[s.u].strokes++});S.stickies.forEach(function(s){c[s.u]=c[s.u]||{strokes:0,notes:0,minutes:0};c[s.u].notes++});S.minutes.forEach(function(s){c[s.u]=c[s.u]||{strokes:0,notes:0,minutes:0};c[s.u].minutes++});return c};
  L.online=function(){return Object.keys(S.participants).filter(function(k){return S.participants[k].online})};
  return L;
}
/* ---------- hình vẽ mẫu & kịch bản mô phỏng ---------- */
function jig(n){return (Math.random()-.5)*n}
function line(x1,y1,x2,y2,n){var a=[];n=n||14;for(var i=0;i<=n;i++){var t=i/n;a.push([x1+(x2-x1)*t+jig(3),y1+(y2-y1)*t+jig(3),.4+.4*Math.sin(t*Math.PI)])}return a}
function rect(x,y,w,h){return line(x,y,x+w,y,10).concat(line(x+w,y,x+w,y+h,8),line(x+w,y+h,x,y+h,10),line(x,y+h,x,y,8))}
function squiggle(x,y,w){var a=[],n=Math.round(w/9);for(var i=0;i<=n;i++){a.push([x+i*9,y+Math.sin(i*1.3)*6+jig(2),.5])}return a}
function arrow(x1,y1,x2,y2){var a=line(x1,y1,x2,y2,14),ang=Math.atan2(y2-y1,x2-x1);return {body:a,head:[[x2-18*Math.cos(ang-.5),y2-18*Math.sin(ang-.5),.5],[x2,y2,.5],[x2-18*Math.cos(ang+.5),y2-18*Math.sin(ang+.5),.5]]}}
var SIM=null;
function simStart(opt){
  simStop();opt=opt||{};var T=[],live=true;var u2=connect('u2',{role:'admin',device:'ipad'}),u6=connect('u6',{role:'editor',device:'phone'}),u3=connect('u3',{role:'editor',device:'phone'}),u5=connect('u5',{role:'viewer',device:'phone'});
  [u2,u6,u3,u5].forEach(function(c){c._bot=true});
  function on(u){return !opt.users||opt.users.indexOf(u)>=0}
  function at(ms,fn,u){T.push(setTimeout(function(){if(live&&(!u||on(u)))fn()},ms))}
  function drawStroke(c,pts,color,w,tool,f,done,stepMs){var id=uid('s'),i=0,got=[];c.busy(true,false);(function step(){if(!live)return;if(i<pts.length){got.push(pts[i++]);c.strokeLive(id,f,tool||'pen',color,w||4,got.slice(-12));setTimeout(step,stepMs||28)}else{c.strokeLive(id,f,tool,color,w,[],true);c.addStroke({id:id,f:f,tool:tool||'pen',color:color,w:w||4,pts:pts});c.busy(false,false);if(done)done()}})()}
  var f='f1',pc=U('u2').color;
  at(300,function(){if(on('u2'))u2.join('draw');if(on('u6'))u6.join('type');if(on('u3'))u3.join('type');if(on('u5'))u5.join('watch')});
  at(1400,function(){drawStroke(u2,rect(180,150,300,130),pc,5,'pen',f,function(){drawStroke(u2,squiggle(210,215,230),pc,4,'pen',f)})},'u2');
  at(5200,function(){var a=arrow(480,215,700,215);drawStroke(u2,a.body,pc,5,'pen',f,function(){drawStroke(u2,a.head,pc,5,'pen',f)})},'u2');
  at(7600,function(){drawStroke(u2,rect(700,150,300,130),pc,5,'pen',f,function(){drawStroke(u2,squiggle(730,215,220),pc,4,'pen',f)})},'u2');
  at(6800,function(){u6.busy(false,true)},'u6');
  at(8000,function(){u6.minute({lane:'note',text:'Phạm vi 1.0: đăng nhập, ghi chú, lịch, ghi chú gắn sự kiện',t:now()});u6.busy(false,false)},'u6');
  at(9500,function(){u5.react('👍')},'u5');
  at(11500,function(){u2.sticky({x:220,y:380,text:'Rủi ro: lệch giờ Hà Nội–Tokyo',color:'#FDEFD0',f:f})},'u2');
  at(13500,function(){u3.busy(false,true)},'u3');
  at(15000,function(){u3.minute({lane:'decision',text:'Beta trước 15/12; Should để sau beta',t:now()});u3.busy(false,false)},'u3');
  at(16500,function(){u5.hand(true)},'u5');
  at(17500,function(){u6.minute({lane:'action',text:'Gửi báo giá cho Kuma',assignee:'u6',due:'Ngày mai',t:now()})},'u6');
  at(19000,function(){u2.sticky({x:560,y:400,text:'Cần UX xem lại tuần dọc',color:'#D9F0EC',f:f});u5.hand(false)},'u2');
  at(21000,function(){u5.react('🎉')},'u5');
  if(opt.loop)at(26000,function(){simStart(opt)});
  SIM={stop:function(){live=false;T.forEach(clearTimeout);[u2,u6,u3,u5].forEach(function(c){try{c.leave();c.close()}catch(e){}})}};
  return SIM;
}
function simStop(){if(SIM){SIM.stop();SIM=null}}
function deviceKind(devId,w){if(devId==='web')return 'web';w=w||window.innerWidth;return w>=600?'ipad':'phone'}
function fromParams(P){P=P||(window.TCN&&TCN.params)||{};return connect(P.me||'u1',{role:P.role||'owner',device:deviceKind(P.dev)})}
window.TCNLive={connect:connect,fromParams:fromParams,deviceKind:deviceKind,sim:{start:simStart,stop:simStop},shapes:{rect:rect,line:line,arrow:arrow,squiggle:squiggle},reset:function(){try{localStorage.removeItem(KEY)}catch(e){}S=fresh()},snapshot:function(){return S},KEY:KEY,AGENDA:AGENDA};
})();
