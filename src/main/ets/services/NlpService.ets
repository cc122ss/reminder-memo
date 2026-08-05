// NLP 语义解析服务 —— 正则驱动中文自然语言理解
import { ParsedResult } from '../models/index';

export class NlpService {
  static parse(text: string): ParsedResult {
    const result: ParsedResult = new ParsedResult();
    result.rawText = text;

    if (text.trim().length === 0) {
      result.title = '';
      result.time = new Date(Date.now() + 3600000).toISOString();
      return result;
    }

    result.time = NlpService.extractTime(text);
    result.location = NlpService.extractLocation(text);
    result.title = NlpService.extractTitle(text, result.location);

    return result;
  }

  // ──── 时间提取 ────
  static extractTime(text: string): string {
    const now: Date = new Date();
    let base: Date = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    let hour: number = base.getHours();
    let minute: number = 0;

    // 日期偏移匹配
    const dateMatch: Date | null = NlpService.matchDate(text);
    if (dateMatch) {
      base = dateMatch;
    }

    // 时间段匹配
    const patterns: RegExp[] = [
      /凌晨\s*(\d{1,2})\s*点/,
      /早上\s*(\d{1,2})\s*点/,
      /早晨\s*(\d{1,2})\s*点/,
      /上午\s*(\d{1,2})\s*点/,
      /中午\s*(\d{1,2})?\s*点?/,
      /正午\s*(\d{1,2})?\s*点?/,
      /下午\s*(\d{1,2})\s*点/,
      /晚上\s*(\d{1,2})\s*点/,
      /傍晚\s*(\d{1,2})\s*点/,
    ];

    let found: boolean = false;
    for (let i = 0; i < patterns.length; i++) {
      const m: RegExpMatchArray | null = text.match(patterns[i]);
      if (m) {
        const h: number = parseInt(m[1] || m[2] || '0');
        if (i === 0) hour = h;                       // 凌晨
        else if (i === 1 || i === 2) hour = h;       // 早上/早晨
        else if (i === 3) hour = h;                   // 上午
        else if (i === 4 || i === 5) hour = h === 0 ? 12 : h; // 中午/正午
        else if (i === 6) hour = h === 12 ? 12 : h + 12;      // 下午
        else if (i === 7 || i === 8) hour = h === 12 ? 12 : h + 12; // 晚上/傍晚
        found = true;
        break;
      }
    }

    // 冒号格式: HH:MM
    const colonMatch: RegExpMatchArray | null = text.match(/(\d{1,2}):(\d{2})/);
    if (colonMatch) {
      hour = parseInt(colonMatch[1]);
      minute = parseInt(colonMatch[2]);
      found = true;
    }

    // 纯数字点 (没有找到时间段标记)
    if (!found) {
      const simpleMatch: RegExpMatchArray | null =
        text.match(/(?<![上中下凌早傍晚])\s*(\d{1,2})\s*点/);
      if (simpleMatch) {
        const h: number = parseInt(simpleMatch[1]);
        hour = h < 8 ? h + 12 : h;
      }
    }

    return new Date(base.getFullYear(), base.getMonth(), base.getDate(), hour, minute).toISOString();
  }

  static matchDate(text: string): Date | null {
    const now: Date = new Date();
    const today: Date = new Date(now.getFullYear(), now.getMonth(), now.getDate());

    if (text.includes('今天')) return today;
    if (text.includes('明天')) return new Date(today.getTime() + 86400000);
    if (text.includes('后天')) return new Date(today.getTime() + 172800000);

    const weekKeys: string[] = ['周一', '周二', '周三', '周四', '周五', '周六', '周日',
      '星期一', '星期二', '星期三', '星期四', '星期五', '星期六', '星期日'];
    const weekValues: number[] = [1, 2, 3, 4, 5, 6, 7, 1, 2, 3, 4, 5, 6, 7];

    for (let i = 0; i < weekKeys.length; i++) {
      const key: string = weekKeys[i];
      const target: number = weekValues[i];
      if (text.includes('下' + key)) {
        const days: number = target - now.getDay() + 7;
        return new Date(today.getTime() + days * 86400000);
      }
      if (text.includes('本' + key) || text.includes('这' + key)) {
        const days: number = target - now.getDay();
        return new Date(today.getTime() + days * 86400000);
      }
    }
    return null;
  }

  // ──── 地点提取 ────
  static extractLocation(text: string): string {
    const locPatterns: RegExp[] = [
      /在([\u4e00-\u9fa5A-Za-z0-9·]{2,12})(?:附近|那边|这儿|这儿|那儿)?(?:[开会碰面见面约会]|$)/,
      /去([\u4e00-\u9fa5A-Za-z0-9·]{2,12})/,
      /到([\u4e00-\u9fa5A-Za-z0-9·]{2,12})/,
    ];
    for (let i = 0; i < locPatterns.length; i++) {
      const m: RegExpMatchArray | null = text.match(locPatterns[i]);
      if (m) {
        return m[1];
      }
    }
    return '';
  }

  // ──── 标题提取 ────
  static extractTitle(text: string, location: string): string {
    let t: string = text;
    t = t.replace(/今天|明天|后天|凌晨|早上|早晨|上午|中午|正午|下午|傍晚|晚上/g, '');
    t = t.replace(/\d{1,2}[点:：]\d{0,2}/g, '');
    t = t.replace(/下?周[一二三四五六日天]|星期[一二三四五六日天]/g, '');
    if (location) {
      t = t.replace(location, '');
    }
    t = t.replace(/在|去|到|的|地|得|要|想/g, '');
    t = t.trim();
    return t.length > 0 ? t.substring(0, 20) : '备忘';
  }
}
