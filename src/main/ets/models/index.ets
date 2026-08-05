// 显式类型接口 —— ArkTS 不支持 Record<>
export interface UserJson {
  id: string;
  email: string;
  password: string;
  avatarPath: string;
  createdAt: string;
}

export interface MemoJson {
  id: string;
  userId: string;
  title: string;
  content: string;
  location: string;
  remindAt: string;
  emotion: number;
  emotionLabel: string;
  isCompleted: boolean;
  createdAt: string;
}

// 用户模型
export class UserModel {
  id: string = '';
  email: string = '';
  password: string = '';
  avatarPath: string = '';
  createdAt: string = '';

  constructor(id?: string, email?: string, password?: string) {
    if (id) this.id = id;
    if (email) this.email = email;
    if (password) this.password = password;
    this.createdAt = new Date().toISOString();
  }

  static fromJson(json: UserJson): UserModel {
    const u = new UserModel();
    u.id = json.id;
    u.email = json.email;
    u.password = json.password;
    u.avatarPath = json.avatarPath;
    u.createdAt = json.createdAt;
    return u;
  }

  toJson(): UserJson {
    return {
      id: this.id,
      email: this.email,
      password: this.password,
      avatarPath: this.avatarPath,
      createdAt: this.createdAt
    };
  }
}

// 备忘模型
export class MemoModel {
  id: string = '';
  userId: string = '';
  title: string = '';
  content: string = '';
  location: string = '';
  remindAt: string = '';
  emotion: number = 0;
  emotionLabel: string = '中性';
  isCompleted: boolean = false;
  createdAt: string = '';

  constructor() {
    this.createdAt = new Date().toISOString();
  }

  static fromJson(json: MemoJson): MemoModel {
    const m = new MemoModel();
    m.id = json.id;
    m.userId = json.userId;
    m.title = json.title;
    m.content = json.content;
    m.location = json.location;
    m.remindAt = json.remindAt;
    m.emotion = json.emotion;
    m.emotionLabel = json.emotionLabel;
    m.isCompleted = json.isCompleted;
    m.createdAt = json.createdAt;
    return m;
  }

  toJson(): MemoJson {
    return {
      id: this.id,
      userId: this.userId,
      title: this.title,
      content: this.content,
      location: this.location,
      remindAt: this.remindAt,
      emotion: this.emotion,
      emotionLabel: this.emotionLabel,
      isCompleted: this.isCompleted,
      createdAt: this.createdAt
    };
  }

  getCountdownMs(): number {
    if (!this.remindAt) return -1;
    return new Date(this.remindAt).getTime() - Date.now();
  }

  isWithinOneHour(): boolean {
    const ms = this.getCountdownMs();
    return ms > 0 && ms <= 3600000;
  }
}

// NLP 解析结果
export class ParsedResult {
  title: string = '';
  time: string = '';
  location: string = '';
  rawText: string = '';
}
