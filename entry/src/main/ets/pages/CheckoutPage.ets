import { CartItem } from '../model/Order'
import { CartStore } from '../store/CartStore'
import { ApiService, OrderSubmitData, OrderItemData } from '../network/ApiService'
import router from '@ohos.router'
import promptAction from '@ohos.promptAction'

// 定义Toast消息类
class ToastMessage {
  message: string
  duration: number

  constructor(message: string, duration: number) {
    this.message = message
    this.duration = duration
  }
}

// 定义路由参数接口
interface RouteParams {
  cartItems?: CartItem[]
  totalPrice?: number
  totalQuantity?: number
}

// 定义客户信息接口
interface CustomerInfo {
  name: string
  phone: string
  address: string
  remark: string
}

// 定义订单数据接口
interface OrderData {
  items: OrderItemData[]
  totalAmount: number
  customerInfo: CustomerInfo
  paymentMethod: number
}

// 创建订单项的工厂类 - 解决ArkTS类型安全问题
class OrderItemFactory {
  static createOrderItem(dishId: number, quantity: number, price: number): OrderItemData {
    const item: OrderItemData = {
      dishId: dishId,
      quantity: quantity,
      price: price
    }
    return item
  }
}

// 创建订单提交数据的工厂类 - 解决ArkTS类型安全问题
class OrderSubmitDataFactory {
  static createOrderSubmitData(items: OrderItemData[], totalAmount: number): OrderSubmitData {
    const submitData: OrderSubmitData = {
      items: items,
      totalAmount: totalAmount
    }
    return submitData
  }
}

// 类型转换函数 - 解决 ArkTS 结构化类型问题
class OrderDataConverter {
  static convertToSubmitFormat(orderData: OrderData): OrderSubmitData {
    // 使用工厂类创建符合类型要求的对象
    const convertedItems: OrderItemData[] = []
    for (let i = 0; i < orderData.items.length; i++) {
      const item = orderData.items[i]
      const convertedItem = OrderItemFactory.createOrderItem(item.dishId, item.quantity, item.price)
      convertedItems.push(convertedItem)
    }

    const submitData = OrderSubmitDataFactory.createOrderSubmitData(convertedItems, orderData.totalAmount)
    return submitData
  }
}

// 定义API响应数据接口
interface OrderSubmitResponse {
  orderId: number
  orderNumber: string
}

// 定义路由参数接口
interface OrderSuccessParams {
  orderId: number
  orderNumber: string
}

// 定义路由配置类
class RouteConfig {
  url: string
  params: OrderSuccessParams
  constructor(url: string, params: OrderSuccessParams) {
    this.url = url
    this.params = params
  }
}

// 定义TextInput占位符配置接口
interface TextInputConfig {
  placeholder: string
}

// 定义Radio配置接口
interface RadioConfig {
  value: string
  group: string
}

// 定义边框宽度配置接口
interface BorderWidth {
  bottom: number
}

// 定义边框配置接口
interface BorderConfig {
  width: BorderWidth
  color: string
}

// 定义内边距配置接口
interface PaddingConfig {
  left?: number
  right?: number
  top?: number
  bottom?: number
}

// 定义外边距配置接口
interface MarginConfig {
  left?: number
  right?: number
  top?: number
  bottom?: number
}

// 定义文本溢出配置接口
interface TextOverflowConfig {
  overflow: TextOverflow
}

@Entry
@Component
export struct CheckoutPage {
  @State cartItems: CartItem[] = []
  @State totalPrice: number = 0
  @State totalQuantity: number = 0
  @State deliveryFee: number = 5.0
  @State finalPrice: number = 0
  @State selectedPayment: number = 0 // 0: 支付宝, 1: 微信, 2: 余额
  @State customerInfo: CustomerInfo = {
    name: '',
    phone: '',
    address: '',
    remark: ''
  }
  @State isSubmitting: boolean = false
  private cartStore: CartStore = CartStore.getInstance()

  // 预定义的样式配置对象
  private titlePadding: PaddingConfig = { left: 16, right: 16 }
  private titleBorderWidth: BorderWidth = { bottom: 1 }
  private titleBorder: BorderConfig = { width: this.titleBorderWidth, color: '#F0F0F0' }
  private summaryPadding: PaddingConfig = { left: 16, right: 16, top: 8, bottom: 8 }
  private summaryMargin: MarginConfig = { left: 16, right: 16, top: 8, bottom: 8 }
  private itemMargin: MarginConfig = { bottom: 12 }
  private columnMargin: MarginConfig = { left: 12 }
  private priceMargin: MarginConfig = { top: 4 }
  private textOverflow: TextOverflowConfig = { overflow: TextOverflow.Ellipsis }
  private formMargin: MarginConfig = { left: 16, right: 16, top: 8, bottom: 8 }
  private titleMargin: MarginConfig = { bottom: 12 }
  private inputMargin: MarginConfig = { bottom: 12 }
  private inputPadding: PaddingConfig = { left: 12, right: 12 }
  private nameConfig: TextInputConfig = { placeholder: '请输入您的姓名' }
  private phoneConfig: TextInputConfig = { placeholder: '请输入手机号' }
  private addressConfig: TextInputConfig = { placeholder: '请输入详细配送地址' }
  private remarkConfig: TextInputConfig = { placeholder: '口味、辣度等特殊要求（选填）' }
  private textMargin: MarginConfig = { left: 12 }
  private rowPadding: PaddingConfig = { top: 8, bottom: 8 }
  private alipayRadio: RadioConfig = { value: 'alipay', group: 'payment' }
  private wechatRadio: RadioConfig = { value: 'wechat', group: 'payment' }
  private breakdownMargin: MarginConfig = { left: 16, right: 16, top: 8, bottom: 8 }
  private priceItemMargin: MarginConfig = { bottom: 8 }
  private dividerMargin: MarginConfig = { top: 8, bottom: 8 }
  private buttonMargin: MarginConfig = { left: 16, right: 16, bottom: 16 }
  private buttonTextMargin: MarginConfig = { left: 8 }

