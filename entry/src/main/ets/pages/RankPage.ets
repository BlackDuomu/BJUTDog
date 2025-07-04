import { Dish } from '../model/Dish'
import { ApiService } from '../network/ApiService'
import { CartStore } from '../store/CartStore'
import router from '@ohos.router'
import promptAction from '@ohos.promptAction'

@Entry
@Component
export struct RankPage {
  @State rankDishes: Dish[] = []
  @State isLoading: boolean = true
  @State refreshing: boolean = false
  @State selectedTab: number = 0
  @State cartUpdateTrigger: number = 0  // 添加���������发器状态，用于强制UI更新
  private cartStore: CartStore = CartStore.getInstance()
  private tabTitles: string[] = ['销量排行', '评分排行', '收藏排行']

  aboutToAppear() {
    this.loadRankData()
    // 监听购物车变化
    this.cartStore.addListener(() => {
      this.cartUpdateTrigger = Date.now()
    })
  }

  async loadRankData() {
    try {
      this.isLoading = true

      // 模拟排行数据（实际应用中从API获取）
      const mockData: Dish[] = [
        {
          id: 1,
          name: '红烧肉',
          price: 28.0,
          imageUrl: $r('app.media.hongshaorou'),
          description: '肥而不腻的经典红烧肉',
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
          description: '川菜经典，香辣可口',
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
          description: '麻辣鲜香的四川名菜',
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
          description: '酸甜可口，老少皆宜',
          categoryId: 1,
          sales: 720,
          rating: 4.9,
          favorites: 450
        },
        {
          id: 5,
          name: '鱼香肉丝',
          price: 22.0,
          imageUrl: $r('app.media.yuxiangrousi'),
          description: '经典川菜，口感丰富',
          categoryId: 1,
          sales: 650,
          rating: 4.5,
          favorites: 320
        },
        {
          id: 6,
          name: '蒜蓉白菜',
          price: 12.0,
          imageUrl: $r('app.media.suanrongbaicai'),
          description: '清爽素菜，营养健康',
          categoryId: 2,
          sales: 580,
          rating: 4.4,
          favorites: 280
        }
      ];

      // 根据选中的tab排序数据
      this.rankDishes = this.sortDishes(mockData)

    } catch (error) {
      console.error('加载排行数据失败:', error)
      promptAction.showToast({ message: '加载失败，请重试' })
    } finally {
      this.isLoading = false
      this.refreshing = false
    }
  }

  sortDishes(dishes: Dish[]): Dish[] {
    switch (this.selectedTab) {
      case 0: // 销量排行
        return dishes.sort((a, b) => (b.sales || 0) - (a.sales || 0))
      case 1: // 评分排行
        return dishes.sort((a, b) => (b.rating || 0) - (a.rating || 0))
      case 2: // 收藏排行
        return dishes.sort((a, b) => (b.favorites || 0) - (a.favorites || 0))
      default:
        return dishes
    }
  }

  async onRefresh() {
    this.refreshing = true
    await this.loadRankData()
  }

  onTabChange(index: number) {
    this.selectedTab = index
    this.loadRankData()
  }

  addToCart(dish: Dish) {
    this.cartStore.addToCart(dish.id, dish.name, dish.imageUrl || $r('app.media.app_foreground'), dish.price)
    promptAction.showToast({
      message: `${dish.name} 已加入购物车`,
      duration: 1500
    })
  }

