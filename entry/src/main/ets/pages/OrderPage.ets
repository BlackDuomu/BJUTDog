import { Order, OrderItem } from '../model/Order'
import { ApiService } from '../network/ApiService'
import router from '@ohos.router'

@Entry
@Component
export struct OrderPage {
  @State orders: Order[] = []
  @State isLoading: boolean = true
  @State refreshing: boolean = false
  @State selectedTab: number = 0
  private tabTitles: string[] = ['全部', '待付款', '待收货', '已完成', '已取消']
  private orderStatus: number[] = [-1, 0, 1, 2, 3] // -1表示全部

  aboutToAppear() {
    this.loadOrderHistory()
  }

  async loadOrderHistory() {
    try {
      this.isLoading = true
      const result = await ApiService.getOrderHistory()

      if (result.code === 200) {
        this.orders = result.data || []
        // 根据当前选中的tab过滤订单
        this.filterOrdersByStatus()
      }
    } catch (error) {
      console.error('加载订单历史失败:', error)
    } finally {
      this.isLoading = false
      this.refreshing = false
    }
  }

  filterOrdersByStatus() {
    // 这里可以根据订单状态过滤订单列表
    const status = this.orderStatus[this.selectedTab]
    if (status === -1) {
      // 显示全部订单
      return
    }
    // 实际项目中可以在这里进行过滤
  }

  async onRefresh() {
    this.refreshing = true
    await this.loadOrderHistory()
  }

  onTabChange(index: number) {
    this.selectedTab = index
    this.filterOrdersByStatus()
  }