  aboutToAppear() {
    const params = router.getParams() as RouteParams | null
    if (params) {
      this.cartItems = params.cartItems || []
      this.totalPrice = params.totalPrice || 0
      this.totalQuantity = params.totalQuantity || 0
      this.calculateFinalPrice()
    }
  }

  calculateFinalPrice() {
    this.finalPrice = this.totalPrice + this.deliveryFee
  }

  // 提交订单
  async submitOrder() {
    // 验证客户信息
    if (!this.validateCustomerInfo()) {
      return
    }

    try {
      this.isSubmitting = true

      const orderItems: OrderItemData[] = this.cartItems.map((item: CartItem): OrderItemData => {
        const orderItem: OrderItemData = {
          dishId: item.dishId,
          quantity: item.quantity,
          price: item.price
        }
        return orderItem
      })

      const orderData: OrderData = {
        items: orderItems,
        totalAmount: this.finalPrice,
        customerInfo: this.customerInfo,
        paymentMethod: this.selectedPayment
      }

      // 使用类型转换函数解决 ArkTS 结构化类型问题
      const convertedOrderData = OrderDataConverter.convertToSubmitFormat(orderData)
      const result = await ApiService.submitOrder(convertedOrderData)


      if (result.code === 200) {
        // 清空购物车
        this.cartStore.clearCart()

        const successToast = new ToastMessage('订单提交成功！', 2000)
        promptAction.showToast(successToast)

        // 跳转到订单成功页面
        const orderData = result.data
        const params: OrderSuccessParams = {
          orderId: orderData.id,
          orderNumber: orderData.orderNumber
        }
        const routeConfig = new RouteConfig('pages/OrderSuccessPage', params)
        router.replaceUrl(routeConfig)
      } else {
        const failToast = new ToastMessage(result.message || '订单提交失败', 2000)
        promptAction.showToast(failToast)
      }
    } catch (error) {
      console.error('提交订单失败:', error)
      const errorToast = new ToastMessage('网络错误，请重试', 2000)
      promptAction.showToast(errorToast)
    } finally {
      this.isSubmitting = false
    }
  }

  validateCustomerInfo(): boolean {
    if (!this.customerInfo.name.trim()) {
      const toast = new ToastMessage('请输入姓名', 1500)
      promptAction.showToast(toast)
      return false
    }
    if (!this.customerInfo.phone.trim()) {
      const toast = new ToastMessage('请输入手机号', 1500)
      promptAction.showToast(toast)
      return false
    }
    if (!/^1[3-9]\d{9}$/.test(this.customerInfo.phone)) {
      const toast = new ToastMessage('手机号格式不正确', 1500)
      promptAction.showToast(toast)
      return false
    }
    if (!this.customerInfo.address.trim()) {
      const toast = new ToastMessage('请输入配送地址', 1500)
      promptAction.showToast(toast)
      return false
    }
    return true
  }

