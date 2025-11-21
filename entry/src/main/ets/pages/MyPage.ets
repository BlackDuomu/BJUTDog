import { User } from '../model/User'
import { ApiService } from '../network/ApiService'
import router from '@ohos.router'

@Entry
@Component
export struct MyPage {
  @State userInfo: User | null = null
  @State isLoading: boolean = true
  @State isLoggedIn: boolean = false

  aboutToAppear() {
    this.checkLoginStatus()
  }

  async checkLoginStatus() {
    try {
      const token = AppStorage.Get('userToken') as string
      if (token) {
        this.isLoggedIn = true
        await this.loadUserInfo()
      } else {
        this.isLoggedIn = false
      }
    } catch (error) {
      console.error('检查登录状态失败:', error)
      this.isLoggedIn = false
    } finally {
      this.isLoading = false
    }
  }

  async loadUserInfo() {
    try {
      const result = await ApiService.getUserInfo()
      if (result.code === 200) {
        this.userInfo = result.data
      }
    } catch (error) {
      console.error('加载用户信息失败:', error)
    }
  }

  async logout() {
    try {
      await ApiService.logout()
      ApiService.clearToken()
      this.isLoggedIn = false
      this.userInfo = null

      // 跳转到登录页面
      router.replaceUrl({
        url: 'pages/LoginPage'
      })
    } catch (error) {
      console.error('退出登录失败:', error)
    }
  }

  build() {
    Column() {
      if (this.isLoading) {
        this.LoadingView()
      } else if (!this.isLoggedIn) {
        this.LoginPromptView()
      } else {
        Scroll() {
          Column() {
            // 用户信息卡片
            this.UserInfoCard()

            // 功能菜单
            this.MenuList()
          }
        }
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder UserInfoCard() {
    Column() {
      Row() {
        // 用户头像
        Image(this.userInfo?.avatar || $r('app.media.default_avatar'))
          .width(60)
          .height(60)
          .borderRadius(30)
          .objectFit(ImageFit.Cover)

        Column() {
          Text(this.userInfo?.nickname || this.userInfo?.username || '用户')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')

          Text(this.userInfo?.phone || '')
            .fontSize(14)
            .fontColor('#666666')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 16 })

        Blank()

        Image($r('app.media.ic_arrow_right'))
          .width(16)
          .height(16)
          .fillColor('#999999')
      }
      .width('100%')
      .padding(20)
      .onClick(() => {
        // 跳转到个人信息编辑页面
        router.pushUrl({
          url: 'pages/ProfileEditPage'
        })
      })
    }
    .width('calc(100% - 32vp)')
    .margin({ left: 16, right: 16, top: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder MenuList() {
    Column() {
      this.MenuItemWithEmoji('个人信息', '👤', () => {
        router.pushUrl({ url: 'pages/ProfileEditPage' })
      })

      this.MenuItemWithEmoji('运动报告', '📊', () => {
        router.pushUrl({ url: 'pages/WorkoutReportPage' })
      })

      this.MenuItemWithEmoji('修改目标', '🎯', () => {
        router.pushUrl({ url: 'pages/GoalsPage' })
      })

      Button('退出登录')
        .width('calc(100% - 64vp)')
        .height(48)
        .fontSize(16)
        .fontColor('#FF4D4F')
        .backgroundColor(Color.White)
        .borderRadius(24)
        .margin({ left: 32, right: 32, top: 20 })
        .onClick(() => {
          this.showLogoutDialog()
        })
    }
    .margin({ top: 16 })
  }

  @Builder MenuItem(title: string, icon: Resource, onClick: () => void) {
    Row() {
      Image(icon)
        .width(24)
        .height(24)
        .fillColor('#666666')

      Text(title)
        .fontSize(16)
        .fontColor('#333333')
        .margin({ left: 16 })

      Blank()

      Image($r('app.media.ic_arrow_right'))
        .width(16)
        .height(16)
        .fillColor('#999999')
    }
    .width('100%')
    .height(56)
    .padding({ left: 20, right: 20 })
    .backgroundColor(Color.White)
    .onClick(onClick)
  }

  @Builder MenuItemWithEmoji(title: string, emoji: string, onClick: () => void) {
    Row() {
      Text(emoji)
        .fontSize(24)
        .width(24)
        .height(24)

      Text(title)
        .fontSize(16)
        .fontColor('#333333')
        .margin({ left: 16 })

      Blank()

      Text('›')
        .fontSize(24)
        .fontColor('#999999')
    }
    .width('100%')
    .height(56)
    .padding({ left: 20, right: 20 })
    .backgroundColor(Color.White)
    .onClick(onClick)
  }

  @Builder LoginPromptView() {
    Column() {
      Image($r('app.media.ic_user_placeholder'))
        .width(100)
        .height(100)
        .opacity(0.6)

      Text('请先登录')
        .fontSize(18)
        .fontColor('#666666')
        .margin({ top: 16 })

      Button('立即登录')
        .width(120)
        .height(40)
        .fontSize(16)
        .fontColor(Color.White)
        .backgroundColor('#FF6B35')
        .borderRadius(20)
        .margin({ top: 24 })
        .onClick(() => {
          router.pushUrl({
            url: 'pages/LoginPage'
          })
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder LoadingView() {
    Column() {
      LoadingProgress()
        .width(40)
        .height(40)
        .color('#FF6B35')

      Text('加载中...')
        .fontSize(14)
        .fontColor('#666666')
        .margin({ top: 8 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  private showLogoutDialog() {
    AlertDialog.show({
      title: '提示',
      message: '确定要退出登录吗？',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '确定',
        fontColor: '#FF4D4F',
        action: () => {
          this.logout()
        }
      }
    })
  }
}