  // 顶部标题栏
  @Builder TitleBar() {
    Row() {
      Image($r('app.media.ic_back'))
        .width(24)
        .height(24)
        .onClick(() => {
          router.back()
        })

      Text('排行榜')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .fontColor('#333333')

      Blank()
        .width(24)
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFFFFF')
    .border({ width: { bottom: 1 }, color: '#F0F0F0' })
  }

  // Tab选项卡
  @Builder TabBar() {
    Row() {
      ForEach(this.tabTitles, (title: string, index: number) => {
        Column() {
          Text(title)
            .fontSize(16)
            .fontColor(this.selectedTab === index ? '#FF6B35' : '#666666')
            .fontWeight(this.selectedTab === index ? FontWeight.Bold : FontWeight.Normal)

          if (this.selectedTab === index) {
            Rect()
              .width(30)
              .height(3)
              .fill('#FF6B35')
              .radius(1.5)
              .margin({ top: 8 })
          }
        }
        .layoutWeight(1)
        .padding({ top: 16, bottom: 16 })
        .onClick(() => {
          this.onTabChange(index)
        })
      })
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .border({ width: { bottom: 1 }, color: '#F0F0F0' })
  }

  // 销量榜前三名柱状图
  @Builder SalesTopThree() {
    if (this.selectedTab === 0 && this.rankDishes.length >= 3) {
      Column() {
        Text('🏆 销量冠军榜')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .margin({ bottom: 20 })

        Row() {
          // 第二名
          Column() {
            Image(this.rankDishes[1]?.imageUrl || $r('app.media.default_dish'))
              .width(60)
              .height(60)
              .objectFit(ImageFit.Cover)
              .borderRadius(30)
              .margin({ bottom: 8 })

            Text(this.rankDishes[1]?.name || '')
              .fontSize(12)
              .fontColor('#333333')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ bottom: 8 })

            Text(`${this.rankDishes[1]?.sales || 0}`)
              .fontSize(14)
              .fontColor('#FF6B35')
              .fontWeight(FontWeight.Bold)
              .margin({ bottom: 8 })

            // 柱子 - 使用动画效果
            Stack() {
              Column()
                .width(40)
                .height(100)
                .backgroundColor('#FFE0B2')
                .borderRadius({ topLeft: 8, topRight: 8 })

              Column()
                .width(40)
                .height(100)
                .backgroundColor('#FFA726')
                .borderRadius({ topLeft: 8, topRight: 8 })
                .animation({
                  duration: 1000,
                  curve: Curve.EaseInOut,
                  delay: 200
                })
            }

            // 排名
            Row() {
              Text('🥈')
                .fontSize(20)
              Text('2')
                .fontSize(16)
                .fontColor('#FFA726')
                .fontWeight(FontWeight.Bold)
            }
            .margin({ top: 8 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)

          // 第一名（最高）
          Column() {
            Image(this.rankDishes[0]?.imageUrl || $r('app.media.default_dish'))
              .width(80)
              .height(80)
              .objectFit(ImageFit.Cover)
              .borderRadius(40)
              .margin({ bottom: 8 })

            Text(this.rankDishes[0]?.name || '')
              .fontSize(14)
              .fontColor('#333333')
              .fontWeight(FontWeight.Bold)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ bottom: 8 })

            Text(`${this.rankDishes[0]?.sales || 0}`)
              .fontSize(16)
              .fontColor('#FF6B35')
              .fontWeight(FontWeight.Bold)
              .margin({ bottom: 8 })

            // 柱子（最高）- 使用动画效果
            Stack() {
              Column()
                .width(50)
                .height(130)
                .backgroundColor('#FFCCBC')
                .borderRadius({ topLeft: 8, topRight: 8 })

              Column()
                .width(50)
                .height(130)
                .backgroundColor('#FF6B35')
                .borderRadius({ topLeft: 8, topRight: 8 })
                .animation({
                  duration: 1000,
                  curve: Curve.EaseInOut,
                  delay: 0
                })
            }

            // 排名
            Row() {
              Text('🥇')
                .fontSize(24)
              Text('1')
                .fontSize(20)
                .fontColor('#FF6B35')
                .fontWeight(FontWeight.Bold)
            }
            .margin({ top: 8 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)

          // 第三名
          Column() {
            Image(this.rankDishes[2]?.imageUrl || $r('app.media.default_dish'))
              .width(60)
              .height(60)
              .objectFit(ImageFit.Cover)
              .borderRadius(30)
              .margin({ bottom: 8 })

            Text(this.rankDishes[2]?.name || '')
              .fontSize(12)
              .fontColor('#333333')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ bottom: 8 })

            Text(`${this.rankDishes[2]?.sales || 0}`)
              .fontSize(14)
              .fontColor('#FF6B35')
              .fontWeight(FontWeight.Bold)
              .margin({ bottom: 8 })

            // 柱子 - 使用动画效果
            Stack() {
              Column()
                .width(40)
                .height(80)
                .backgroundColor('#FFF3E0')
                .borderRadius({ topLeft: 8, topRight: 8 })

              Column()
                .width(40)
                .height(80)
                .backgroundColor('#FFB74D')
                .borderRadius({ topLeft: 8, topRight: 8 })
                .animation({
                  duration: 1000,
                  curve: Curve.EaseInOut,
                  delay: 400
                })
            }

            // 排名
            Row() {
              Text('🥉')
                .fontSize(20)
              Text('3')
                .fontSize(16)
                .fontColor('#FFB74D')
                .fontWeight(FontWeight.Bold)
            }
            .margin({ top: 8 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .alignItems(VerticalAlign.Bottom)
        .padding({ left: 20, right: 20 })
      }
      .width('100%')
      .padding(20)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .margin({ top: 8, left: 16, right: 16, bottom: 16 })
      .shadow({
        radius: 8,
        color: '#1A000000',
        offsetX: 0,
        offsetY: 2
      })
    }
  }

  // 销量排行柱状图（显示所有菜品）
  @Builder SalesBarChart() {
    if (this.selectedTab === 0 && this.rankDishes.length > 0) {
      Column() {
        Row() {
          Text('📊 销量数据分析')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')

          Blank()

          Text('单位：份')
            .fontSize(12)
            .fontColor('#999999')
        }
        .width('100%')
        .margin({ bottom: 16 })

        // 柱状图
        Column() {
          ForEach(this.rankDishes.slice(0, 8), (dish: Dish, index: number) => {
            Row() {
              // 排名
              Text(`${index + 1}`)
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor(index < 3 ? '#FF6B35' : '#666666')
                .width(20)
                .textAlign(TextAlign.Center)

              // 菜品名称
              Text(dish.name)
                .fontSize(14)
                .fontColor('#333333')
                .width(80)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ left: 8 })

              // 柱状图条
              Stack({ alignContent: Alignment.Start }) {
                // 背景条
                Rect()
                  .width(150)
                  .height(20)
                  .fill('#F5F5F5')
                  .borderRadius(10)

                // 数据条
                Rect()
                  .width(this.calculateBarWidth(dish.sales || 0))
                  .height(20)
                  .fill(this.getBarColor(index))
                  .borderRadius(10)
                  .animation({
                    duration: 800,
                    curve: Curve.EaseInOut,
                    delay: index * 100
                  })
              }
              .layoutWeight(1)
              .margin({ left: 12, right: 12 })

              // 销量数值
              Text(`${dish.sales || 0}`)
                .fontSize(12)
                .fontColor('#666666')
                .width(50)
                .textAlign(TextAlign.End)
            }
            .width('100%')
            .padding({ top: 8, bottom: 8 })
            .alignItems(VerticalAlign.Center)
          })
        }
        .width('100%')
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .margin({ top: 8, left: 16, right: 16, bottom: 16 })
      .shadow({
        radius: 8,
        color: '#1A000000',
        offsetX: 0,
        offsetY: 2
      })
    }
  }

  // 计算柱状图宽度
  calculateBarWidth(sales: number): number {
    if (this.rankDishes.length === 0) return 0
    const maxSales = Math.max(...this.rankDishes.map(dish => dish.sales || 0))
    return maxSales > 0 ? (sales / maxSales) * 150 : 0
  }

  // 获取柱状图颜色
  getBarColor(index: number): string {
    const colors = [
      '#FF6B35', // 第一名 - 橙红��
      '#FF8A65', // 第二名 - 橙色
      '#FFB74D', // 第三名 - 黄色
      '#81C784', // 第四名 - 绿色
      '#64B5F6', // 第五名 - 蓝色
      '#BA68C8', // 第六名 - 紫色
      '#F06292', // 第七名 - 粉色
      '#90A4AE'  // 第八名 - 灰色
    ]
    return colors[index] || '#CCCCCC'
  }

  // 销量统计信息
  @Builder SalesStatistics() {
    if (this.selectedTab === 0 && this.rankDishes.length > 0) {
      Column() {
        Text('📈 销量统计')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .margin({ bottom: 16 })

        Row() {
          Column() {
            Text('总销量')
              .fontSize(12)
              .fontColor('#999999')
            Text(`${this.getTotalSales()}`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B35')
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Center)
          .layoutWeight(1)

          Column() {
            Text('平均销量')
              .fontSize(12)
              .fontColor('#999999')
            Text(`${this.getAverageSales()}`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#4CAF50')
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Center)
          .layoutWeight(1)

          Column() {
            Text('最高销量')
              .fontSize(12)
              .fontColor('#999999')
            Text(`${this.getMaxSales()}`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2196F3')
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Center)
          .layoutWeight(1)
        }
        .width('100%')
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .margin({ top: 8, left: 16, right: 16, bottom: 16 })
      .shadow({
        radius: 8,
        color: '#1A000000',
        offsetX: 0,
        offsetY: 2
      })
    }
  }

  // 获取总销量
  getTotalSales(): number {
    return this.rankDishes.reduce((total, dish) => total + (dish.sales || 0), 0)
  }

  // 获取平均销量
  getAverageSales(): number {
    if (this.rankDishes.length === 0) return 0
    return Math.round(this.getTotalSales() / this.rankDishes.length)
  }

  // 获取最高销量
  getMaxSales(): number {
    if (this.rankDishes.length === 0) return 0
    return Math.max(...this.rankDishes.map(dish => dish.sales || 0))
  }

  // 排行榜列表项
  @Builder RankListItem(dish: Dish, index: number) {
    Row() {
      // 排名
      Stack() {
        if (index < 3) {
          Image(index === 0 ? $r('app.media.ic_rank_1') :
                index === 1 ? $r('app.media.ic_rank_2') :
                $r('app.media.ic_rank_3'))
            .width(32)
            .height(32)
        } else {
          Circle({ width: 32, height: 32 })
            .fill('#F5F5F5')

          Text(`${index + 1}`)
            .fontSize(14)
            .fontColor('#999999')
            .fontWeight(FontWeight.Bold)
        }
      }
      .width(32)
      .height(32)
      .margin({ right: 12 })

      // 菜品图片
      Image(dish.imageUrl || $r('app.media.default_dish'))
        .width(60)
        .height(60)
        .objectFit(ImageFit.Cover)
        .borderRadius(8)
        .margin({ right: 12 })

      // 菜品信息
      Column() {
        Text(dish.name)
          .fontSize(16)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .alignSelf(ItemAlign.Start)

        Text(dish.description || '')
          .fontSize(12)
          .fontColor('#999999')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 4 })
          .alignSelf(ItemAlign.Start)

        Row() {
          Text(`￥${dish.price}`)
            .fontSize(16)
            .fontColor('#FF6B35')
            .fontWeight(FontWeight.Bold)

          Blank()

          // 根据不同tab显示不同数据
          if (this.selectedTab === 0) { // 销量排行
            Row() {
              Text('销量: ')
                .fontSize(12)
                .fontColor('#999999')
              Text(`${dish.sales || 0}`)
                .fontSize(12)
                .fontColor('#FF6B35')
                .fontWeight(FontWeight.Bold)
            }
          } else if (this.selectedTab === 1) { // 评分排行
            Row() {
              Text('⭐')
                .fontSize(12)
              Text(`${dish.rating || 0}`)
                .fontSize(12)
                .fontColor('#FF6B35')
                .fontWeight(FontWeight.Bold)
            }
          } else { // 收藏排行
            Row() {
              Text('❤️')
                .fontSize(12)
              Text(`${dish.favorites || 0}`)
                .fontSize(12)
                .fontColor('#FF6B35')
                .fontWeight(FontWeight.Bold)
            }
          }
        }
        .width('100%')
        .margin({ top: 8 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      // 加入购物车按钮
      if (this.cartStore.getDishQuantity(dish.id) === 0) {
        // ��始状态：只显示加号按钮
        Stack() {
          Circle({ width: 28, height: 28 })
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
          this.addToCart(dish)
        })
      } else {
        // 已添加状态：显示减号、数量、加号组合
        Row({ space: 6 }) {
          // 减号按钮
          Stack() {
            Circle({ width: 24, height: 24 })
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
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B35')
          }
          .onClick(() => {
            this.cartStore.updateQuantity(dish.id, this.cartStore.getDishQuantity(dish.id) - 1)
            if (this.cartStore.getDishQuantity(dish.id) === 0) {
              promptAction.showToast({
                message: `${dish.name} 已从购物车移除`,
                duration: 1000
              })
            }
          })

          // 数量显示
          Text(`${this.cartStore.getDishQuantity(dish.id)}`)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .textAlign(TextAlign.Center)
            .width(20)
            .height(24)
            .backgroundColor('#F8F8F8')
            .borderRadius(3)

          // 加号按钮
          Stack() {
            Circle({ width: 24, height: 24 })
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
            this.cartStore.updateQuantity(dish.id, this.cartStore.getDishQuantity(dish.id) + 1)
            promptAction.showToast({
              message: `${dish.name} 数量已增加`,
              duration: 1000
            })
          })
        }
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor('#FFFFFF')
  }

  // 排行榜列表
  @Builder RankList() {
    Column() {
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color('#FF6B35')

          Text('加载中...')
            .fontSize(14)
            .fontColor('#999999')
            .margin({ top: 12 })
        }
        .width('100%')
        .height(100)
        .justifyContent(FlexAlign.Center)
      } else if (this.rankDishes.length === 0) {
        Column() {
          Image($r('app.media.ic_empty'))
            .width(80)
            .height(80)
            .opacity(0.6)

          Text('暂无排行数据')
            .fontSize(16)
            .fontColor('#999999')
            .margin({ top: 16 })
        }
        .width('100%')
        .height(200)
        .justifyContent(FlexAlign.Center)
      } else {
        // 显示前三名柱状图（仅销量榜）
        this.SalesTopThree()

        // 显示完整列表
        ForEach(this.rankDishes, (dish: Dish, index: number) => {
          this.RankListItem(dish, index)
        })
      }
    }
  }

  build() {
    Column() {
      this.TitleBar()
      this.TabBar()

      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color('#FF6B35')
          Text('加载中...')
            .fontSize(14)
            .fontColor('#999999')
            .margin({ top: 12 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        Refresh({ refreshing: this.refreshing }) {
          Scroll() {
            Column() {
              // 销量排行的可视化图表
              if (this.selectedTab === 0) {
                this.SalesTopThree()
                this.SalesBarChart()
                this.SalesStatistics()
              }

              // 排行榜列表
              List() {
                ForEach(this.rankDishes, (dish: Dish, index: number) => {
                  ListItem() {
                    this.RankListItem(dish, index)
                  }
                })
              }
              .width('100%')
              .layoutWeight(1)
              .divider({ strokeWidth: 1, color: '#F0F0F0' })
            }
          }
          .scrollBar(BarState.Off)
        }
        .onRefreshing(() => {
          this.onRefresh()
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