  build() {
    Column() {
      // 顶部标题栏
      this.TitleBar()

      // Tab栏
      this.TabBar()

      // 订单内容 - 使用layoutWeight让内容区域占用剩余空间
      if (this.isLoading && !this.refreshing) {
        this.LoadingView()
      } else if (this.orders.length === 0) {
        this.EmptyView()
      } else {
        this.OrderContent()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder TitleBar() {
    Row() {
      Text('我的订单')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      Blank()

      Image($r('app.media.ic_search'))
        .width(24)
        .height(24)
        .fillColor('#666666')
        .onClick(() => {
          // 搜索订单功能
        })
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor(Color.White)
  }

  @Builder TabBar() {
    Scroll() {
      Row() {
        ForEach(this.tabTitles, (title: string, index: number) => {
          Column() {
            Text(title)
              .fontSize(14)
              .fontColor(this.selectedTab === index ? '#FF6B35' : '#666666')
              .fontWeight(this.selectedTab === index ? FontWeight.Medium : FontWeight.Normal)

            if (this.selectedTab === index) {
              Divider()
                .width(30)
                .height(2)
                .color('#FF6B35')
                .margin({ top: 6 })
            }
          }
          .width(70)
          .height(44)
          .justifyContent(FlexAlign.Center)
          .onClick(() => this.onTabChange(index))
        })
      }
      .padding({ left: 16, right: 16 })
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .backgroundColor(Color.White)
    .margin({ bottom: 8 })
  }

  @Builder OrderContent() {
    Refresh({ refreshing: this.refreshing, offset: 120, friction: 100 }) {
      List() {
        ForEach(this.orders, (order: Order) => {
          ListItem() {
            this.OrderItem(order)
          }
          .margin({ bottom: 8 })
        })
      }
      .padding({ left: 16, right: 16 })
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

  @Builder OrderItem(order: Order) {
    Column() {
      // 订单头部
      Row() {
        Text(`订单号: ${order.orderNumber}`)
          .fontSize(14)
          .fontColor('#666666')

        Blank()

        Text(order.statusText)
          .fontSize(14)
          .fontColor(this.getStatusColor(order.status))
          .fontWeight(FontWeight.Medium)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16 })

      // 订单商品列表
      Column() {
        ForEach(order.orderItems, (item: OrderItem, index: number) => {
          if (index < 3) { // 最多显示3个商品
            this.OrderItemDetail(item)
          }
        })

        if (order.orderItems.length > 3) {
          Text(`还有${order.orderItems.length - 3}件商品...`)
            .fontSize(12)
            .fontColor('#999999')
            .margin({ top: 8 })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12 })

      // 订单底部
      Row() {
        Text(`下单时间: ${order.createTime}`)
          .fontSize(12)
          .fontColor('#999999')

        Blank()

        Text(`总计: ¥${order.totalAmount.toFixed(2)}`)
          .fontSize(16)
          .fontColor('#FF6B35')
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .padding(16)

      // 操作按钮
      this.OrderActions(order)
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(8)
    .onClick(() => {
      // 跳转到订单详情
      router.pushUrl({
        url: 'pages/OrderDetailPage',
        params: { orderId: order.id }
      })
    })
  }

  @Builder OrderItemDetail(item: OrderItem) {
    Row() {
      Image(item.dishImage || $r('app.media.default_dish'))
        .width(50)
        .height(50)
        .objectFit(ImageFit.Cover)
        .borderRadius(4)

      Column() {
        Text(item.dishName)
          .fontSize(14)
          .fontColor('#333333')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Row() {
          Text(`¥${item.price.toFixed(2)}`)
            .fontSize(12)
            .fontColor('#666666')

          Blank()

          Text(`x${item.quantity}`)
            .fontSize(12)
            .fontColor('#666666')
        }
        .width('100%')
        .margin({ top: 4 })
      }
      .layoutWeight(1)
      .margin({ left: 12 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .margin({ top: 8 })
  }

  @Builder OrderActions(order: Order) {
    Row() {
      Blank()

      if (order.status === 0) { // 待付款
        Button('取消订单')
          .height(32)
          .fontSize(14)
          .fontColor('#666666')
          .backgroundColor('#F0F0F0')
          .margin({ right: 12 })
          .onClick(() => {
            // 取消订单
          })

        Button('立即支付')
          .height(32)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .onClick(() => {
            // 支付订单
          })
      } else if (order.status === 1) { // 待收货
        Button('查看物流')
          .height(32)
          .fontSize(14)
          .fontColor('#FF6B35')
          .backgroundColor(Color.White)
          .border({ width: 1, color: '#FF6B35' })
          .margin({ right: 12 })
          .onClick(() => {
            // 查看物流
          })

        Button('确认收货')
          .height(32)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .onClick(() => {
            // 确认收货
          })
      } else if (order.status === 2) { // 已完成
        Button('再来一单')
          .height(32)
          .fontSize(14)
          .fontColor('#FF6B35')
          .backgroundColor(Color.White)
          .border({ width: 1, color: '#FF6B35' })
          .margin({ right: 12 })
          .onClick(() => {
            // 再来一单
          })

        Button('评价')
          .height(32)
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .onClick(() => {
            // 评价订单
          })
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 16 })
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

  @Builder EmptyView() {
    Column() {
      Image($r('app.media.ic_empty_order'))
        .width(120)
        .height(120)
        .opacity(0.6)

      Text('暂无订单')
        .fontSize(16)
        .fontColor('#666666')
        .margin({ top: 16 })

      Button('去下单')
        .fontSize(14)
        .fontColor(Color.White)
        .backgroundColor('#FF6B35')
        .borderRadius(20)
        .padding({ left: 24, right: 24 })
        .margin({ top: 24 })
        .onClick(() => {
          // 跳转到点餐页面
          router.pushUrl({
            url: 'pages/MenuPageNew'
          })
        })
    }
    .width('100%')
    .layoutWeight(1)  // 使用layoutWeight替代height: '100%'
    .justifyContent(FlexAlign.Center)
    .backgroundColor(Color.White)
  }

  private getStatusColor(status: number): string {
    switch (status) {
      case 0:
        return '#FF6B35' // 待付款
      case 1:
        return '#1890FF' // 待收货
      case 2:
        return '#52C41A' // 已完成
      case 3:
        return '#999999' // 已取消
      default:
        return '#666666'
    }
  }
}
