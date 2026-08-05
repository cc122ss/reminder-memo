class SentimentService {
  static const _pos = [
    '高兴',
    '顺利',
    '成功',
    '喜欢',
    '谢谢',
    '开心',
    '完美',
    '期待',
    '快乐',
    '幸福',
    '美好',
    '庆祝',
    '聚会',
    '约会',
    '旅行',
    '游玩',
    '轻松',
    '愉快',
    '满足',
    '欣慰',
    '兴奋',
    '激动',
  ];
  static const _neg = [
    '悲伤',
    '失败',
    '讨厌',
    '忘记',
    '焦虑',
    '紧张',
    '糟糕',
    '难过',
    '沮丧',
    '生气',
    '愤怒',
    '害怕',
    '担心',
    '麻烦',
    '加班',
    '开会',
    '考试',
    '面试',
    '罚款',
    '生病',
    '医院',
    '累',
    '烦',
    '忙',
    '压力',
    '困难',
    '问题',
  ];
  static int analyze(String text) {
    int s = 0;
    for (final w in _pos) {
      if (text.contains(w)) s++;
    }
    for (final w in _neg) {
      if (text.contains(w)) s--;
    }
    return s > 0
        ? 1
        : s < 0
        ? -1
        : 0;
  }

  static String emoji(int score) => score > 0
      ? '😊'
      : score < 0
      ? '😞'
      : '😐';
}
