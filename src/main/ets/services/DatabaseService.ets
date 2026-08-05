// 数据库服务 —— 基于 Preferences 的本地 JSON 存储
import { preferences } from '@kit.ArkData';
import { util } from '@kit.ArkTS';
import { KEYS } from '../common/Constants';
import { UserModel, MemoModel, UserJson, MemoJson } from '../models/index';

export class DatabaseService {
  private static context: Context | null = null;

  static init(ctx: Context): void {
    DatabaseService.context = ctx;
  }

  private static getContext(): Context {
    return DatabaseService.context!;
  }

  // ──── 通用读写 ────
  private static async getPrefs(): Promise<preferences.Preferences> {
    try {
      return preferences.getPreferences(DatabaseService.getContext(), 'SmartMemoDB');
    } catch (_e) {
      return preferences.getPreferences(DatabaseService.getContext(), 'SmartMemoDB');
    }
  }

  private static async getList(key: string): Promise<Object[]> {
    const prefs: preferences.Preferences = await DatabaseService.getPrefs();
    const raw: string = await prefs.get(key, '[]') as string;
    try {
      const parsed: Object = JSON.parse(raw);
      return parsed as Object[];
    } catch (_e) {
      return [] as Object[];
    }
  }

  private static async setList(key: string, list: Object[]): Promise<void> {
    const prefs: preferences.Preferences = await DatabaseService.getPrefs();
    await prefs.put(key, JSON.stringify(list));
    await prefs.flush();
  }

  // ──── 用户相关 ────
  static async getAllUsers(): Promise<UserJson[]> {
    const list: Object[] = await DatabaseService.getList(KEYS.USERS);
    const result: UserJson[] = [];
    for (const item of list) {
      result.push(item as UserJson);
    }
    return result;
  }

  static async register(email: string, password: string): Promise<UserJson | null> {
    const users: UserJson[] = await DatabaseService.getAllUsers();
    const exists: boolean = users.some((u: UserJson): boolean => u.email === email);
    if (exists) {
      return null;
    }

    const id: string = util.generateRandomUUID();
    const newUser: UserModel = new UserModel(id, email, password);
    users.push(newUser.toJson());
    const objList: Object[] = users as Object[];
    await DatabaseService.setList(KEYS.USERS, objList);
    return newUser.toJson();
  }

  static async login(email: string, password: string): Promise<UserJson | null> {
    const users: UserJson[] = await DatabaseService.getAllUsers();
    for (const u of users) {
      if (u.email === email && u.password === password) {
        return u;
      }
    }
    return null;
  }

  static async changePassword(userId: string, oldPwd: string, newPwd: string): Promise<boolean> {
    const users: UserJson[] = await DatabaseService.getAllUsers();
    const idx: number = users.findIndex(
      (u: UserJson): boolean => u.id === userId && u.password === oldPwd
    );
    if (idx === -1) {
      return false;
    }
    users[idx].password = newPwd;
    const objList: Object[] = users as Object[];
    await DatabaseService.setList(KEYS.USERS, objList);
    return true;
  }

  // ──── 备忘相关 ────
  static async getMemos(userId: string): Promise<MemoJson[]> {
    const all: Object[] = await DatabaseService.getList(KEYS.MEMOS);
    const result: MemoJson[] = [];
    for (const item of all) {
      const m: MemoJson = item as MemoJson;
      if (m.userId === userId) {
        result.push(m);
      }
    }
    return result;
  }

  static async addMemo(memo: MemoModel): Promise<void> {
    const all: Object[] = await DatabaseService.getList(KEYS.MEMOS);
    memo.id = util.generateRandomUUID();
    all.push(memo.toJson() as Object);
    await DatabaseService.setList(KEYS.MEMOS, all);
  }

  static async updateMemo(memo: MemoModel): Promise<void> {
    const all: Object[] = await DatabaseService.getList(KEYS.MEMOS);
    const idx: number = all.findIndex(
      (m: Object): boolean => (m as MemoJson).id === memo.id
    );
    if (idx !== -1) {
      all[idx] = memo.toJson() as Object;
      await DatabaseService.setList(KEYS.MEMOS, all);
    }
  }

  static async deleteMemo(memoId: string): Promise<void> {
    const all: Object[] = await DatabaseService.getList(KEYS.MEMOS);
    const filtered: Object[] = all.filter(
      (m: Object): boolean => (m as MemoJson).id !== memoId
    );
    await DatabaseService.setList(KEYS.MEMOS, filtered);
  }

  static async toggleComplete(memoId: string): Promise<void> {
    const all: Object[] = await DatabaseService.getList(KEYS.MEMOS);
    for (let i = 0; i < all.length; i++) {
      const m: MemoJson = all[i] as MemoJson;
      if (m.id === memoId) {
        m.isCompleted = !m.isCompleted;
        all[i] = m as Object;
        await DatabaseService.setList(KEYS.MEMOS, all);
        return;
      }
    }
  }
}
