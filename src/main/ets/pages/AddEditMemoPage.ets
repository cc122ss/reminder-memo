// 添加 / 编辑备忘页面
import { router } from '@kit.ArkUI';
import { DatabaseService } from '../services/DatabaseService';
import { NlpService } from '../services/NlpService';
import { SentimentService } from '../services/SentimentService';
import { NotificationService } from '../services/NotificationService';
import { AppState } from '../common/Constants';
import { MemoModel, ParsedResult } from '../models/index';

@Entry
@Component
struct AddEditMemoPage {
  @State inputText: string = '';
  @State title: string = '';
  @State location: string = '';
  @State parsedTime: string = '';
  @State emotionScore: number = 0;
  @State emotionLabel: string = '平静';
  @State isParsed: boolean = false;
  @State isSaving: boolean = false;

  handleParse(): void {
    if (!this.inputText.trim()) return;
    const result: ParsedResult = NlpService.parse(this.inputText);
    this.title = result.title;
    this.location = result.location;
    this.parsedTime = result.time;
    this.isParsed = true;
    this.emotionScore = SentimentService.analyze(this.inputText);
    this.emotionLabel = SentimentService.getLabel(this.emotionScore);
  }

  async handleSave(): Promise<void> {
    if (!this.title.trim()) {
      this.title = this.inputText.trim() || '备忘';
    }
    if (!this.parsedTime) {
      this.parsedTime = new Date(Date.now() + 3600000).toISOString();
    }
    this.isSaving = true;

    const memo: MemoModel = new MemoModel();
    memo.userId = AppState.currentUser ? AppState.currentUser.id : '';
    memo.title = this.title.trim();
    memo.content = this.inputText.trim();
    memo.location = this.location.trim();
    memo.remindAt = this.parsedTime;
    memo.emotion = this.emotionScore;
    memo.emotionLabel = SentimentService.getEmoji(this.emotionScore);

    await DatabaseService.addMemo(memo);

    const triggerMs: number = new Date(this.parsedTime).getTime();
    if (triggerMs > Date.now()) {
      const locText: string = memo.location ? '📍 ' + memo.location : '到时间了！';
      await NotificationService.scheduleNotification(memo.title, locText, triggerMs, memo.id);
    }
    this.isSaving = false;

    router.back();
  }

  build() {
    Column() {
      Row() {
        Text('←').fontSize(26).fontColor('#8be9fd')
          .onClick(() => { router.back(); })
        Text('新建备忘').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#f8f8f2').margin({ left: 12 })
        Blank()
        Button(this.isSaving ? '保存中...' : '保存')
          .fontSize(14).fontWeight(FontWeight.Medium).fontColor('#282a36')
          .backgroundColor(this.isSaving ? '#3e4451' : '#50fa7b').borderRadius(8).height(36)
          .enabled(!this.isSaving)
          .onClick(() => { this.handleSave(); })
      }
      .width('100%').height(56).padding({ left: 16, right: 16 }).backgroundColor('#21252b')

      Scroll() {
        Column() {
          Text('输入一句话描述你的备忘').fontSize(14).fontColor('#5c6370')
            .alignSelf(ItemAlign.Start).margin({ top: 20, bottom: 8 })

          TextArea({
            placeholder: '例如：明天下午3点在软件园开会，心情有点紧张',
            text: this.inputText
          })
            .placeholderColor('#3e4451').backgroundColor('#2c313a').height(120)
            .fontSize(16).fontColor('#f8f8f2').borderRadius(12).padding(14)
            .onChange((value: string) => { this.inputText = value; })

          Button('🔍 智能解析')
            .width('100%').height(44).fontSize(15).fontWeight(FontWeight.Medium)
            .fontColor('#282a36').backgroundColor('#8be9fd').borderRadius(10).margin({ top: 12 })
            .enabled(this.inputText.trim().length > 0)
            .onClick(() => { this.handleParse(); })

          if (this.isParsed) {
            Column() {
              Text('解析结果').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#f8f8f2')
                .alignSelf(ItemAlign.Start).margin({ top: 20, bottom: 12 })

              Row() {
                Text('📝 标题').fontSize(13).fontColor('#abb2bf').width(60)
                TextInput({ text: this.title })
                  .backgroundColor('#2c313a').height(44).fontSize(15).fontColor('#f8f8f2')
                  .borderRadius(8).layoutWeight(1)
                  .onChange((value: string) => { this.title = value; })
              }.margin({ bottom: 10 })

              Row() {
                Text('⏰ 时间').fontSize(13).fontColor('#abb2bf').width(60)
                Text(this.parsedTime ? new Date(this.parsedTime).toLocaleString() : '未设置')
                  .fontSize(14).fontColor('#61afef').layoutWeight(1)
              }.margin({ bottom: 10 })

              Row() {
                Text('📍 地点').fontSize(13).fontColor('#abb2bf').width(60)
                TextInput({ text: this.location, placeholder: '（可手动修改）' })
                  .backgroundColor('#2c313a').height(44).fontSize(15).fontColor('#f8f8f2')
                  .borderRadius(8).layoutWeight(1)
                  .onChange((value: string) => { this.location = value; })
              }.margin({ bottom: 14 })

              Row() {
                Text('❤️ 情绪').fontSize(13).fontColor('#abb2bf').width(60)
                Row() {
                  Text(SentimentService.getEmoji(this.emotionScore)).fontSize(18)
                  Text(this.emotionLabel).fontSize(14).fontColor('#f8f8f2').margin({ left: 6 })
                  Column().width(12).height(12).borderRadius(6)
                    .backgroundColor(SentimentService.getColor(this.emotionScore)).margin({ left: 8 })
                }
              }
            }
            .width('100%').padding(16).backgroundColor('#21252b').borderRadius(14).margin({ top: 10 })
          }
        }
        .padding({ left: 16, right: 16, bottom: 30 })
      }
      .layoutWeight(1).backgroundColor('#282a36')
    }
    .width('100%').height('100%').backgroundColor('#282a36')
  }
}
