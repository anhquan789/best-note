/* Thiết bị mô phỏng: kích thước là viewport CSS px (dp). st = chiều cao thanh trạng thái, sb = vùng an toàn dưới. */
window.TCN_DEVICES=[
 {id:'iphone-se',name:'iPhone SE',os:'ios',w:375,h:667,st:20,sb:0,kind:'phone',home:true,note:'Màn hình nhỏ nhất iOS còn dùng — thử vùng chạm và chữ lớn'},
 {id:'iphone-15',name:'iPhone 15',os:'ios',w:393,h:852,st:54,sb:34,kind:'phone',island:true,note:'iPhone phổ biến'},
 {id:'iphone-15-pm',name:'iPhone 15 Pro Max',os:'ios',w:430,h:932,st:59,sb:34,kind:'phone',island:true,note:'Điện thoại lớn — vùng chạm ngón cái xa'},
 {id:'android-small',name:'Android nhỏ 360',os:'android',w:360,h:640,st:24,sb:16,kind:'phone',note:'Dải 360dp phổ biến ở Việt Nam'},
 {id:'pixel-7a',name:'Pixel 7a',os:'android',w:412,h:915,st:32,sb:20,kind:'phone',punch:true,note:'Máy ảo mặc định của dự án (O-06)'},
 {id:'fold-closed',name:'Galaxy Fold (gập)',os:'android',w:280,h:653,st:24,sb:16,kind:'phone',note:'Cực hẹp 280dp — dễ vỡ bố cục'},
 {id:'fold-open',name:'Galaxy Fold (mở)',os:'android',w:673,h:841,st:32,sb:16,kind:'tablet',note:'Cỡ medium 600–839dp'},
 {id:'ipad-mini',name:'iPad mini',os:'ios',w:744,h:1133,st:24,sb:20,kind:'tablet',note:'Medium dọc: một cột + NavigationRail (ADR-0012)'},
 {id:'ipad-pro-11',name:'iPad Pro 11″',os:'ios',w:834,h:1194,st:24,sb:20,kind:'tablet',note:'834dp: ngay dưới ngưỡng 840 — thử xoay ngang để có hai cột'},
 {id:'android-tablet',name:'Android tablet 10″',os:'android',w:800,h:1280,st:24,sb:16,kind:'tablet',note:'Tablet Android phổ biến'},
 {id:'web',name:'Trình duyệt web',os:'web',w:1280,h:800,st:0,sb:0,kind:'web',note:'Trang web: xóa tài khoản, liên kết công khai, trang đích'}
];
