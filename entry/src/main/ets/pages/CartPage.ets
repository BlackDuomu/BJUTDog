import { CartItem } from '../model/Order'
import { CartStore } from '../store/CartStore'
import router from '@ohos.router'
import promptAction from '@ohos.promptAction'

@Entry
@Component
export struct CartPage {
  @State cartItems: CartItem[] = []
  @State totalPrice: number = 0
  @State totalQuantity: number = 0
  private cartStore: CartStore = CartStore.getInstance()

  aboutToAppear() {
    this.loadCartData()
    // 监听购物车变化
    this.cartStore.addListener(() => {
      this.loadCartData()
    })
  }

  loadCartData() {
    this.cartItems = this.cartStore.getCartItems()
    this.calculateTotal()
  }

  calculateTotal() {
    this.totalPrice = this.cartItems.reduce((total, item) => total + (item.price * item.quantity), 0)
    this.totalQuantity = this.cartItems.reduce((total, item) => total + item.quantity, 0)
  }

  // 更新商品数量
  updateQuantity(dishId: number, quantity: number) {
    if (quantity <= 0) {
      this.cartStore.removeFromCart(dishId)
    } else {
      this.cartStore.updateQuantity(dishId, quantity)
    }
  }

  // 删除商品
  removeItem(dishId: number) {
    this.cartStore.removeFromCart(dishId)
    promptAction.showToast({
      message: '商品已移除',
      duration: 1000
    })
  }

  // 清空购物车
  clearCart() {
    this.cartStore.clearCart()
    promptAction.showToast({
      message: '购物车已清空',
      duration: 1000
    })
  }

  // 去结算
  goToCheckout() {
    if (this.cartItems.length === 0) {
      promptAction.showToast({
        message: '购物车为空',
        duration: 1500
      })
      return
    }

    router.pushUrl({
      url: 'pages/CheckoutPage',
      params: {
        cartItems: this.cartItems,
        totalPrice: this.totalPrice,
        totalQuantity: this.totalQuantity
      }
    })
  }

  build() {
    Column() {
      // 顶部标题栏
      this.TitleBar()

      if (this.cartItems.length === 0) {
        // 空购物车状态
        this.EmptyCartView()
      } else {
        // 购物车商品列表
        Column() {
          this.CartItemsList()
          this.BottomBar()
        }
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder TitleBar() {
    Row() {
      Image($r('app.media.ic_back'))
        .width(24)
        .height(24)
        .onClick(() => {
          router.back()
        })

      Text('购物车')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .fontColor('#333333')

      Text('清空')
        .fontSize(14)
        .fontColor('#FF6B35')
        .onClick(() => {
          if (this.cartItems.length > 0) {
            this.clearCart()
          }
        })
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFFFFF')
    .border({ width: { bottom: 1 }, color: '#F0F0F0' })
  }

  @Builder EmptyCartView() {
    Column() {
      Text('🛒')
        .fontSize(80)
        .margin({ bottom: 16 })

      Text('购物车为空')
        .fontSize(18)
        .fontColor('#999999')
        .margin({ bottom: 8 })

      Text('快去挑选您喜欢的美食吧')
        .fontSize(14)
        .fontColor('#CCCCCC')
        .margin({ bottom: 32 })

      Button('去点餐')
        .width(120)
        .height(40)
        .backgroundColor('#FF6B35')
        .borderRadius(20)
        .fontColor(Color.White)
        .onClick(() => {
          router.back()
        })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder CartItemsList() {
    List() {
      ForEach(this.cartItems, (item: CartItem) => {
        ListItem() {
          this.CartItemCard(item)
        }
      })
    }
    .width('100%')
    .layoutWeight(1)
    .padding({ top: 8, bottom: 8 })
    .divider({
      strokeWidth: 1,
      color: '#F0F0F0',
      startMargin: 16,
      endMargin: 16
    })
  }

  @Builder CartItemCard(item: CartItem) {
    Row() {
      // 商品图片
      Image(item.dishImage || $r('app.media.default_dish'))
        .width(80)
        .height(80)
        .objectFit(ImageFit.Cover)
        .borderRadius(8)

      // 商品信息
      Column() {
        Row() {
          Text(item.dishName)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)

          // 删除按钮
          Button('🗑️')
            .width(24)
            .height(24)
            .fontSize(12)
            .fontColor('#999999')
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              this.removeItem(item.dishId)
            })
        }
        .width('100%')

        Blank()

        Row() {
          Text(`¥${item.price.toFixed(2)}`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF6B35')

          Blank()

          // 数量控制器 - 使用鸿蒙Counter组件风格
          Row({ space: 12 }) {
            Stack() {
              Circle({ width: 36, height: 36 })
                .fill(Color.White)
                .stroke('#FF6B35')
                .strokeWidth(2)
                .shadow({
                  radius: 2,
                  color: '#1AFF6B35',
                  offsetX: 0,
                  offsetY: 1
                })

              Text('−')
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FF6B35')
            }
            .onClick(() => {
              if (item.quantity > 1) {
                this.updateQuantity(item.dishId, item.quantity - 1)
                promptAction.showToast({
                  message: '数量已减少',
                  duration: 800
                })
              } else {
                this.removeItem(item.dishId)
              }
            })

            // 数量显示框
            Text(`${item.quantity}`)
              .fontSize(18)
              .fontColor('#333333')
              .fontWeight(FontWeight.Bold)
              .textAlign(TextAlign.Center)
              .width(40)
              .height(36)
              .backgroundColor('#F8F8F8')
              .borderRadius(6)
              .border({ width: 1, color: '#E0E0E0' })

            Stack() {
              Circle({ width: 36, height: 36 })
                .fill('#FF6B35')
                .shadow({
                  radius: 4,
                  color: '#4DFF6B35',
                  offsetX: 0,
                  offsetY: 2
                })

              Text('+')
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor(Color.White)
            }
            .onClick(() => {
              this.updateQuantity(item.dishId, item.quantity + 1)
              promptAction.showToast({
                message: '数量已增加',
                duration: 800
              })
            })
          }
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
      }
      .layoutWeight(1)
      .margin({ left: 12 })
      .height(80)
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor(Color.White)
    .margin({ left: 16, right: 16, top: 4, bottom: 4 })
    .borderRadius(8)
    .shadow({
      radius: 4,
      color: '#1A000000',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder BottomBar() {
    Column() {
      // 价格汇总
      Row() {
        Column() {
          Text('总计')
            .fontSize(14)
            .fontColor('#666666')

          Row() {
            Text('¥')
              .fontSize(14)
              .fontColor('#FF6B35')
            Text(`${this.totalPrice.toFixed(2)}`)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B35')
          }
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Text(`共${this.totalQuantity}件商品`)
          .fontSize(12)
          .fontColor('#999999')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      // 结算按钮
      Button() {
        Text(`去结算 (${this.totalQuantity})`)
          .fontSize(16)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
      }
      .width('calc(100% - 32vp)')
      .height(48)
      .backgroundColor('#FF6B35')
      .borderRadius(24)
      .margin({ left: 16, right: 16, bottom: 16 })
      .onClick(() => {
        this.goToCheckout()
      })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .border({ width: { top: 1 }, color: '#F0F0F0' })
  }
}