  build() {
    Column() {
      this.TitleBar()

      Scroll() {
        Column() {
          this.OrderSummary()
          this.CustomerInfoForm()
          this.PaymentMethod()
          this.PriceBreakdown()
        }
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      this.SubmitButton()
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

      Text('确认订单')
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
    .padding(this.titlePadding)
    .backgroundColor('#FFFFFF')
    .border(this.titleBorder)
  }

  @Builder OrderSummary() {
    Column() {
      Row() {
        Text('订单商品')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Blank()

        Text(`共${this.totalQuantity}件`)
          .fontSize(14)
          .fontColor('#999999')
      }
      .width('100%')
      .margin(this.itemMargin)

      ForEach(this.cartItems, (item: CartItem) => {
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
              .textOverflow(this.textOverflow)

            Text(`¥${item.price.toFixed(2)}`)
              .fontSize(12)
              .fontColor('#FF6B35')
              .margin(this.priceMargin)
          }
          .layoutWeight(1)
          .margin(this.columnMargin)
          .alignItems(HorizontalAlign.Start)

          Text(`x${item.quantity}`)
            .fontSize(14)
            .fontColor('#666666')
        }
        .width('100%')
        .padding(this.summaryPadding)
      })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(8)
    .margin(this.summaryMargin)
  }

  @Builder CustomerInfoForm() {
    Column() {
      Text('配送信息')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin(this.titleMargin)

      // 姓名输入
      Row() {
        Text('姓名')
          .fontSize(14)
          .fontColor('#333333')
          .width(60)

        TextInput(this.nameConfig)
          .layoutWeight(1)
          .height(40)
          .backgroundColor('#F8F8F8')
          .borderRadius(4)
          .padding(this.inputPadding)
          .onChange((value: string) => {
            this.customerInfo.name = value
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .margin(this.inputMargin)

      // 手机号输入
      Row() {
        Text('手机号')
          .fontSize(14)
          .fontColor('#333333')
          .width(60)

        TextInput(this.phoneConfig)
          .layoutWeight(1)
          .height(40)
          .backgroundColor('#F8F8F8')
          .borderRadius(4)
          .padding(this.inputPadding)
          .type(InputType.PhoneNumber)
          .onChange((value: string) => {
            this.customerInfo.phone = value
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .margin(this.inputMargin)

      // 地址输入
      Row() {
        Text('地址')
          .fontSize(14)
          .fontColor('#333333')
          .width(60)

        TextInput(this.addressConfig)
          .layoutWeight(1)
          .height(40)
          .backgroundColor('#F8F8F8')
          .borderRadius(4)
          .padding(this.inputPadding)
          .onChange((value: string) => {
            this.customerInfo.address = value
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .margin(this.inputMargin)

      // 备注输入
      Row() {
        Text('备注')
          .fontSize(14)
          .fontColor('#333333')
          .width(60)

        TextInput(this.remarkConfig)
          .layoutWeight(1)
          .height(40)
          .backgroundColor('#F8F8F8')
          .borderRadius(4)
          .padding(this.inputPadding)
          .onChange((value: string) => {
            this.customerInfo.remark = value
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(8)
    .margin(this.formMargin)
  }

  @Builder PaymentMethod() {
    Column() {
      Text('支付方式')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin(this.titleMargin)

      // 支付宝
      Row() {
        Image($r('app.media.ic_alipay'))
          .width(32)
          .height(32)

        Text('支付宝')
          .fontSize(14)
          .fontColor('#333333')
          .margin(this.textMargin)
          .layoutWeight(1)

        Radio(this.alipayRadio)
          .checked(this.selectedPayment === 0)
          .onChange((isChecked: boolean) => {
            if (isChecked) this.selectedPayment = 0
          })
      }
      .width('100%')
      .padding(this.rowPadding)
      .onClick(() => {
        this.selectedPayment = 0
      })

      // 微信支付
      Row() {
        Image($r('app.media.ic_wechat'))
          .width(32)
          .height(32)

        Text('微信支付')
          .fontSize(14)
          .fontColor('#333333')
          .margin(this.textMargin)
          .layoutWeight(1)

        Radio(this.wechatRadio)
          .checked(this.selectedPayment === 1)
          .onChange((isChecked: boolean) => {
            if (isChecked) this.selectedPayment = 1
          })
      }
      .width('100%')
      .padding(this.rowPadding)
      .onClick(() => {
        this.selectedPayment = 1
      })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(8)
    .margin(this.formMargin)
  }

  @Builder PriceBreakdown() {
    Column() {
      Text('费用明细')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin(this.titleMargin)

      Row() {
        Text('商品总价')
          .fontSize(14)
          .fontColor('#666666')

        Blank()

        Text(`¥${this.totalPrice.toFixed(2)}`)
          .fontSize(14)
          .fontColor('#333333')
      }
      .width('100%')
      .margin(this.priceItemMargin)

      Row() {
        Text('配送费')
          .fontSize(14)
          .fontColor('#666666')

        Blank()

        Text(`¥${this.deliveryFee.toFixed(2)}`)
          .fontSize(14)
          .fontColor('#333333')
      }
      .width('100%')
      .margin(this.priceItemMargin)

      Divider()
        .color('#F0F0F0')
        .margin(this.dividerMargin)

      Row() {
        Text('实付金额')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Blank()

        Text(`¥${this.finalPrice.toFixed(2)}`)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FF6B35')
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(8)
    .margin(this.breakdownMargin)
  }

  @Builder SubmitButton() {
    Button() {
      if (this.isSubmitting) {
        Row() {
          LoadingProgress()
            .width(20)
            .height(20)
            .color(Color.White)
          Text('提交中...')
            .fontSize(16)
            .fontColor(Color.White)
            .margin(this.buttonTextMargin)
        }
      } else {
        Text(`提交订单 ¥${this.finalPrice.toFixed(2)}`)
          .fontSize(16)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
      }
    }
    .width('calc(100% - 32vp)')
    .height(48)
    .backgroundColor('#FF6B35')
    .borderRadius(24)
    .margin(this.buttonMargin)
    .enabled(!this.isSubmitting)
    .onClick(() => {
      this.submitOrder()
    })
  }
}
