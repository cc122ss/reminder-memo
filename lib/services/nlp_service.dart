class NlpService {
  static ParsedResult parse(String text) {
    if (text.trim().isEmpty) {
      return ParsedResult(
        title: '',
        time: DateTime.now().add(const Duration(hours: 1)),
        location: '',
        rawText: text,
      );
    }
    final t = _extractTime(text);
    final loc = _extractLocation(text);
    final title = _extractTitle(text, loc, t);
    return ParsedResult(title: title, time: t, location: loc, rawText: text);
  }

  static DateTime _extractTime(String text) {
    final now = DateTime.now();
    DateTime base = DateTime(now.year, now.month, now.day);
    final dm = _matchDate(text);
    if (dm != null) base = dm;
    int hour = base.hour, minute = 0;
    for (final p in [
      RegExp(r'(早上|早晨|上午)\s*(\d{1,2})\s*点'),
      RegExp(r'(中午|正午)\s*(\d{1,2})?\s*点?'),
      RegExp(r'(下午)\s*(\d{1,2})\s*点'),
      RegExp(r'(晚上|傍晚)\s*(\d{1,2})\s*点'),
      RegExp(r'(凌晨)\s*(\d{1,2})\s*点'),
      RegExp(r'(\d{1,2}):(\d{2})'),
      RegExp(r'(?<![上中下晚凌早])\s*(\d{1,2})\s*点'),
    ]) {
      final m = p.firstMatch(text);
      if (m == null) continue;
      if (p.pattern.contains(':')) {
        hour = int.parse(m.group(1)!);
        minute = int.parse(m.group(2)!);
      } else if (m.groupCount >= 2 && m.group(2) != null) {
        final period = m.group(1) ?? '';
        final h = int.parse(m.group(2)!);
        if (period.contains('凌晨'))
          hour = h;
        else if (period.contains('早上') || period.contains('早晨'))
          hour = h;
        else if (period.contains('上午'))
          hour = h;
        else if (period.contains('中午') || period.contains('正午'))
          hour = h == 0 ? 12 : h;
        else if (period.contains('下午'))
          hour = h == 12 ? 12 : h + 12;
        else if (period.contains('晚上') || period.contains('傍晚'))
          hour = h == 12 ? 12 : h + 12;
      } else {
        final h = int.parse(m.group(1)!);
        hour = h < 8 ? h + 12 : h;
      }
      break;
    }
    return DateTime(base.year, base.month, base.day, hour, minute);
  }

  static DateTime? _matchDate(String text) {
    final now = DateTime.now();
    if (text.contains('今天')) return DateTime(now.year, now.month, now.day);
    if (text.contains('明天'))
      return DateTime(
        now.year,
        now.month,
        now.day,
      ).add(const Duration(days: 1));
    if (text.contains('后天'))
      return DateTime(
        now.year,
        now.month,
        now.day,
      ).add(const Duration(days: 2));
    final wds = [
      '周一',
      '周二',
      '周三',
      '周四',
      '周五',
      '周六',
      '周日',
      '星期一',
      '星期二',
      '星期三',
      '星期四',
      '星期五',
      '星期六',
      '星期日',
    ];
    for (int i = 0; i < wds.length; i++) {
      if (text.contains('下${wds[i]}')) {
        int target = (i % 7) + 1;
        int days = target - now.weekday + 7;
        return DateTime(now.year, now.month, now.day).add(Duration(days: days));
      }
      if (text.contains('本${wds[i]}')) {
        int target = (i % 7) + 1;
        int days = target - now.weekday;
        if (days < 0) days += 7;
        return DateTime(now.year, now.month, now.day).add(Duration(days: days));
      }
    }
    return null;
  }

  static String _extractLocation(String text) {
    for (final p in [
      RegExp(r'在\s*(?<loc>[^\s,，。！？!?]{2,15})'),
      RegExp(r'去\s*(?<loc>[^\s,，。！？!?]{2,15})'),
      RegExp(r'到\s*(?<loc>[^\s,，。！？!?]{2,15})'),
    ]) {
      final m = p.firstMatch(text);
      if (m != null) {
        String loc = m.namedGroup('loc') ?? '';
        loc = loc.replaceAll(RegExp(r'[上下中晚凌早]午|晚上|凌晨|早上'), '').trim();
        if (loc.length >= 2) return loc;
      }
    }
    return '';
  }

  static String _extractTitle(String text, String loc, DateTime time) {
    String t = text;
    if (loc.isNotEmpty) {
      t = t
          .replaceAll('在$loc', '')
          .replaceAll('去$loc', '')
          .replaceAll('到$loc', '');
    }
    for (final w in [
      '今天',
      '明天',
      '后天',
      '下周一',
      '下周二',
      '下周三',
      '下周四',
      '下周五',
      '下周六',
      '下周日',
      '下星期一',
      '下星期二',
      '下星期三',
      '下星期四',
      '下星期五',
      '下星期六',
      '下星期日',
      '本周一',
      '本周二',
      '本周三',
      '本周四',
      '本周五',
      '本周六',
      '本周日',
      '本星期一',
      '本星期二',
      '本星期三',
      '本星期四',
      '本星期五',
      '本星期六',
      '本星期日',
      '早上',
      '早晨',
      '上午',
      '中午',
      '正午',
      '下午',
      '晚上',
      '傍晚',
      '凌晨',
    ]) {
      t = t.replaceAll(w, '');
    }
    t = t.replaceAll(RegExp(r'\d{1,2}\s*点\s*半?'), '');
    t = t.replaceAll(RegExp(r'\d{1,2}:\d{2}'), '');
    t = t.replaceAll(RegExp(r'^\s*[,，。！？!?\s]+'), '');
    t = t.replaceAll(RegExp(r'[,，。！？!?\s]+$'), '');
    t = t.trim();
    return t.isEmpty ? '未命名备忘' : t;
  }
}

class ParsedResult {
  final String title, location, rawText;
  final DateTime time;
  ParsedResult({
    required this.title,
    required this.time,
    required this.location,
    required this.rawText,
  });
}
