// 注册页面
import { router } from '@kit.ArkUI';
import { DatabaseService } from '../services/DatabaseService';
import { UserJson } from '../models/index';

@Entry
@Component
struct RegisterPage {
  @State email: string = '';
  @State password: string = '';
  @State confirmPassword: string = '';
  @State isLoading: boolean = false;
  @State errorMsg: string = '';

  async handleRegister(): Promise<void> {
    if (!this.email.trim() || !this.password.trim()) {
      this.errorMsg = '请填写所有字段';
      return;
    }
    if (!this.email.includes('@') || !this.email.includes('.')) {
      this.errorMsg = '请输入有效的邮箱地址';
      return;
    }
    if (this.password.length < 6) {
      this.errorMsg = '密码至少需要6位';
      return;
    }
    if (this.password !== this.confirmPassword) {
      this.errorMsg = '两次密码输入不一致';
      return;
    }
    this.isLoading = true;
    this.errorMsg = '';
    const user: UserJson | null = await DatabaseService.register(this.email.trim(), this.password);
    if (user) {
      router.back();
    } else {
      this.errorMsg = '该邮箱已被注册';
    }
    this.isLoading = false;
  }

  build() {
    Column() {
      Row() {
        Text('←').fontSize(28).fontColor('#8be9fd').onClick(() => { router.back(); })
        Text('创建账号').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#f8f8f2').margin({ left: 12 })
      }
      .width('100%').padding({ left: 16, top: 40, bottom: 30 }).backgroundColor('#21252b')

      Column() {
        TextInput({ placeholder: '请输入邮箱', text: this.email })
          .type(InputType.Email).placeholderColor('#5c6370').backgroundColor('#2c313a')
          .height(50).borderRadius(12).fontSize(16).fontColor('#f8f8f2').margin({ bottom: 16 })
          .onChange((value: string) => { this.email = value; })

        TextInput({ placeholder: '请输入密码（至少6位）', text: this.password })
          .type(InputType.Password).placeholderColor('#5c6370').backgroundColor('#2c313a')
          .height(50).borderRadius(12).fontSize(16).fontColor('#f8f8f2').margin({ bottom: 16 })
          .onChange((value: string) => { this.password = value; })

        TextInput({ placeholder: '请再次输入密码', text: this.confirmPassword })
          .type(InputType.Password).placeholderColor('#5c6370').backgroundColor('#2c313a')
          .height(50).borderRadius(12).fontSize(16).fontColor('#f8f8f2').margin({ bottom: 8 })
          .onChange((value: string) => { this.confirmPassword = value; })

        if (this.errorMsg) {
          Text(this.errorMsg).fontSize(13).fontColor('#ff6b6b').margin({ top: 8, bottom: 4 })
        }

        Button(this.isLoading ? '注册中...' : '注 册')
          .width('100%').height(50).fontSize(17).fontWeight(FontWeight.Bold)
          .fontColor('#282a36').borderRadius(12).margin({ top: 24 })
          .backgroundColor(this.isLoading ? '#3e4451' : '#50fa7b')
          .enabled(!this.isLoading)
          .onClick(() => { this.handleRegister(); })
      }
      .layoutWeight(1).padding({ left: 32, right: 32, top: 30 }).backgroundColor('#282a36')
    }
    .width('100%').height('100%').backgroundColor('#282a36')
  }
}
