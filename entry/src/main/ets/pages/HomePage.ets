import { Banner } from '../model/Banner'
import { Dish } from '../model/Dish'
import { ApiService } from '../network/ApiService'
import { CartStore } from '../store/CartStore'
import router from '@ohos.router'

@Entry
@Component
export struct HomePage {
  @State banners: Banner[] = []
  @State recommendDishes: Dish[] = []
  @State isLoading: boolean = true
  @State refreshing: boolean = false
  private cartStore: CartStore = CartStore.getInstance()

  // 定义本地轮播图数据
  private localBanners: Banner[] = [
    { id: 1, title: '美食节特惠', image: '', link: '/dish/list?category=特价', sort: 1, status: 1 },
    { id: 2, title: '新品上市', image: '', link: '/dish/list?category=新品', sort: 2, status: 1 },
    { id: 3, title: '今日推荐', image: '', link: '/dish/ranking', sort: 3, status: 1 }
  ]

  aboutToAppear() {
    this.loadData()
  }

  async loadData() {
    try {
      this.isLoading = true
      // 并行加载轮播图和推荐菜品
      const bannerPromise = ApiService.getBanners()
      const dishPromise = ApiService.getRecommendDishes()

      const bannerResult = await bannerPromise
      const dishResult = await dishPromise

      console.log('轮播图API响应:', JSON.stringify(bannerResult))  // 添加调试日志

      if (bannerResult.code === 200) {
        this.banners = bannerResult.data || []
        console.log('轮播图数据:', JSON.stringify(this.banners))  // 添加调试日志
      } else {
        console.error('获取轮播图失败:', bannerResult.message)
      }

      if (dishResult.code === 200) {
        this.recommendDishes = dishResult.data || []
      }
    } catch (error) {
      console.error('加载数据失败:', error)
    } finally {
      this.isLoading = false
      this.refreshing = false
    }
  }

  async onRefresh() {
    this.refreshing = true
    await this.loadData()
  }

