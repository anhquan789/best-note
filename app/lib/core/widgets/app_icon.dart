import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/tokens.dart';

/// Icon nét 24×24 lấy nguyên path từ design/prototype/assets/js/icons.js
/// (stroke 1.9, bo tròn đầu/góc — giống `svg.ic` trong base.css).
class AppIcon extends StatelessWidget {
  const AppIcon(this.name, {super.key, this.size = 24, this.color});

  /// size 18 = `data-c="sm"`, 24 = mặc định, 32 = `lg`.
  const AppIcon.sm(this.name, {super.key, this.color}) : size = 18;

  final String name;
  final double size;
  final Color? color;

  /// Tên mọi biểu tượng có sẵn (để kiểm tra tên biểu tượng dùng trong mô tả không bị sai).
  static Iterable<String> get names => _paths.keys;

  static const _paths = <String, String>{
    'refresh': '<path d="M20 11a8 8 0 00-14.5-3.5L4 9M4 4v5h5M4 13a8 8 0 0014.5 3.5L20 15M20 20v-5h-5"/>',
    'undo': '<path d="M9 7L4 12l5 5M4 12h10a6 6 0 010 12"/>',
    'tag': '<path d="M3 12V4h8l10 10-8 8z"/><circle cx="7.500" cy="8.500" r="1.200"/>',
    'edit': '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>',
    'arrow_up': '<path d="M12 19V5M6 11l6-6 6 6"/>',
    'arrow_down': '<path d="M12 5v14M18 13l-6 6-6-6"/>',
    'drag': '<circle cx="9" cy="6" r="1.2"/><circle cx="15" cy="6" r="1.2"/><circle cx="9" cy="12" r="1.2"/><circle cx="15" cy="12" r="1.2"/><circle cx="9" cy="18" r="1.2"/><circle cx="15" cy="18" r="1.2"/>',
    'filter': '<path d="M4 5h16l-6 7.500V19l-4 1.500v-8z"/>',
    'repeat': '<path d="M4 11V9a3 3 0 013-3h12l-3-3M20 13v2a3 3 0 01-3 3H5l3 3"/>',
    'file': '<path d="M6 3h8l5 5v13H6z"/><path d="M14 3v5h5"/>',
    'template': '<rect x="4" y="4" width="16" height="16" rx="3"/><path d="M4 9.500h16M10 9.500V20"/>',
    'chevron_l': '<path d="M15 5l-7 7 7 7"/>',
    'chevron_u': '<path d="M5 15l7-7 7 7"/>',
    'heading': '<path d="M5 4v16M19 4v16M5 12h14"/>',
    'star': '<path d="M12 3.5l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 17.3 6.6 20.2l1.1-6.1L3.2 9.9l6.1-.8z"/>',
    'sparkle': '<path d="M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8zM19 16l.8 2.2L22 19l-2.2.8L19 22l-.8-2.2L16 19l2.2-.8z"/>',
    'flag': '<path d="M5 21V4M5 4h11l-2 4 2 4H5"/>',
    'user_plus': '<circle cx="10" cy="8" r="4"/><path d="M3 20c.8-3.6 3.5-5.5 7-5.5s6.2 1.9 7 5.5M19 8v6M16 11h6"/>',
    'login': '<path d="M14 4h4a2 2 0 012 2v12a2 2 0 01-2 2h-4M9 8l-4 4 4 4M5 12h10"/>',
    'share': '<circle cx="6" cy="12" r="2.5"/><circle cx="18" cy="6" r="2.5"/><circle cx="18" cy="18" r="2.5"/><path d="M8.2 10.8l7.6-3.6M8.2 13.2l7.6 3.6"/>',
    'share_ios': '<path d="M12 15V3M8 7l4-4 4 4M6 11H5a1 1 0 00-1 1v8a1 1 0 001 1h14a1 1 0 001-1v-8a1 1 0 00-1-1h-1"/>',
    'sun': '<circle cx="12" cy="12" r="4"/><path d="M12 3v2M12 19v2M3 12h2M19 12h2M5.6 5.6L7 7M17 17l1.4 1.4M5.6 18.4L7 17M17 7l1.4-1.4"/>',
    'moon': '<path d="M20 14.5A8.5 8.5 0 019.5 4a8.5 8.5 0 1010.5 10.5z"/>',
    'cloud': '<path d="M7 18.5a4.5 4.5 0 01-.5-9A6 6 0 0118 10.5a4 4 0 01-.5 8z"/>',
    'cloud_off': '<path d="M3 3l18 18M7 18.5a4.5 4.5 0 01-.5-9 6 6 0 011.6-2.5M10 5.5a6 6 0 018 5 4 4 0 011.8 7.2"/>',
    'search': '<circle cx="11" cy="11" r="6.5"/><path d="M20 20l-4.2-4.2"/>',
    'bell': '<path d="M6 16V11a6 6 0 0112 0v5l1.5 2h-15z"/><path d="M10 20.5a2 2 0 004 0"/>',
    'more_v': '<circle cx="12" cy="5" r="1.2"/><circle cx="12" cy="12" r="1.2"/><circle cx="12" cy="19" r="1.2"/>',
    'chevron_d': '<path d="M5 9l7 7 7-7"/>',
    'pin': '<path d="M9 3h6l-1 6 3 3v1.5H7V12l3-3z"/><path d="M12 13.5V21"/>',
    'folder': '<path d="M3 7a2 2 0 012-2h4l2 2.5h8a2 2 0 012 2V18a2 2 0 01-2 2H5a2 2 0 01-2-2z"/>',
    'list': '<path d="M4 6h16M4 12h16M4 18h16"/>',
    'grid':
        '<rect x="4" y="4" width="7" height="7" rx="2"/><rect x="13" y="4" width="7" height="7" rx="2"/><rect x="4" y="13" width="7" height="7" rx="2"/><rect x="13" y="13" width="7" height="7" rx="2"/>',
    'plus': '<path d="M12 5v14M5 12h14"/>',
    'map_pin': '<path d="M12 21s7-6 7-11a7 7 0 10-14 0c0 5 7 11 7 11z"/><circle cx="12" cy="10" r="2.5"/>',
    'video': '<rect x="3" y="6.5" width="12.5" height="11" rx="3"/><path d="M15.5 11l5.5-3.5v9L15.5 13"/>',
    'minus': '<path d="M5 12h14"/>',
    'notes': '<rect x="4" y="3" width="16" height="18" rx="3"/><path d="M8 8h8M8 12h8M8 16h5"/>',
    'calendar': '<rect x="3.5" y="5" width="17" height="15.5" rx="3"/><path d="M3.5 10h17M8 3v4M16 3v4"/>',
    'settings':
        '<circle cx="12" cy="12" r="3"/><path d="M12 2.8v2.4M12 18.8v2.4M2.8 12h2.4M18.8 12h2.4M5.5 5.5l1.7 1.7M16.8 16.8l1.7 1.7M5.5 18.5l1.7-1.7M16.8 7.2l1.7-1.7"/>',
    'globe': '<circle cx="12" cy="12" r="8.5"/><path d="M3.5 12h17M12 3.5c2.5 2.5 3.5 5.3 3.5 8.5s-1 6-3.5 8.5c-2.5-2.5-3.5-5.3-3.5-8.5s1-6 3.5-8.5z"/>',
    'check': '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
    'chevron_r': '<path d="M9 5l7 7-7 7"/>',
    'link': '<path d="M10 14a4.5 4.5 0 006.4 0l3-3a4.5 4.5 0 00-6.4-6.4l-1 1M14 10a4.5 4.5 0 00-6.4 0l-3 3a4.5 4.5 0 006.4 6.4l1-1"/>',
    'compare': '<rect x="3" y="4" width="8" height="16" rx="2"/><rect x="13" y="4" width="8" height="16" rx="2"/>',
    'eye': '<path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"/><circle cx="12" cy="12" r="2.8"/>',
    'copy': '<rect x="8.5" y="8.5" width="12" height="12" rx="2.5"/><path d="M15.5 8.5V6a2.5 2.5 0 00-2.5-2.5H6A2.5 2.5 0 003.5 6v7A2.5 2.5 0 006 15.5h2.5"/>',
    'unlock': '<rect x="5" y="10.5" width="14" height="10" rx="2.5"/><path d="M8 10.5V8a4 4 0 017.5-2"/>',
    'checklist': '<path d="M4 6.5l1.8 1.8L9 5M4 12.5l1.8 1.8L9 11M4 18.5l1.8 1.8L9 17M12 7h8M12 13h8M12 19h8"/>',
    'cloud_sync': '<path d="M7 18.5a4.5 4.5 0 01-.5-9A6 6 0 0118 10.5a4 4 0 01-.5 8z"/><path d="M12 11v5m0 0l-2-2m2 2l2-2"/>',
    'logout': '<path d="M10 4H6a2 2 0 00-2 2v12a2 2 0 002 2h4M15 8l4 4-4 4M19 12H9"/>',
    'x': '<path d="M6 6l12 12M18 6L6 18"/>',
    'lock': '<rect x="5" y="10.5" width="14" height="10" rx="2.5"/><path d="M8 10.5V8a4 4 0 018 0v2.5"/>',
    'mail': '<rect x="3" y="5" width="18" height="14" rx="3"/><path d="M3.5 7.5L12 13l8.5-5.5"/>',
    'type': '<path d="M5 7V5h14v2M12 5v14M9 19h6"/>',
    'paperclip': '<path d="M20 11.500l-8 8a5 5 0 01-7-7l8.500-8.500a3.300 3.300 0 014.700 4.700L9.800 17.200a1.700 1.700 0 01-2.400-2.400l7.600-7.600"/>',
    'image': '<rect x="3.500" y="4.500" width="17" height="15" rx="3"/><circle cx="9" cy="10" r="1.800"/><path d="M4 17l5-4.500 4 3.500 3-2.500 4.500 4"/>',
    'camera': '<path d="M4 8h3l1.5-2.5h7L17 8h3a1 1 0 011 1v9a1 1 0 01-1 1H4a1 1 0 01-1-1V9a1 1 0 011-1z"/><circle cx="12" cy="13" r="3.5"/>',
    'clock': '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
    'arrow_right': '<path d="M5 12h14M13 6l6 6-6 6"/>',
    'arrow_left': '<path d="M19 12H5M11 6l-6 6 6 6"/>',
    'info': '<circle cx="12" cy="12" r="8.5"/><path d="M12 11v5M12 8h.01"/>',
    'alert': '<path d="M12 4l9.5 16.5h-19z"/><path d="M12 10v5M12 18h.01"/>',
    'user': '<circle cx="12" cy="8" r="4"/><path d="M4.5 20.5c1-4 4-6 7.5-6s6.5 2 7.5 6"/>',
    'users': '<circle cx="9" cy="9" r="3.5"/><path d="M2.5 19.5c.8-3.3 3.2-5 6.5-5s5.7 1.7 6.5 5"/><circle cx="17" cy="8" r="2.8"/><path d="M17 13.5c2.5 0 4 1.3 4.7 4"/>',
    'comment': '<path d="M4 5.500A2.500 2.500 0 016.500 3h11A2.500 2.500 0 0120 5.500v8a2.500 2.500 0 01-2.500 2.500H11l-5 4v-4H6.500A2.500 2.500 0 014 13.500z"/>',
    'note': '<path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5M9 12h7M9 16h7"/>',
    'bell_off': '<path d="M6 16V11a6 6 0 011.3-3.7M18 11v5l1.5 2H8M10 20.5a2 2 0 004 0M3 3l18 18"/>',
    'download': '<path d="M12 4v11M7 11l5 5 5-5M5 20h14"/>',
    'trash': '<path d="M4 7h16M9 7V4.5h6V7M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>',
    'crown': '<path d="M3.5 8l4.5 4 4-6 4 6 4.5-4-1.5 11h-14z"/>',
    'shield': '<path d="M12 3l8 3v5.5c0 4.8-3.3 8.3-8 9.5-4.7-1.2-8-4.7-8-9.5V6z"/><path d="M9 12l2 2 4-4"/>',
  };

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? context.tokens.ink;
    final hex = '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="$hex" '
        'stroke-opacity="${c.a}" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round">${_paths[name]!}</svg>';
    return SvgPicture.string(svg, width: size, height: size);
  }
}
