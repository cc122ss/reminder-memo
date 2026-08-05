// 主布局 —— 底部导航栏 + 四个 Tab 页面
import { router } from '@kit.ArkUI';
import { DatabaseService } from '../services/DatabaseService';
import { AppState } from '../common/Constants';
import { MemoJson, MemoModel } from '../models/index';
import { SentimentService } from '../services/SentimentService';
import { NotificationService } from '../services/NotificationService';

@Entry
@Component
struct MainLayoutPage {
  @State currentTab: number = 0;
  @State memos: MemoJson[] = [];
  @State isLoading: boolean = true;
  private tabTitles: string[] = ['所有备忘', '即将触发', '情绪统计', '我的'];

  async aboutToAppear(): Promise<void> {
    await this.loadMemos();
  }

  async loadMemos(): Promise<void> {
    if (!AppState.currentUser) {
      router.replaceUrl({ url: 'pages/LoginPage' });
      return;
    }
    const all: MemoJson[] = await DatabaseService.getMemos(AppState.currentUser.id);
    this.memos = all.sort(
      (a: MemoJson, b: MemoJson): number =>
        new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()
    );
    this.isLoading = false;
  }

  async handleLogout(): Promise<void> {
    AppState.currentUser = null;
    router.replaceUrl({ url: 'pages/LoginPage' });
  }

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Text(this.tabTitles[this.currentTab])
          .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#f8f8f2')
        Blank()
        if (this.currentTab === 0 || this.currentTab === 1) {
          Button('+').fontSize(24).fontWeight(FontWeight.Bold)
            .fontColor('#282a36').backgroundColor('#50fa7b')
            .borderRadius(20).width(40).height(40)
            .onClick(() => { router.pushUrl({ url: 'pages/AddEditMemoPage' }); })
        }
      }
      .width('100%').height(56).padding({ left: 20, right: 20 }).backgroundColor('#21252b')

      // 内容区域
      if (this.isLoading) {
        Column() {
          LoadingProgress().width(40).height(40).color('#8be9fd')
          Text('加载中...').fontSize(14).fontColor('#5c6370').margin({ top: 12 })
        }
        .layoutWeight(1).justifyContent(FlexAlign.Center).backgroundColor('#282a36')
      } else {
        if (this.currentTab === 0) {
          this.AllMemosView()
        } else if (this.currentTab === 1) {
          this.UpcomingView()
        } else if (this.currentTab === 2) {
          this.EmotionStatsView()
        } else {
          this.ProfileView()
        }
      }

      // 底部导航栏
      Row() {
        this.TabItem('📝', '所有备忘', 0)
        this.TabItem('⏰', '即将触发', 1)
        this.TabItem('📊', '情绪统计', 2)
        this.TabItem('👤', '我的', 3)
      }
      .width('100%').height(60).backgroundColor('#21252b').justifyContent(FlexAlign.SpaceAround)
    }
    .width('100%').height('100%').backgroundColor('#282a36')
  }

  @Builder TabItem(icon: string, label: string, idx: number) {
    Column() {
      Text(icon).fontSize(22).opacity(this.currentTab === idx ? 1 : 0.4)
      Text(label).fontSize(11)
        .fontColor(this.currentTab === idx ? '#50fa7b' : '#5c6370')
        .fontWeight(this.currentTab === idx ? FontWeight.Bold : FontWeight.Normal)
        .margin({ top: 2 })
    }.onClick(() => { this.currentTab = idx; })
  }

  // ──── Tab 0: 所有备忘 ────
  @Builder AllMemosView() {
    if (this.memos.length === 0) {
      Column() {
        Text('📭').fontSize(48).margin({ bottom: 12 })
        Text('还没有备忘').fontSize(16).fontColor('#5c6370')
        Text('点击右上角 + 添加第一条').fontSize(13).fontColor('#3e4451').margin({ top: 4 })
      }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center).backgroundColor('#282a36')
    } else {
      List() {
        ForEach(this.memos, (item: MemoJson) => {
          ListItem() {
            Row() {
              Column().width(5).height('100%').borderRadius(3)
                .backgroundColor(SentimentService.getColor(item.emotion))
              Column() {
                Row() {
                  Text(item.title).fontSize(16).fontWeight(FontWeight.Medium).fontColor('#f8f8f2')
                    .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).layoutWeight(1)
                  Text(SentimentService.getEmoji(item.emotion)).fontSize(16)
                }.width('100%')
                if (item.location) {
                  Text('📍 ' + item.location).fontSize(12).fontColor('#5c6370').margin({ top: 4 })
                }
                Row() {
                  Text('⏰ ' + this.getCountdownText(item.remindAt)).fontSize(12)
                    .fontColor(this.isExpired(item.remindAt) ? '#ff6b6b' : '#61afef')
                  Blank()
                  Text(item.isCompleted ? '✅' : '⬜').fontSize(18)
                    .onClick(() => { this.handleToggle(item.id); })
                  Text('🗑️').fontSize(14).margin({ left: 12 })
                    .onClick(() => { this.handleDelete(item.id); })
                }.width('100%').margin({ top: 8 })
              }.layoutWeight(1).padding({ left: 12, right: 8, top: 4, bottom: 4 })
            }
            .width('100%').padding(12).backgroundColor('#2c313a').borderRadius(12)
            .margin({ left: 16, right: 16, top: 6, bottom: 6 })
          }
        })
      }.backgroundColor('#282a36').padding({ top: 4, bottom: 4 }).layoutWeight(1)
    }
  }

  getCountdownText(remindAt: string): string {
    const ms: number = new Date(remindAt).getTime() - Date.now();
    if (ms <= 0) return '已过期';
    const h: number = Math.floor(ms / 3600000);
    const m: number = Math.floor((ms % 3600000) / 60000);
    if (h > 24) return Math.floor(h / 24).toString() + '天后';
    return h.toString() + '小时' + m.toString() + '分';
  }

  isExpired(remindAt: string): boolean {
    return new Date(remindAt).getTime() - Date.now() <= 0;
  }

  async handleDelete(id: string): Promise<void> {
    await DatabaseService.deleteMemo(id);
    await this.loadMemos();
  }

  async handleToggle(id: string): Promise<void> {
    await DatabaseService.toggleComplete(id);
    await this.loadMemos();
  }

  // ──── Tab 1: 即将触发 ────
  @Builder UpcomingView() {
    if (this.getUpcomingMemos().length === 0) {
      Column() {
        Text('🎉').fontSize(48).margin({ bottom: 12 })
        Text('暂无即将触发的备忘').fontSize(15).fontColor('#5c6370')
        Text('即将到来的备忘将在此高亮显示').fontSize(12).fontColor('#3e4451').margin({ top: 4 })
      }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center).backgroundColor('#282a36')
    } else {
      List() {
        ForEach(this.getUpcomingMemos(), (item: MemoJson) => {
          ListItem() {
            Column() {
              Row() {
                Text('⏰').fontSize(20)
                Text(item.title).fontSize(17).fontWeight(FontWeight.Bold).fontColor('#f8f8f2')
                  .layoutWeight(1).margin({ left: 8 })
                Text(SentimentService.getEmoji(item.emotion)).fontSize(14)
              }.width('100%')
              Row() {
                Text('📍 ' + (item.location || '无')).fontSize(12).fontColor('#5c6370')
                Blank()
                Text(this.getUpcomingCountdown(item.remindAt)).fontSize(20)
                  .fontWeight(FontWeight.Bold).fontColor('#50fa7b').fontFamily('monospace')
              }.width('100%').margin({ top: 8 })
            }
            .width('100%').padding(16).backgroundColor('#2c313a').borderRadius(14)
            .border({ width: 1.5, color: '#ffb86c' })
            .margin({ left: 16, right: 16, top: 6, bottom: 6 })
          }
        })
      }.backgroundColor('#282a36').padding({ top: 4, bottom: 4 }).layoutWeight(1)
    }
  }

  getUpcomingMemos(): MemoJson[] {
    const now: number = Date.now();
    const result: MemoJson[] = [];
    for (const m of this.memos) {
      if (m.isCompleted) continue;
      const remindMs: number = new Date(m.remindAt).getTime();
      if (remindMs > now && remindMs <= now + 3600000) {
        result.push(m);
      }
    }
    return result.sort(
      (a: MemoJson, b: MemoJson): number =>
        new Date(a.remindAt).getTime() - new Date(b.remindAt).getTime()
    );
  }

  getUpcomingCountdown(remindAt: string): string {
    const ms: number = new Date(remindAt).getTime() - Date.now();
    if (ms <= 0) return '已过期';
    const m: number = Math.floor(ms / 60000);
    const s: number = Math.floor((ms % 60000) / 1000);
    return m.toString() + '分' + s.toString() + '秒';
  }

  // ──── Tab 2: 情绪统计 ────
  @Builder EmotionStatsView() {
    if (this.memos.length === 0) {
      Column() {
        Text('📊').fontSize(48).margin({ bottom: 12 })
        Text('暂无数据').fontSize(16).fontColor('#5c6370')
        Text('添加备忘后，情绪统计将在此展示').fontSize(12).fontColor('#3e4451').margin({ top: 4 })
      }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center).backgroundColor('#282a36')
    } else {
      Scroll() {
        Column() {
          Text('情绪分布').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#f8f8f2')
            .alignSelf(ItemAlign.Start).margin({ left: 16, top: 20, bottom: 16 })

          Row() {
            Column() {
              Column().width(60)
                .height(this.getEmotionStats().total > 0 ?
                  (this.getEmotionStats().positive / this.getEmotionStats().total) * 200 : 0)
                .backgroundColor('#50fa7b').borderRadius({ topLeft: 8, topRight: 8 })
              Text('😊 ' + this.getEmotionStats().positive.toString()).fontSize(14).fontColor('#f8f8f2')
                .margin({ top: 8 })
              Text('开心').fontSize(11).fontColor('#5c6370')
            }.alignItems(HorizontalAlign.Center)
            Column() {
              Column().width(60)
                .height(this.getEmotionStats().total > 0 ?
                  (this.getEmotionStats().neutral / this.getEmotionStats().total) * 200 : 0)
                .backgroundColor('#8be9fd').borderRadius({ topLeft: 8, topRight: 8 })
              Text('😐 ' + this.getEmotionStats().neutral.toString()).fontSize(14).fontColor('#f8f8f2')
                .margin({ top: 8 })
              Text('平静').fontSize(11).fontColor('#5c6370')
            }.alignItems(HorizontalAlign.Center)
            Column() {
              Column().width(60)
                .height(this.getEmotionStats().total > 0 ?
                  (this.getEmotionStats().negative / this.getEmotionStats().total) * 200 : 0)
                .backgroundColor('#6272a4').borderRadius({ topLeft: 8, topRight: 8 })
              Text('😞 ' + this.getEmotionStats().negative.toString()).fontSize(14).fontColor('#f8f8f2')
                .margin({ top: 8 })
              Text('低落').fontSize(11).fontColor('#5c6370')
            }.alignItems(HorizontalAlign.Center)
          }
          .width('100%').justifyContent(FlexAlign.SpaceEvenly).padding({ left: 16, right: 16 })

          Row() {
            Column() {
              Text(this.memos.length.toString()).fontSize(28).fontWeight(FontWeight.Bold).fontColor('#50fa7b')
              Text('总备忘数').fontSize(12).fontColor('#5c6370').margin({ top: 4 })
            }.width('48%').padding(20).backgroundColor('#2c313a').borderRadius(12)
            Column() {
              Text(this.getPositivePercent() + '%').fontSize(28).fontWeight(FontWeight.Bold).fontColor('#8be9fd')
              Text('正向占比').fontSize(12).fontColor('#5c6370').margin({ top: 4 })
            }.width('48%').padding(20).backgroundColor('#2c313a').borderRadius(12)
          }
          .width('100%').justifyContent(FlexAlign.SpaceBetween).padding({ left: 16, right: 16, top: 30 })

          Text('最近添加').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#f8f8f2')
            .alignSelf(ItemAlign.Start).margin({ left: 16, top: 30, bottom: 12 })

          ForEach(this.memos.slice(0, 5), (item: MemoJson) => {
            Row() {
              Text(SentimentService.getEmoji(item.emotion)).fontSize(16)
              Text(item.title).fontSize(14).fontColor('#abb2bf')
                .layoutWeight(1).margin({ left: 8 }).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
              Text(new Date(item.createdAt).toLocaleDateString()).fontSize(11).fontColor('#5c6370')
            }.width('100%').padding({ left: 16, right: 16, top: 8, bottom: 8 })
          })
        }.width('100%')
      }.backgroundColor('#282a36').layoutWeight(1)
    }
  }

  getEmotionStats(): EmotionStats {
    let positive: number = 0;
    let neutral: number = 0;
    let negative: number = 0;
    for (const m of this.memos) {
      if (m.emotion > 0.3) positive++;
      else if (m.emotion < -0.3) negative++;
      else neutral++;
    }
    const s: EmotionStats = { positive: positive, neutral: neutral, negative: negative, total: this.memos.length };
    return s;
  }

  getPositivePercent(): string {
    const stats: EmotionStats = this.getEmotionStats();
    if (stats.total === 0) return '0';
    return Math.round((stats.positive / stats.total) * 100).toString();
  }

  // ──── Tab 3: 个人中心 ────
  @Builder ProfileView() {
    Column() {
      Column() {
        Text('🧑‍💻').fontSize(56).margin({ bottom: 12 })
        Text(AppState.currentUser ? AppState.currentUser.email : '未登录')
          .fontSize(18).fontWeight(FontWeight.Medium).fontColor('#f8f8f2').margin({ bottom: 4 })
        Text('离线模式 · 数据安全').fontSize(12).fontColor('#5c6370')
      }
      .width('100%').padding({ top: 30, bottom: 30 }).backgroundColor('#21252b')

      List() {
        ListItem() {
          Row() {
            Text('🔑').fontSize(20)
            Text('修改密码').fontSize(15).fontColor('#f8f8f2').layoutWeight(1).margin({ left: 10 })
            Text('→').fontSize(16).fontColor('#5c6370')
          }.width('100%').padding(16)
          .onClick(() => { router.pushUrl({ url: 'pages/ChangePasswordPage' }); })
        }
        ListItem() {
          Row() {
            Text('📋').fontSize(20)
            Text('应用版本').fontSize(15).fontColor('#f8f8f2').layoutWeight(1).margin({ left: 10 })
            Text('v1.0.0').fontSize(13).fontColor('#5c6370')
          }.width('100%').padding(16)
        }
      }
      .layoutWeight(1).backgroundColor('#282a36')

      Button('退出登录')
        .width('90%').height(48).fontSize(15).fontWeight(FontWeight.Medium)
        .fontColor('#ff6b6b').backgroundColor('#2c313a').borderRadius(12)
        .border({ width: 1, color: '#ff6b6b' }).margin({ bottom: 20 })
        .onClick(() => { this.handleLogout(); })
    }
    .width('100%').layoutWeight(1).backgroundColor('#282a36')
  }
}

// 情绪统计数据类型
class EmotionStats {
  positive: number = 0;
  neutral: number = 0;
  negative: number = 0;
  total: number = 0;
}
