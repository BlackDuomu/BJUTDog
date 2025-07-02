import { CartItem } from '../model/Order'
import { CartStore } from '../store/CartStore'
import { ApiService } from '../network/ApiService'
import router from '@ohos.router'

@Entry
@Component
struct CartPage {
  @State cartItems: CartItem[] = []
  @State totalAmount: number = 0
  @State isLoading: boolean = false
  @State selectAll: boolean = true
  @State selectedItems: Set<number> = new Set()
  private cartStore: CartStore = CartStore.getInstance()

  aboutToAppear() {
    this.loadCartData()
    this.cartStore.addListener(() => {
      this.loadCartData()
    })
  }

  loadCartData() {
    this.cartItems = this.cartStore.getCartItems()
    this.calculateTotal()
    // 默认全选
    this.selectedItems.clear()
    this.cartItems.forEach(item => {
      this.selectedItems.add(item.dishId)
    })
  }

  calculateTotal() {
    this.totalAmount = 0
    this.cartItems.forEach(item => {
      if (this.selectedItems.has(item.dishId)) {
        this.totalAmount += item.price * item.quantity
      }
    })
  }

  build() {
    Column() {
      // 顶部导航
      this.TopNavigation()

      if (this.cartItems.length === 0) {
        this.EmptyCartView()
      } else {
        // 购物车内容
        this.CartContent()

        // 底部结算栏
        this.BottomBar()
      }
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

      Text('购物车')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ left: 16 })

      Blank()

