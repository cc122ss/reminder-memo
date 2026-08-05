// 通知服务 —— 基于时间的本地提醒
import { notificationManager } from '@kit.NotificationKit';
import { wantAgent } from '@kit.AbilityKit';

export class NotificationService {
  private static notificationId: number = 100;
  private static context: Context | null = null;

  static init(ctx: Context): void {
    NotificationService.context = ctx;
  }

  static async scheduleNotification(
    title: string, content: string, triggerTime: number, memoId: string
  ): Promise<void> {
    const id: number = NotificationService.notificationId;
    NotificationService.notificationId = id + 1;

    try {
      const wantAgentInfo: wantAgent.WantAgentInfo = {
        wants: [
          {
            bundleName: 'com.smartmemo.harmonyos',
            abilityName: 'EntryAbility',
            parameters: { memoId: memoId }
          }
        ],
        operationType: wantAgent.OperationType.START_ABILITY,
        requestCode: id
      };

      const agent: object = await wantAgent.getWantAgent(wantAgentInfo);

      const request: notificationManager.NotificationRequest = {
        id: id,
        content: {
          notificationContentType:
            notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
          normal: {
            title: title,
            text: content
          }
        },
        wantAgent: agent,
        deliveryTime: triggerTime,
        showDeliveryTime: true
      };

      await notificationManager.publish(request);
      console.info('[Notification] 设置成功: ' + title);
    } catch (err) {
      console.error('[Notification] 失败: ' + JSON.stringify(err));
    }
  }

  static async cancelNotification(memoId: string): Promise<void> {
    try {
      await notificationManager.cancel(memoId.length);
    } catch (err) {
      console.error('[Notification] 取消失败');
    }
  }

  static async cancelAll(): Promise<void> {
    try {
      await notificationManager.cancelAll();
    } catch (err) {
      console.error('[Notification] 全部取消失败');
    }
  }
}