  build() {
    Column() {
      if (this.isLoading && !this.refreshing) {
        this.LoadingView()
      } else {
        Refresh({ refreshing: this.refreshing, offset: 120, friction: 100 }) {
          Scroll() {
            Column() {
              // 轮播图
              this.BannerView()

              // 快捷功能区
              this.QuickActionView()

              // 推荐菜品标题
              Row() {
                Text('推荐菜品')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')

                Blank()

                Row() {
                  Text('查看更多')
                    .fontSize(14)
                    .fontColor('#FF6B35')

                  Text('>')
                    .fontSize(12)
                    .fontColor('#FF6B35')
                    .margin({ left: 4 })
                }
                .onClick(() => {
                  // 跳转到菜品列表页面
                  router.pushUrl({
                    url: 'pages/MenuPage'
                  })
                })
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 20, bottom: 12 })

              // 推荐菜品列表
              this.DishListView()
            }
          }
          .scrollBar(BarState.Off)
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
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder BannerView() {
    if (this.localBanners.length > 0) {
      Swiper() {
        ForEach(this.localBanners, (banner: Banner, index: number) => {
          // 直接根据索引使用对应的本地图片资源
          if (index === 0) {
            Image($r('app.media.banner1'))
              .width('100%')
              .height(180)
              .objectFit(ImageFit.Cover)
              .borderRadius(8)
              .onClick(() => {
                if (banner.link) {
                  console.log('点击轮播图:', banner.link)
                }
              })
          } else if (index === 1) {
            Image($r('app.media.banner2'))
              .width('100%')
              .height(180)
              .objectFit(ImageFit.Cover)
              .borderRadius(8)
              .onClick(() => {
                if (banner.link) {
                  console.log('点击轮播图:', banner.link)
                }
              })
          } else {
            Image($r('app.media.banner3'))
              .width('100%')
              .height(180)
              .objectFit(ImageFit.Cover)
              .borderRadius(8)
              .onClick(() => {
                if (banner.link) {
                  console.log('点击轮播图:', banner.link)
                }
              })
          }
        })
      }
      .width('calc(100% - 32vp)')
      .height(180)
      .margin({ left: 16, right: 16, top: 16 })
      .indicator(
        Indicator.dot()
          .itemWidth(8)
          .itemHeight(8)
          .selectedItemWidth(16)
          .selectedItemHeight(8)
          .color('#33FFFFFF')
          .selectedColor('#FFFFFF')
      )
      .loop(true)
      .autoPlay(true)
      .interval(3000)
      .duration(300)
    } else {
      // 显示无轮播图的提示
      Column() {
        Text('暂无轮播图')
          .fontSize(16)
          .fontColor('#999999')
      }
      .width('calc(100% - 32vp)')
      .height(180)
      .margin({ left: 16, right: 16, top: 16 })
      .backgroundColor('#F0F0F0')
      .borderRadius(8)
      .justifyContent(FlexAlign.Center)
    }
  }

  @Builder QuickActionView() {
    Row() {
      this.QuickActionItem('扫码点餐', $r('app.media.app_foreground'), () => {
        // 扫码点餐功能
      })

      this.QuickActionItem('外卖配送', $r('app.media.app_foreground'), () => {
        // 外卖配送功能
      })

      this.QuickActionItem('店内就餐', $r('app.media.app_foreground'), () => {
        // 店内就餐功能
      })

      this.QuickActionItem('会员中心', $r('app.media.app_foreground'), () => {
        // 会员中心功能
      })
    }
    .width('calc(100% - 32vp)')
    .height(80)
    .margin({ left: 16, right: 16, top: 16 })
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(8)
    .justifyContent(FlexAlign.SpaceAround)
  }

  @Builder QuickActionItem(title: string, icon: Resource, onClick: () => void) {
    Column() {
      Image(icon)
        .width(32)
        .height(32)
        .fillColor('#FF6B35')

      Text(title)
        .fontSize(12)
        .fontColor('#666666')
        .margin({ top: 8 })
    }
    .onClick(onClick)
  }

  @Builder DishListView() {
    Grid() {
      ForEach(this.recommendDishes, (dish: Dish) => {
        GridItem() {
          this.DishCard(dish)
        }
      })
    }
    .columnsTemplate('1fr 1fr')
    .rowsGap(12)
    .columnsGap(12)
    .padding({ left: 16, right: 16, bottom: 20 })
  }

  @Builder DishCard(dish: Dish) {
    Column() {
      Stack({ alignContent: Alignment.TopEnd }) {
        Image(dish.imageUrl || $r('app.media.app_foreground'))
          .width('100%')
          .height(120)
          .objectFit(ImageFit.Cover)
          .borderRadius({ topLeft: 8, topRight: 8 })

        // 热销标签
        if ((dish.sales || 0) > 100) {
          Text('热销')
            .fontSize(10)
            .fontColor(Color.White)
            .backgroundColor('#FF6B35')
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius({ topRight: 8, bottomLeft: 8 })
        }
      }

      Column() {
        Text(dish.name)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Text(dish.description || '')
          .fontSize(12)
          .fontColor('#666666')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 4 })
          .width('100%')

        Row() {
          Column() {
            Text(`¥${dish.price.toFixed(2)}`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B35')

            Row() {
              Text(`销量${dish.sales}`)
                .fontSize(10)
                .fontColor('#999999')

              Text('★')
                .fontSize(10)
                .fontColor('#FFD700')
                .margin({ left: 8 })

              Text(`${dish.rating}`)
                .fontSize(10)
                .fontColor('#999999')
            }
            .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)

          Blank()

          this.AddToCartButton(dish)
        }
        .width('100%')
        .margin({ top: 8 })
        .alignItems(VerticalAlign.Bottom)
      }
      .padding(12)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(8)
    .shadow({
      radius: 4,
      color: '#1A000000',
      offsetX: 0,
      offsetY: 2
    })
    .onClick(() => {
      // 跳转到菜品详情页
      this.navigateToDishDetail(dish.id)
    })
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
          this.cartStore.addToCart(dish.id, dish.name, dish.imageUrl || '', dish.price)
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
  }

  navigateToDishDetail(dishId: number) {
    router.pushUrl({
      url: 'pages/DishDetailPage',
      params: { dishId: dishId }
    })
  }
}
