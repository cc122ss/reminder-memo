// 全局常量与应用状态
import { preferences } from '@kit.ArkData';
import { UserJson, MemoJson } from '../models/index';

export class KEYS {
  static readonly USERS: string = 'smart_memo_users';
  static readonly MEMOS: string = 'smart_memo_memos';
  static readonly CURRENT_USER: string = 'smart_memo_current_user';
  static readonly THEME_MODE: string = 'smart_memo_theme_mode';
  static readonly NOTIFICATION_ENABLED: string = 'smart_memo_notification_enabled';
  static readonly LOCATION_ENABLED: string = 'smart_memo_location_enabled';
}

// 全局状态
export class AppState {
  static currentUser: UserJson | null = null;
  static memos: MemoJson[] = [];
  static themeMode: number = 0;
  static notificationEnabled: boolean = true;
  static locationEnabled: boolean = true;
  static dataPrefs: preferences.Preferences | null = null;
}