      Text('清空')
        .fontSize(16)
        .fontColor('#666666')
        .onClick(() => {
          this.showClearCartDialog()
        })
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor(Color.White)
  }

  @Builder CartContent() {
    Column() {
      // 全选栏
      Row() {
        Row() {
          Checkbox({ name: 'selectAll', group: 'cartGroup' })
            .select(this.selectAll)
            .selectedColor('#FF6B35')
            .onChange((value: boolean) => {
              this.onSelectAllChange(value)
            })

          Text('全选')
            .fontSize(16)
            .fontColor('#333333')
            .margin({ left: 8 })
        }
        .onClick(() => {
          this.onSelectAllChange(!this.selectAll)
        })

        Blank()

        Text(`共${this.cartItems.length}件商品`)
          .fontSize(14)
          .fontColor('#666666')
      }
      .width('100%')
      .height(48)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      .margin({ bottom: 8 })

      // 购物车商品列表
      List() {
        ForEach(this.cartItems, (item: CartItem) => {
          ListItem() {
            this.CartItemView(item)
          }
        })
      }
      .layoutWeight(1)
      .backgroundColor(Color.White)
      .divider({
        strokeWidth: 1,
        color: '#F0F0F0',
        startMargin: 60,
        endMargin: 16
      })
    }
    .layoutWeight(1)
  }

  @Builder CartItemView(item: CartItem) {
    Row() {
      // 选择框
      Checkbox({ name: `item_${item.dishId}`, group: 'cartGroup' })
        .select(this.selectedItems.has(item.dishId))
        .selectedColor('#FF6B35')
        .margin({ right: 12 })
        .onChange((value: boolean) => {
          this.onItemSelectChange(item.dishId, value)
        })

      // 商品图片
      Image(item.dishImage || $r('app.media.default_dish'))
        .width(80)
        .height(80)
        .objectFit(ImageFit.Cover)
        .borderRadius(8)

      // 商品信息
      Column() {
        Text(item.dishName)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Text(`¥${item.price.toFixed(2)}`)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FF6B35')
          .margin({ top: 8 })

        // 数量控制
        Row() {
          Button('-')
            .width(32)
            .height(32)
            .fontSize(16)
            .fontColor(item.quantity > 1 ? '#FF6B35' : '#CCCCCC')
            .backgroundColor(Color.White)
            .border({ width: 1, color: item.quantity > 1 ? '#FF6B35' : '#CCCCCC' })
            .borderRadius(16)
            .enabled(item.quantity > 1)
            .onClick(() => {
              this.updateQuantity(item.dishId, item.quantity - 1)
            })

          Text(`${item.quantity}`)
            .fontSize(16)
            .fontColor('#333333')
            .width(40)
            .textAlign(TextAlign.Center)
            .margin({ left: 8, right: 8 })

          Button('+')
            .width(32)
            .height(32)
            .fontSize(16)
            .fontColor(Color.White)
            .backgroundColor('#FF6B35')
            .borderRadius(16)
            .onClick(() => {
              this.updateQuantity(item.dishId, item.quantity + 1)
            })

          Blank()

          // 删除按钮
          Image($r('app.media.ic_delete'))
            .width(20)
            .height(20)
            .fillColor('#999999')
            .onClick(() => {
              this.showDeleteItemDialog(item)
            })
        }
        .width('100%')
        .margin({ top: 12 })
      }
      .layoutWeight(1)
      .margin({ left: 12 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(16)
    .alignItems(VerticalAlign.Top)
  }

  @Builder BottomBar() {
    Row() {
      // 左侧合计信息
      Column() {
        Row() {
          Text('合计: ')
            .fontSize(16)
            .fontColor('#333333')

          Text(`¥${this.totalAmount.toFixed(2)}`)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF6B35')
        }

        Text(`已选${this.selectedItems.size}件商品`)
          .fontSize(12)
          .fontColor('#666666')
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      // 结算按钮
      Button(`结算(${this.selectedItems.size})`)
        .height(44)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(Color.White)
        .backgroundColor(this.selectedItems.size > 0 ? '#FF6B35' : '#CCCCCC')
        .borderRadius(22)
        .padding({ left: 24, right: 24 })
        .enabled(this.selectedItems.size > 0 && !this.isLoading)
        .onClick(() => {
          this.submitOrder()
        })
    }
    .width('100%')
    .height(80)
    .padding({ left: 16, right: 16 })
    .backgroundColor(Color.White)
    .border({
      width: { top: 1 },
      color: '#F0F0F0'
    })
  }

  @Builder EmptyCartView() {
    Column() {
      Image($r('app.media.ic_empty_cart'))
        .width(120)
        .height(120)
        .opacity(0.6)

      Text('购物车空空如也')
        .fontSize(16)
        .fontColor('#666666')
        .margin({ top: 16 })

      Text('快去添加喜欢的商品吧')
        .fontSize(14)
        .fontColor('#999999')
        .margin({ top: 8 })

      Button('去逛逛')
        .fontSize(16)
        .fontColor(Color.White)
        .backgroundColor('#FF6B35')
        .borderRadius(24)
        .padding({ left: 32, right: 32 })
        .margin({ top: 32 })
        .onClick(() => {
          router.back()
        })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  private onSelectAllChange(value: boolean) {
    this.selectAll = value
    this.selectedItems.clear()

    if (value) {
      this.cartItems.forEach(item => {
        this.selectedItems.add(item.dishId)
      })
    }

    this.calculateTotal()
  }

  private onItemSelectChange(dishId: number, value: boolean) {
    if (value) {
      this.selectedItems.add(dishId)
    } else {
      this.selectedItems.delete(dishId)
    }

    // 更新全选状态
    this.selectAll = this.selectedItems.size === this.cartItems.length

    this.calculateTotal()
  }

  private updateQuantity(dishId: number, quantity: number) {
    if (quantity <= 0) {
      this.cartStore.removeFromCart(dishId)
      this.selectedItems.delete(dishId)
    } else {
      this.cartStore.updateQuantity(dishId, quantity)
    }
    this.calculateTotal()
  }

  private showDeleteItemDialog(item: CartItem) {
    AlertDialog.show({
      title: '确认删除',
      message: `确定要删除"${item.dishName}"吗？`,
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#FF4D4F',
        action: () => {
          this.cartStore.removeFromCart(item.dishId)
          this.selectedItems.delete(item.dishId)
          this.calculateTotal()
        }
      }
    })
  }

  private showClearCartDialog() {
    if (this.cartItems.length === 0) return

    AlertDialog.show({
      title: '清空购物车',
      message: '确定要清空购物车吗？',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '清空',
        fontColor: '#FF4D4F',
        action: () => {
          this.cartStore.clearCart()
          this.selectedItems.clear()
          this.calculateTotal()
        }
      }
    })
  }

  private async submitOrder() {
    if (this.selectedItems.size === 0) return

    try {
      this.isLoading = true

      // 准备订单数据
      const selectedCartItems = this.cartItems.filter(item =>
        this.selectedItems.has(item.dishId)
      )

      // 创建订单数据对象
      const orderItems: Array<ESObject> = []
      selectedCartItems.forEach(item => {
        const orderItem: ESObject = {}
        orderItem.dishId = item.dishId
        orderItem.quantity = item.quantity
        orderItem.price = item.price
        orderItems.push(orderItem)
      })

      const orderData: ESObject = {}
      orderData.items = orderItems
      orderData.totalAmount = this.totalAmount

      const result = await ApiService.submitOrder(orderData)

      if (result.code === 200) {
        // 清除已下单的商品
        selectedCartItems.forEach(item => {
          this.cartStore.removeFromCart(item.dishId)
        })

        // 跳转到订单详情或支付页面
        router.replaceUrl({
          url: 'pages/OrderDetailPage',
          params: { orderId: result.data.id }
        })
      } else {
        this.showErrorMessage(result.message || '下单失败')
      }
    } catch (error) {
      console.error('提交订单失败:', error)
      this.showErrorMessage('网络错误，请稍后重试')
    } finally {
      this.isLoading = false
    }
  }

  private showErrorMessage(message: string) {
    AlertDialog.show({
      title: '提示',
      message: message,
      primaryButton: {
        value: '确定',
        action: () => {}
      }
    })
  }
}
