// 修改密码页面
import { router } from '@kit.ArkUI';
import { DatabaseService } from '../services/DatabaseService';
import { AppState } from '../common/Constants';

@Entry
@Component
struct ChangePasswordPage {
  @State oldPassword: string = '';
  @State newPassword: string = '';
  @State confirmPassword: string = '';
  @State errorMsg: string = '';
  @State isLoading: boolean = false;

  async handleChange(): Promise<void> {
    this.errorMsg = '';
    if (!this.oldPassword || !this.newPassword) {
      this.errorMsg = '请填写所有字段';
      return;
    }
    if (this.newPassword.length < 6) {
      this.errorMsg = '新密码至少需要6位';
      return;
    }
    if (this.newPassword !== this.confirmPassword) {
      this.errorMsg = '两次新密码输入不一致';
      return;
    }
    this.isLoading = true;
    const userId: string = AppState.currentUser ? AppState.currentUser.id : '';
    const success: boolean = await DatabaseService.changePassword(userId, this.oldPassword, this.newPassword);
    if (success) {
      router.back();
    } else {
      this.errorMsg = '原密码错误';
    }
    this.isLoading = false;
  }

  build() {
    Column() {
      Row() {
        Text('←').fontSize(26).fontColor('#8be9fd').onClick(() => { router.back(); })
        Text('修改密码').fontSize(20).fontWeight(FontWeight.Bold).fontColor('#f8f8f2').margin({ left: 12 })
      }
      .width('100%').height(56).padding({ left: 16 }).backgroundColor('#21252b')

      Column() {
        TextInput({ placeholder: '请输入原密码', text: this.oldPassword })
          .type(InputType.Password).placeholderColor('#5c6370').backgroundColor('#2c313a')
          .height(50).borderRadius(12).fontSize(16).fontColor('#f8f8f2').margin({ bottom: 16 })
          .onChange((value: string) => { this.oldPassword = value; })

        TextInput({ placeholder: '请输入新密码（至少6位）', text: this.newPassword })
          .type(InputType.Password).placeholderColor('#5c6370').backgroundColor('#2c313a')
          .height(50).borderRadius(12).fontSize(16).fontColor('#f8f8f2').margin({ bottom: 16 })
          .onChange((value: string) => { this.newPassword = value; })

        TextInput({ placeholder: '请再次输入新密码', text: this.confirmPassword })
          .type(InputType.Password).placeholderColor('#5c6370').backgroundColor('#2c313a')
          .height(50).borderRadius(12).fontSize(16).fontColor('#f8f8f2').margin({ bottom: 12 })
          .onChange((value: string) => { this.confirmPassword = value; })

        if (this.errorMsg) {
          Text(this.errorMsg).fontSize(13).fontColor('#ff6b6b').margin({ top: 8, bottom: 4 })
        }

        Button(this.isLoading ? '修改中...' : '确认修改')
          .width('100%').height(50).fontSize(17).fontWeight(FontWeight.Bold)
          .fontColor('#282a36').borderRadius(12).margin({ top: 24 })
          .backgroundColor(this.isLoading ? '#3e4451' : '#50fa7b')
          .enabled(!this.isLoading)
          .onClick(() => { this.handleChange(); })
      }
      .layoutWeight(1).padding({ left: 32, right: 32, top: 40 }).backgroundColor('#282a36')
    }
    .width('100%').height('100%').backgroundColor('#282a36')
  }
}
