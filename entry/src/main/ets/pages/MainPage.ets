import { WorkoutDashboardPage } from './WorkoutDashboardPage'
import { DeviceManagePage } from './DeviceManagePage'
import { MyPage } from './MyPage'

@Entry
@Component
struct MainPage {
  @State currentIndex: number = 0
  private tabController: TabsController = new TabsController()

  build() {
    Column() {
      // 主内容区域
      Tabs({
        barPosition: BarPosition.End,
        controller: this.tabController,
        index: this.currentIndex
      }) {
        TabContent() {
          WorkoutDashboardPage()
        }
        .tabBar(this.TabBuilder('运动', 0, $r('app.media.ic_home_normal'), $r('app.media.ic_home_selected')))

        TabContent() {
          DeviceManagePage()
        }
        .tabBar(this.TabBuilder('设备', 1, $r('app.media.ic_menu_normal'), $r('app.media.ic_menu_selected')))

        TabContent() {
          MyPage()
        }
        .tabBar(this.TabBuilder('我的', 2, $r('app.media.ic_profile_normal'), $r('app.media.ic_profile_selected')))
      }
      .vertical(false)
      .barHeight(60)
      .barBackgroundColor(Color.White)
      .onChange((index: number) => {
        this.currentIndex = index
        if (index === 0) {
          const currentRefresh = (AppStorage.Get('workout_dashboard_refresh') as number) || 0
          AppStorage.SetOrCreate('workout_dashboard_refresh', currentRefresh + 1)
        }
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder TabBuilder(title: string, index: number, normalIcon: Resource, selectedIcon: Resource) {
    Column() {
      Image(this.currentIndex === index ? selectedIcon : normalIcon)
        .width(24)
        .height(24)
        .margin({ bottom: 4 })

      Text(title)
        .fontSize(12)
        .fontColor(this.currentIndex === index ? '#FF6B35' : '#999999')
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Normal)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.currentIndex = index
      this.tabController.changeIndex(index)
    })
  }
}
