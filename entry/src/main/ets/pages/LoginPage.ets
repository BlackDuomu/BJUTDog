import { LoginRequest } from '../model/User'
import { ApiService } from '../network/ApiService'
import router from '@ohos.router'

@Entry
@Component
struct LoginPage {
  @State phone: string = ''
  @State password: string = ''
  @State showPassword: boolean = false
  @State isLoading: boolean = false
  @State phoneError: string = ''
  @State passwordError: string = ''

  build() {
    Column() {
      // 顶部背景
      this.TopBackground()

      // 登录表单
      this.LoginForm()

      // 底部链接
      this.BottomLinks()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder TopBackground() {
    Column() {
      Image($r('app.media.app_logo'))
        .width(80)
        .height(80)
        .margin({ top: 60, bottom: 20 })

      Text('北工大校园点餐')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .margin({ bottom: 8 })

      Text('美食触手可及')
        .fontSize(16)
        .fontColor('#CCFFFFFF')
    }
    .width('100%')
    .height(280)
    .backgroundColor('#FF6B35')
    .justifyContent(FlexAlign.Center)
  }

  @Builder LoginForm() {
    Column() {
      Text('登录')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ bottom: 40 })

      // 手机号输入
      Column() {
        Row() {
          Image($r('app.media.ic_phone'))
            .width(20)
            .height(20)
            .fillColor('#999999')
            .margin({ right: 12 })

          TextInput({ placeholder: '请输入手机号', text: this.phone })
            .layoutWeight(1)
            .backgroundColor(Color.Transparent)
            .border({ width: 0 })
            .fontSize(16)
            .placeholderColor('#999999')
            .type(InputType.PhoneNumber)
            .onChange((value: string) => {
              this.phone = value
              this.phoneError = ''
            })
        }
        .width('100%')
        .height(50)
        .padding({ left: 16, right: 16 })
        .backgroundColor(Color.White)
        .borderRadius(25)

        if (this.phoneError) {
          Text(this.phoneError)
            .fontSize(12)
            .fontColor('#FF4D4F')
            .margin({ top: 8, left: 16 })
        }
      }
      .width('100%')
      .margin({ bottom: 20 })

      // 密码输入
      Column() {
        Row() {
          Image($r('app.media.ic_lock'))
            .width(20)
            .height(20)
            .fillColor('#999999')
            .margin({ right: 12 })

          TextInput({ placeholder: '请输入密码', text: this.password })
            .layoutWeight(1)
            .backgroundColor(Color.Transparent)
            .border({ width: 0 })
            .fontSize(16)
            .placeholderColor('#999999')
            .type(this.showPassword ? InputType.Normal : InputType.Password)
            .onChange((value: string) => {
              this.password = value
              this.passwordError = ''
            })

          Image(this.showPassword ? $r('app.media.ic_eye_open') : $r('app.media.ic_eye_close'))
            .width(20)
            .height(20)
            .fillColor('#999999')
            .onClick(() => {
              this.showPassword = !this.showPassword
            })
        }
        .width('100%')
        .height(50)
        .padding({ left: 16, right: 16 })
        .backgroundColor(Color.White)
        .borderRadius(25)

        if (this.passwordError) {
          Text(this.passwordError)
            .fontSize(12)
            .fontColor('#FF4D4F')
            .margin({ top: 8, left: 16 })
        }
      }
      .width('100%')
      .margin({ bottom: 30 })

      // 登录按钮
      Button('登录')
        .width('100%')
        .height(50)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(Color.White)
        .backgroundColor(this.canLogin() ? '#FF6B35' : '#CCCCCC')
        .borderRadius(25)
        .enabled(this.canLogin() && !this.isLoading)
        .onClick(() => {
          this.login()
        })

      if (this.isLoading) {
        Row() {
          LoadingProgress()
            .width(20)
            .height(20)
            .color('#FF6B35')

          Text('登录中...')
            .fontSize(14)
            .fontColor('#666666')
            .margin({ left: 8 })
        }
        .margin({ top: 16 })
      }
    }
    .width('calc(100% - 64vp)')
    .margin({ left: 32, right: 32, top: -40 })
    .padding(32)
    .backgroundColor(Color.White)
    .borderRadius(16)
    .shadow({
      radius: 10,
      color: '#1A000000',
      offsetX: 0,
      offsetY: 4
    })
  }

  @Builder BottomLinks() {
    Column() {
      Row() {
        Text('忘记密码？')
          .fontSize(14)
          .fontColor('#666666')
          .onClick(() => {
            // 跳转到找回密码页面
          })

        Blank()

        Row() {
          Text('还没有账号？')
            .fontSize(14)
            .fontColor('#666666')

          Text('立即注册')
            .fontSize(14)
            .fontColor('#FF6B35')
            .onClick(() => {
              router.pushUrl({ url: 'pages/RegisterPage' })
            })
        }
      }
      .width('100%')
      .margin({ top: 30, bottom: 30 })
    }
    .width('calc(100% - 64vp)')
    .margin({ left: 32, right: 32 })
  }

  private isValidPhone(): boolean {
    const phoneRegex = /^1[3-9]\d{9}$/
    return phoneRegex.test(this.phone)
  }

  private canLogin(): boolean {
    return this.phone.length > 0 && this.password.length > 0
  }

  private validateForm(): boolean {
    let isValid = true

    // 验证手机号
    if (!this.phone) {
      this.phoneError = '请输入手机号'
      isValid = false
    } else if (!this.isValidPhone()) {
      this.phoneError = '请输入正确的手机号'
      isValid = false
    }

    // 验证密码
    if (!this.password) {
      this.passwordError = '请输入密码'
      isValid = false
    } else if (this.password.length < 6) {
      this.passwordError = '密码长度至少6位'
      isValid = false
    }

    return isValid
  }

  private async login() {
    if (!this.validateForm()) {
      return
    }

    try {
      this.isLoading = true

      const loginData: LoginRequest = {
        phone: this.phone,
        password: this.password
      }

      console.log('发送登录请求:', JSON.stringify(loginData))

      const result = await ApiService.login(loginData)

      console.log('登录响应:', JSON.stringify(result))

      if (result.code === 200) {
        // 保存token
        if (result.data && result.data.token) {
          ApiService.saveToken(result.data.token)
        }

        AlertDialog.show({
          title: '登录成功',
          message: '欢迎回来！',
          primaryButton: {
            value: '确定',
            action: () => {
              // 跳转到主页
              router.replaceUrl({ url: 'pages/MainPage' })
            }
          }
        })
      } else {
        console.error('登录失败，错误码:', result.code, '错误信息:', result.message)
        AlertDialog.show({
          title: '登录失败',
          message: result.message || '登录失败，请重试',
          primaryButton: {
            value: '确定',
            action: () => {}
          }
        })
      }
    } catch (error) {
      console.error('登录异常:', error)
      console.error('错误详情:', JSON.stringify(error))
      AlertDialog.show({
        title: '登录失败',
        message: '网络连接失败，请检查网络设置',
        primaryButton: {
          value: '确定',
          action: () => {}
        }
      })
    } finally {
      this.isLoading = false
    }
  }
}
