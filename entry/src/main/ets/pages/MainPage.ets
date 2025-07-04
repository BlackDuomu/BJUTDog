import { HomePage } from './HomePage'
import { MenuPage } from './MenuPageNew'
import { RankPage } from './RankPage'
import { OrderPage } from './OrderPage'
import { MyPage } from './MyPage'
import { CartStore } from '../store/CartStore'
import router from '@ohos.router'

@Entry
@Component
struct MainPage {
  @State currentIndex: number = 0
  @State cartQuantity: number = 0
  private tabController: TabsController = new TabsController()
  private cartStore: CartStore = CartStore.getInstance()

  aboutToAppear() {
    // 监听购物车变化
    this.cartStore.addListener(() => {
      this.cartQuantity = this.cartStore.getTotalQuantity()
    })
    this.cartQuantity = this.cartStore.getTotalQuantity()
  }

  build() {
    Column() {
      // 主内容区域
      Tabs({
        barPosition: BarPosition.End,
        controller: this.tabController,
        index: this.currentIndex
      }) {
        TabContent() {
          HomePage()
        }
        .tabBar(this.TabBuilder('首页', 0, $r('app.media.ic_home_normal'), $r('app.media.ic_home_selected')))

        TabContent() {
          MenuPage()
        }
        .tabBar(this.TabBuilder('点餐', 1, $r('app.media.ic_menu_normal'), $r('app.media.ic_menu_selected')))

        TabContent() {
          RankPage()
        }
        .tabBar(this.TabBuilder('排行', 2, $r('app.media.ic_rank_normal'), $r('app.media.ic_rank_selected')))

        TabContent() {
          OrderPage()
        }
        .tabBar(this.TabBuilder('订单', 3, $r('app.media.ic_order_normal'), $r('app.media.ic_order_selected')))

        TabContent() {
          MyPage()
        }
        .tabBar(this.TabBuilder('我的', 4, $r('app.media.ic_profile_normal'), $r('app.media.ic_profile_selected')))
      }
      .vertical(false)
      .barHeight(60)
      .barBackgroundColor(Color.White)
      .onChange((index: number) => {
        this.currentIndex = index
      })

      // 购物车悬浮按钮
      if (this.cartQuantity > 0) {
        this.CartFloatButton()
      }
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

  @Builder CartFloatButton() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Button() {
        Row() {
          Image($r('app.media.ic_cart'))
            .width(20)
            .height(20)
            .fillColor(Color.White)

          Text(`${this.cartQuantity}`)
            .fontSize(14)
            .fontColor(Color.White)
            .margin({ left: 8 })
        }
      }
      .width(80)
      .height(40)
      .backgroundColor('#FF6B35')
      .borderRadius(20)
      .shadow({
        radius: 8,
        color: '#33FF6B35',
        offsetX: 0,
        offsetY: 4
      })
      .onClick(() => {
        router.pushUrl({
          url: 'pages/CartPage'
        })
      })
    }
    .width('100%')
    .height('100%')
    .padding({ right: 16, bottom: 80 })
    .zIndex(999)
  }
}
