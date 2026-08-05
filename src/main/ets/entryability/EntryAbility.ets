// EntryAbility —— 应用入口
import { UIAbility, Want, AbilityConstant } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { DatabaseService } from '../services/DatabaseService';
import { NotificationService } from '../services/NotificationService';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    DatabaseService.init(this.context);
    NotificationService.init(this.context);
    console.info('[SmartMemo] EntryAbility onCreate');
  }

  onDestroy(): void {
    console.info('[SmartMemo] EntryAbility onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/LoginPage', (err: BusinessError) => {
      if (err.code) {
        console.error('[SmartMemo] 加载失败: ' + JSON.stringify(err));
        return;
      }
      console.info('[SmartMemo] 窗口加载成功');
    });

    windowStage.getMainWindow().then((win: window.Window) => {
      win.setWindowBackgroundColor('#282a36');
    }).catch((err: Error) => {
      console.error('[SmartMemo] 设置背景失败');
    });
  }

  onWindowStageDestroy(): void {
    console.info('[SmartMemo] onWindowStageDestroy');
  }

  onForeground(): void {
    console.info('[SmartMemo] 切换到前台');
  }

  onBackground(): void {
    console.info('[SmartMemo] 切换到后台');
  }
}
