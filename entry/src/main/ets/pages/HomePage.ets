import { Banner } from '../model/Banner'
import { Dish } from '../model/Dish'
import { ApiService } from '../network/ApiService'
import { CartStore } from '../store/CartStore'
import router from '@ohos.router'
import promptAction from '@ohos.promptAction'

@Entry
@Component
export struct HomePage {
  @State banners: Banner[] = []
  @State recommendDishes: Dish[] = []
  @State isLoading: boolean = true
  @State refreshing: boolean = false
  @State cartUpdateTrigger: number = 0  // 添加触发器状态，用于强制UI更新
  private cartStore: CartStore = CartStore.getInstance()

  // 定义本地轮播图数据
  private localBanners: Banner[] = [
    { id: 1, title: '美食节特惠', image: '', link: '/dish/list?category=特价', sort: 1, status: 1 },
    { id: 2, title: '新品上市', image: '', link: '/dish/list?category=新品', sort: 2, status: 1 },
    { id: 3, title: '今日推荐', image: '', link: '/dish/ranking', sort: 3, status: 1 }
  ]

  aboutToAppear() {
    this.loadData()
    // 监听购物车变化
    this.cartStore.addListener(() => {
      this.cartUpdateTrigger = Date.now()
    })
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

      // 处理推荐菜品数据
      if (dishResult.code === 200 && dishResult.data && dishResult.data.length > 0) {
        this.recommendDishes = dishResult.data
        console.log('从API获取推荐菜品成功:', dishResult.data.length, '道菜')
      } else {
        console.log('API无数据，使用模拟推荐菜品数据')
        // 如果API没有返回数据，使用模拟数据
        this.recommendDishes = this.getMockRecommendDishes()
      }
    } catch (error) {
      console.error('加载数据失败:', error)
      console.log('使用模拟推荐菜品数据')
      // 如果API调用失败，使用模拟数据
      this.recommendDishes = this.getMockRecommendDishes()
    } finally {
      this.isLoading = false
      this.refreshing = false
    }
  }

  // 获取模拟推荐菜品数据
  getMockRecommendDishes(): Dish[] {
    return [
      {
        id: 1,
        name: '红烧肉',
        price: 28.0,
        imageUrl: $r('app.media.hongshaorou'),
        description: '肥而不腻的经典红烧肉，色泽红亮，口感软糯',
        categoryId: 1,
        sales: 1250,
        rating: 4.8,
        favorites: 520
      },
      {
        id: 2,
        name: '宫保鸡丁',
        price: 25.0,
        imageUrl: $r('app.media.gongbaojiding'),
        description: '川菜经典，香辣可口，鸡丁嫩滑配花生米',
        categoryId: 1,
        sales: 980,
        rating: 4.7,
        favorites: 430
      },
      {
        id: 3,
        name: '麻婆豆腐',
        price: 18.0,
        imageUrl: $r('app.media.mapodoufu'),
        description: '麻辣鲜香的四川名菜，嫩滑豆腐配香辣肉沫',
        categoryId: 1,
        sales: 850,
        rating: 4.6,
        favorites: 380
      },
      {
        id: 4,
        name: '糖醋里脊',
        price: 26.0,
        imageUrl: $r('app.media.tangculiji'),
        description: '酸甜可口，老少皆宜，外酥内嫩',
        categoryId: 1,
        sales: 720,
        rating: 4.9,
        favorites: 450
      },
      {
        id: 5,
        name: '西红柿鸡蛋',
        price: 15.0,
        imageUrl: $r('app.media.xihongshijidan'),
        description: '经典家常菜，酸甜开胃，营养丰富',
        categoryId: 1,
        sales: 890,
        rating: 4.5,
        favorites: 350
      },
      {
        id: 6,
        name: '蒜蓉白菜',
        price: 12.0,
        imageUrl: $r('app.media.suanrongbaicai'),
        description: '清爽素菜，营养健康，蒜香浓郁',
        categoryId: 2,
        sales: 580,
        rating: 4.4,
        favorites: 280
      }
    ]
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
                    url: 'pages/MenuPageNew'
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
      this.QuickActionItem('扫码点餐', $r('app.media.app_qr'), () => {
        // 扫码点餐功能
      })

      this.QuickActionItem('外卖配送', $r('app.media.app_delivery'), () => {
        // 外卖配送功能
      })

      this.QuickActionItem('店内就餐', $r('app.media.app_eatin'), () => {
        // 跳转到MenuPage
        router.pushUrl({
          url: 'pages/MenuPageNew'
        })
      })

      this.QuickActionItem('会员中心', $r('app.media.app_vip'), () => {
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
      // 初始状态：只显示加号按钮 - 缩小尺寸适合卡片布局
      Stack() {
        Circle({ width: 22, height: 22 })
          .fill('#FF6B35')
          .shadow({
            radius: 2,
            color: '#4DFF6B35',
            offsetX: 0,
            offsetY: 1
          })

        Text('+')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .onClick(() => {
        this.cartStore.addToCart(dish.id, dish.name, dish.imageUrl || $r('app.media.app_foreground'), dish.price)
        try {
          promptAction.showToast({
            message: `${dish.name} 已加入购物车`,
            duration: 1000
          })
        } catch (error) {
          console.log('Toast显示失败:', error)
        }
      })
    } else {
      // 已添加状态：显示减号、数量、加号组合 - 紧凑设计
      Row({ space: 3 }) {
        // 减号按钮
        Stack() {
          Circle({ width: 18, height: 18 })
            .fill(Color.White)
            .stroke('#FF6B35')
            .strokeWidth(1.5)
            .shadow({
              radius: 1,
              color: '#1AFF6B35',
              offsetX: 0,
              offsetY: 1
            })

          Text('−')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF6B35')
        }
        .onClick(() => {
          const currentQuantity = this.cartStore.getDishQuantity(dish.id)
          if (currentQuantity > 1) {
            this.cartStore.updateQuantity(dish.id, currentQuantity - 1)
          } else {
            this.cartStore.removeFromCart(dish.id)
          }
        })

        // 数量显示 - 紧凑尺寸
        Text(`${this.cartStore.getDishQuantity(dish.id)}`)
          .fontSize(11)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .textAlign(TextAlign.Center)
          .width(16)
          .height(18)
          .backgroundColor('#F8F8F8')
          .borderRadius(2)

        // 加号按钮
        Stack() {
          Circle({ width: 18, height: 18 })
            .fill('#FF6B35')
            .shadow({
              radius: 2,
              color: '#4DFF6B35',
              offsetX: 0,
              offsetY: 1
            })

          Text('+')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
        }
        .onClick(() => {
          this.cartStore.updateQuantity(dish.id, this.cartStore.getDishQuantity(dish.id) + 1)
        })
      }
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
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
