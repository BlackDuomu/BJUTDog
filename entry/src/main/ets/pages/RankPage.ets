import { Dish } from '../model/Dish'
import { ApiService } from '../network/ApiService'
import { CartStore } from '../store/CartStore'
import router from '@ohos.router'

@Entry
@Component
export struct RankPage {
  @State rankDishes: Dish[] = []
  @State isLoading: boolean = true
  @State refreshing: boolean = false
  @State selectedTab: number = 0
  private cartStore: CartStore = CartStore.getInstance()
  private tabTitles: string[] = ['销量排行', '评分排行', '收藏排行']

  aboutToAppear() {
    this.loadRankData()
  }

  async loadRankData() {
    try {
      this.isLoading = true
      const result = await ApiService.getDishRank()

      if (result.code === 200) {
        this.rankDishes = result.data || []
      }
    } catch (error) {
      console.error('加载排行数据失败:', error)
    } finally {
      this.isLoading = false
      this.refreshing = false
    }
  }

  async onRefresh() {
    this.refreshing = true
    await this.loadRankData()
  }

  onTabChange(index: number) {
    this.selectedTab = index
    // 根据不同tab加载不同排行数据
    this.loadRankData()
  }

  build() {
    Column() {
      // 顶部标题栏
      this.TitleBar()

      // Tab栏
      this.TabBar()

      // 排行内容
      if (this.isLoading && !this.refreshing) {
        this.LoadingView()
      } else {
        this.RankContent()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder TitleBar() {
    Row() {
      Text('热销排行榜')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      Blank()

      Image($r('app.media.ic_trophy'))
        .width(24)
        .height(24)
        .fillColor('#FFD700')
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor(Color.White)
  }

  @Builder TabBar() {
    Row() {
      ForEach(this.tabTitles, (title: string, index: number) => {
        Column() {
          Text(title)
            .fontSize(16)
            .fontColor(this.selectedTab === index ? '#FF6B35' : '#666666')
            .fontWeight(this.selectedTab === index ? FontWeight.Medium : FontWeight.Normal)

          if (this.selectedTab === index) {
            Divider()
              .width(40)
              .height(3)
              .color('#FF6B35')
              .margin({ top: 8 })
          }
        }
        .layoutWeight(1)
        .height(48)
        .justifyContent(FlexAlign.Center)
        .onClick(() => this.onTabChange(index))
      })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .margin({ bottom: 8 })
  }

  @Builder RankContent() {
    Refresh({ refreshing: this.refreshing, offset: 120, friction: 100 }) {
      List() {
        ForEach(this.rankDishes, (dish: Dish, index: number) => {
          ListItem() {
            this.RankItem(dish, index + 1)
          }
        })
      }
      .backgroundColor(Color.White)
      .divider({
        strokeWidth: 1,
        color: '#F0F0F0',
        startMargin: 70,
        endMargin: 16
      })
    }
    .onStateChange((refreshStatus: RefreshStatus) => {
      if (refreshStatus === RefreshStatus.Refresh) {
        this.onRefresh()
      }
    })
    .onRefreshing(() => {
      this.onRefresh()
    })
  }

  @Builder RankItem(dish: Dish, rank: number) {
    Row() {
      // 排名
      this.RankNumber(rank)

      // 菜品图片
      Image(dish.imageUrl || $r('app.media.default_dish'))
        .width(60)
        .height(60)
        .objectFit(ImageFit.Cover)
        .borderRadius(8)
        .margin({ left: 12 })

      // 菜品信息
      Column() {
        Text(dish.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Row() {
          Text(`¥${dish.price.toFixed(2)}`)
            .fontSize(14)
            .fontColor('#FF6B35')
            .fontWeight(FontWeight.Medium)

          Text(`销量${dish.sales}`)
            .fontSize(12)
            .fontColor('#999999')
            .margin({ left: 12 })

          Text('★')
            .fontSize(12)
            .fontColor('#FFD700')
            .margin({ left: 12 })

          Text(`${dish.rating}`)
            .fontSize(12)
            .fontColor('#999999')
            .margin({ left: 2 })
        }
        .margin({ top: 8 })
        .width('100%')
      }
      .layoutWeight(1)
      .margin({ left: 12 })
      .alignItems(HorizontalAlign.Start)

      // 添加购物车按钮
      this.AddToCartButton(dish)
    }
    .width('100%')
    .height(80)
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      // 跳转到菜品详情
      router.pushUrl({
        url: 'pages/DishDetailPage',
        params: { dishId: dish.id }
      })
    })
  }

  @Builder RankNumber(rank: number) {
    if (rank <= 3) {
      Stack() {
        Image(rank === 1 ? $r('app.media.ic_rank_1') :
          rank === 2 ? $r('app.media.ic_rank_2') : $r('app.media.ic_rank_3'))
          .width(32)
          .height(32)

        Text(`${rank}`)
          .fontSize(14)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
      }
    } else {
      Text(`${rank}`)
        .fontSize(16)
        .fontColor('#666666')
        .fontWeight(FontWeight.Medium)
        .width(32)
        .height(32)
        .textAlign(TextAlign.Center)
        .backgroundColor('#F0F0F0')
        .borderRadius(16)
    }
  }

  @Builder AddToCartButton(dish: Dish) {
    if (this.cartStore.getDishQuantity(dish.id) === 0) {
      Button('+')
        .width(28)
        .height(28)
        .fontSize(16)
        .fontColor(Color.White)
        .backgroundColor('#FF6B35')
        .borderRadius(14)
        .onClick(() => {
          this.cartStore.addToCart(dish.id, dish.name, dish.imageUrl, dish.price)
        })
    } else {
      Row() {
        Button('-')
          .width(24)
          .height(24)
          .fontSize(14)
          .fontColor('#FF6B35')
          .backgroundColor(Color.White)
          .border({ width: 1, color: '#FF6B35' })
          .borderRadius(12)
          .onClick(() => {
            this.cartStore.updateQuantity(dish.id, this.cartStore.getDishQuantity(dish.id) - 1)
          })

        Text(`${this.cartStore.getDishQuantity(dish.id)}`)
          .fontSize(14)
          .fontColor('#333333')
          .margin({ left: 8, right: 8 })
          .minFontSize(12)

        Button('+')
          .width(24)
          .height(24)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .borderRadius(12)
          .onClick(() => {
            this.cartStore.updateQuantity(dish.id, this.cartStore.getDishQuantity(dish.id) + 1)
          })
      }
    }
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
    .backgroundColor(Color.White)
  }
}
