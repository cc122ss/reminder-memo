// 登录页面
import { router } from '@kit.ArkUI';
import { DatabaseService } from '../services/DatabaseService';
import { AppState } from '../common/Constants';
import { UserJson } from '../models/index';

@Entry
@Component
struct LoginPage {
  @State email: string = '';
  @State password: string = '';
  @State isLoading: boolean = false;
  @State errorMsg: string = '';

  async handleLogin(): Promise<void> {
    if (!this.email.trim() || !this.password.trim()) {
      this.errorMsg = '请输入邮箱和密码';
      return;
    }
    this.isLoading = true;
    this.errorMsg = '';

    const user: UserJson | null = await DatabaseService.login(this.email.trim(), this.password);
    if (user) {
      AppState.currentUser = user;
      router.replaceUrl({ url: 'pages/MainLayoutPage' });
    } else {
      this.errorMsg = '邮箱或密码错误';
    }
    this.isLoading = false;
  }

  build() {
    Column() {
      Column() {
        Text('🧠').fontSize(64).margin({ bottom: 16 })
        Text('智能备忘录').fontSize(28).fontWeight(FontWeight.Bold).fontColor('#50fa7b')
        Text('Smart Memo').fontSize(14).fontColor('#6272a4').margin({ top: 4 })
      }
      .width('100%').height('35%').justifyContent(FlexAlign.Center).backgroundColor('#21252b')

      Column() {
        Text('欢迎回来').fontSize(22).fontWeight(FontWeight.Medium).fontColor('#f8f8f2')
          .margin({ bottom: 24 }).alignSelf(ItemAlign.Start)

        TextInput({ placeholder: '请输入邮箱', text: this.email })
          .type(InputType.Normal).placeholderColor('#5c6370').backgroundColor('#2c313a')
          .height(50).borderRadius(12).fontSize(16).fontColor('#f8f8f2').margin({ bottom: 16 })
          .onChange((value: string) => { this.email = value; })

        TextInput({ placeholder: '请输入密码', text: this.password })
          .type(InputType.Password).placeholderColor('#5c6370').backgroundColor('#2c313a')
          .height(50).borderRadius(12).fontSize(16).fontColor('#f8f8f2').margin({ bottom: 8 })
          .onChange((value: string) => { this.password = value; })

        if (this.errorMsg) {
          Text(this.errorMsg).fontSize(13).fontColor('#ff6b6b').margin({ top: 8, bottom: 4 })
        }

        Button(this.isLoading ? '登录中...' : '登 录')
          .width('100%').height(50).fontSize(17).fontWeight(FontWeight.Bold)
          .fontColor('#282a36').borderRadius(12).margin({ top: 20 })
          .backgroundColor(this.isLoading ? '#3e4451' : '#50fa7b')
          .enabled(!this.isLoading)
          .onClick(() => { this.handleLogin(); })

        Row() {
          Text('没有账号？').fontSize(14).fontColor('#5c6370')
          Text('立即注册').fontSize(14).fontColor('#8be9fd')
            .onClick(() => { router.pushUrl({ url: 'pages/RegisterPage' }); })
        }.margin({ top: 20 }).justifyContent(FlexAlign.Center)
      }
      .width('100%').layoutWeight(1).padding({ left: 32, right: 32, top: 24 }).backgroundColor('#282a36')
    }
    .width('100%').height('100%').backgroundColor('#282a36')
  }
}
