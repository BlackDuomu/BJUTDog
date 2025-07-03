import { RegisterRequest } from '../model/User'
import { ApiService } from '../network/ApiService'
import router from '@ohos.router'

@Entry
@Component
struct RegisterPage {
  @State phone: string = ''
  @State password: string = ''
  @State confirmPassword: string = ''
  @State nickname: string = ''
  @State verifyCode: string = ''
  @State showPassword: boolean = false
  @State showConfirmPassword: boolean = false
  @State isLoading: boolean = false
  @State countdown: number = 0
  @State phoneError: string = ''
  @State passwordError: string = ''
  @State confirmPasswordError: string = ''
  @State nicknameError: string = ''
  @State verifyCodeError: string = ''
  @State agreeTerms: boolean = false
  private timer: number = -1

  aboutToDisappear() {
    if (this.timer !== -1) {
      clearInterval(this.timer)
    }
  }

  build() {
    Column() {
      // 顶部导航
      this.TopNavigation()

      // 注册表单
      Scroll() {
        Column() {
          this.RegisterForm()
        }
      }
      .scrollBar(BarState.Off)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder TopNavigation() {
    Row() {
      Image($r('app.media.ic_back'))
        .width(24)
        .height(24)
        .fillColor('#333333')
        .onClick(() => {
          router.back()
        })

      Text('注册')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ left: 16 })

      Blank()
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor(Color.White)
  }

  @Builder RegisterForm() {
    Column() {
      Text('创建新账号')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ top: 40, bottom: 40 })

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

      // 验证码输入
      Column() {
        Row() {
          Image($r('app.media.ic_verify'))
            .width(20)
            .height(20)
            .fillColor('#999999')
            .margin({ right: 12 })

          TextInput({ placeholder: '请输入验证码', text: this.verifyCode })
            .layoutWeight(1)
            .backgroundColor(Color.Transparent)
            .border({ width: 0 })
            .fontSize(16)
            .placeholderColor('#999999')
            .type(InputType.Number)
            .maxLength(6)
            .onChange((value: string) => {
              this.verifyCode = value
              this.verifyCodeError = ''
            })

          Button(this.countdown > 0 ? `${this.countdown}s` : '获取验证码')
            .height(36)
            .fontSize(14)
            .fontColor(this.countdown > 0 ? '#999999' : '#FF6B35')
            .backgroundColor(Color.Transparent)
            .enabled(this.countdown === 0 && this.isValidPhone())
            .onClick(() => {
              this.sendVerifyCode()
            })
        }
        .width('100%')
        .height(50)
        .padding({ left: 16, right: 16 })
        .backgroundColor(Color.White)
        .borderRadius(25)

        if (this.verifyCodeError) {
          Text(this.verifyCodeError)
            .fontSize(12)
            .fontColor('#FF4D4F')
            .margin({ top: 8, left: 16 })
        }
      }
      .width('100%')
      .margin({ bottom: 20 })

      // 昵称输入
      Column() {
        Row() {
          Image($r('app.media.ic_user'))
            .width(20)
            .height(20)
            .fillColor('#999999')
            .margin({ right: 12 })

          TextInput({ placeholder: '请输入昵称', text: this.nickname })
            .layoutWeight(1)
            .backgroundColor(Color.Transparent)
            .border({ width: 0 })
            .fontSize(16)
            .placeholderColor('#999999')
            .onChange((value: string) => {
              this.nickname = value
              this.nicknameError = ''
            })
        }
        .width('100%')
        .height(50)
        .padding({ left: 16, right: 16 })
        .backgroundColor(Color.White)
        .borderRadius(25)

        if (this.nicknameError) {
          Text(this.nicknameError)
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

          TextInput({ placeholder: '请输入密码（至少6位）', text: this.password })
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
      .margin({ bottom: 20 })

      // 确认密码输入
      Column() {
        Row() {
          Image($r('app.media.ic_lock'))
            .width(20)
            .height(20)
            .fillColor('#999999')
            .margin({ right: 12 })

          TextInput({ placeholder: '请再次输入密码', text: this.confirmPassword })
            .layoutWeight(1)
            .backgroundColor(Color.Transparent)
            .border({ width: 0 })
            .fontSize(16)
            .placeholderColor('#999999')
            .type(this.showConfirmPassword ? InputType.Normal : InputType.Password)
            .onChange((value: string) => {
              this.confirmPassword = value
              this.confirmPasswordError = ''
            })

          Image(this.showConfirmPassword ? $r('app.media.ic_eye_open') : $r('app.media.ic_eye_close'))
            .width(20)
            .height(20)
            .fillColor('#999999')
            .onClick(() => {
              this.showConfirmPassword = !this.showConfirmPassword
            })
        }
        .width('100%')
        .height(50)
        .padding({ left: 16, right: 16 })
        .backgroundColor(Color.White)
        .borderRadius(25)

        if (this.confirmPasswordError) {
          Text(this.confirmPasswordError)
            .fontSize(12)
            .fontColor('#FF4D4F')
            .margin({ top: 8, left: 16 })
        }
      }
      .width('100%')
      .margin({ bottom: 30 })

      // 协议同意
      Row() {
        Checkbox({ name: 'agree', group: 'checkboxGroup' })
          .select(this.agreeTerms)
          .selectedColor('#FF6B35')
          .onChange((value: boolean) => {
            this.agreeTerms = value
          })

        Text('我已阅读并同意')
          .fontSize(14)
          .fontColor('#666666')
          .margin({ left: 8 })

        Text('《用户协议》')
          .fontSize(14)
          .fontColor('#FF6B35')
          .onClick(() => {
            // 打开用户协议
          })

        Text('和')
          .fontSize(14)
          .fontColor('#666666')

        Text('《隐私政策》')
          .fontSize(14)
          .fontColor('#FF6B35')
          .onClick(() => {
            // 打开隐私政策
          })
      }
      .width('100%')
      .margin({ bottom: 30 })

      // 注册按钮
      Button('注册')
        .width('100%')
        .height(50)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(Color.White)
        .backgroundColor(this.canRegister() ? '#FF6B35' : '#CCCCCC')
        .borderRadius(25)
        .enabled(this.canRegister() && !this.isLoading)
        .onClick(() => {
          this.register()
        })

      if (this.isLoading) {
        Row() {
          LoadingProgress()
            .width(20)
            .height(20)
            .color('#FF6B35')

          Text('注册中...')
            .fontSize(14)
            .fontColor('#666666')
            .margin({ left: 8 })
        }
        .margin({ top: 16 })
      }

      // 已有账号登录
      Row() {
        Text('已有账号？')
          .fontSize(14)
          .fontColor('#666666')

        Text('立即登录')
          .fontSize(14)
          .fontColor('#FF6B35')
          .onClick(() => {
            router.back()
          })
      }
      .margin({ top: 30, bottom: 40 })
    }
    .width('calc(100% - 64vp)')
    .margin({ left: 32, right: 32 })
  }

  private isValidPhone(): boolean {
    const phoneRegex = /^1[3-9]\d{9}$/
    return phoneRegex.test(this.phone)
  }

  private canRegister(): boolean {
    return this.phone.length > 0 &&
           this.verifyCode.length > 0 &&
           this.nickname.length > 0 &&
           this.password.length > 0 &&
           this.confirmPassword.length > 0 &&
           this.agreeTerms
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

    // 验证验证码
    if (!this.verifyCode) {
      this.verifyCodeError = '请输入验证码'
      isValid = false
    } else if (this.verifyCode.length !== 6) {
      this.verifyCodeError = '验证码应为6位数字'
      isValid = false
    }

    // 验证昵称
    if (!this.nickname) {
      this.nicknameError = '请输入昵称'
      isValid = false
    } else if (this.nickname.length < 2 || this.nickname.length > 20) {
      this.nicknameError = '昵称长度为2-20个字符'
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

    // 验证确认密码
    if (!this.confirmPassword) {
      this.confirmPasswordError = '请再次输入密码'
      isValid = false
    } else if (this.password !== this.confirmPassword) {
      this.confirmPasswordError = '两次输入的密码不一致'
      isValid = false
    }

    return isValid
  }

  private async sendVerifyCode() {
    if (!this.isValidPhone()) {
      this.phoneError = '请输入正确的手机号'
      return
    }

    try {
      // 调用发送验证码API
      // const result = await ApiService.sendVerifyCode(this.phone)

      // 模拟发送成功，开始倒计时
      this.startCountdown()

      // 显示成功提示
      AlertDialog.show({
        title: '提示',
        message: '验证码已发送，请注意查收',
        primaryButton: {
          value: '确定',
          action: () => {}
        }
      })
    } catch (error) {
      console.error('发送验证码失败:', error)
      AlertDialog.show({
        title: '发送失败',
        message: '验证码发送失败，请稍后重试',
        primaryButton: {
          value: '确定',
          action: () => {}
        }
      })
    }
  }

  private startCountdown() {
    this.countdown = 60
    this.timer = setInterval(() => {
      this.countdown--
      if (this.countdown <= 0) {
        clearInterval(this.timer)
        this.timer = -1
      }
    }, 1000)
  }

  private async register() {
    if (!this.validateForm()) {
      return
    }

    try {
      this.isLoading = true

      const registerData: RegisterRequest = {
        username: this.nickname, // 使用昵称作为用户名
        password: this.password,
        phone: this.phone,
        email: '' // 可选字段，暂时为空
      }

      console.log('发送注册请求:', registerData)

      const result = await ApiService.register(registerData)

      console.log('注册响应:', result)

      if (result.code === 200) {
        AlertDialog.show({
          title: '注册成功',
          message: '账号注册成功，请登录',
          primaryButton: {
            value: '去登录',
            action: () => {
              router.back()
            }
          }
        })
      } else {
        AlertDialog.show({
          title: '注册失败',
          message: result.message || '注册失败，请重试',
          primaryButton: {
            value: '确定',
            action: () => {}
          }
        })
      }
    } catch (error) {
      console.error('注册失败:', error)
      AlertDialog.show({
        title: '注册失败',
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

  private showErrorMessage(message: string) {
    AlertDialog.show({
      title: '注册失败',
      message: message,
      primaryButton: {
        value: '确定',
        action: () => {}
      }
    })
  }
}
