// 情感分析服务 —— 基于关键词库的中文情感评分
export class SentimentService {
  // 正向词汇
  private static positiveWords: string[] = [
    '开心', '高兴', '快乐', '幸福', '满足', '兴奋', '激动', '期待', '喜欢', '爱',
    '美好', '成功', '顺利', '优秀', '完美', '收获', '幸运', '感恩', '感动', '温暖',
    '放松', '轻松', '愉快', '舒适', '安宁', '平静', '惬意', '喜悦', '欣慰', '自豪',
    '充满希望', '信心', '积极', '乐观', '向上', '加油'
  ];

  // 负向词汇
  private static negativeWords: string[] = [
    '难过', '伤心', '悲伤', '痛苦', '焦虑', '紧张', '担心', '害怕', '恐惧', '愤怒',
    '生气', '烦躁', '郁闷', '压抑', '绝望', '失落', '沮丧', '疲惫', '累', '厌倦',
    '无聊', '孤独', '寂寞', '无助', '迷茫', '困惑', '压力', '崩溃', '烦躁不安',
    '有点烦', '不开心', '不好', '糟糕', '失败', '挫折', '困难', '麻烦'
  ];

  static analyze(text: string): number {
    if (!text || text.trim().length === 0) return 0;

    let posCount: number = 0;
    let negCount: number = 0;

    for (const word of SentimentService.positiveWords) {
      if (text.includes(word)) posCount++;
    }

    for (const word of SentimentService.negativeWords) {
      if (text.includes(word)) negCount++;
    }

    const total: number = posCount + negCount;
    if (total === 0) return 0;

    return (posCount - negCount) / total;
  }

  static getLabel(score: number): string {
    if (score > 0.3) return '开心';
    if (score < -0.3) return '低落';
    return '平静';
  }

  static getColor(score: number): string {
    if (score > 0.3) return '#50fa7b';
    if (score < -0.3) return '#6272a4';
    return '#8be9fd';
  }

  static getEmoji(score: number): string {
    if (score > 0.3) return '😊';
    if (score < -0.3) return '😞';
    return '😐';
  }
}
