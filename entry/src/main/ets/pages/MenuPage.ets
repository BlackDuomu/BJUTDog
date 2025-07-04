import { Dish, DishCategory } from '../model/Dish'
import { ApiService } from '../network/ApiService'
import { CartStore } from '../store/CartStore'
import router from '@ohos.router'
import promptAction from '@ohos.promptAction'

@Entry
@Component
export struct MenuPage {
  @State categories: DishCategory[] = []
  @State dishes: Dish[] = []
  @State allDishes: Dish[] = []  // 存储所有菜品数据
  @State filteredDishes: Dish[] = []  // 添加缺失的filteredDishes属性
  @State selectedCategoryId: number = 0
  @State isLoading: boolean = true
  @State searchText: string = ''
  @State showSearch: boolean = false
  @State cartItemCount: number = 0  // 购物车商品数量
  @State cartTotalPrice: number = 0  // 购��车总价
  @State cartUpdateTrigger: number = 0  // 添加触发器状态，用于强制UI更新
  private cartStore: CartStore = CartStore.getInstance()
  private scroller: Scroller = new Scroller()

  aboutToAppear() {
    this.loadCategories()
    this.loadAllDishes()
    this.updateCartInfo()
    // 监听购物车变化
    this.cartStore.addListener(() => {
      this.updateCartInfo()
    })
  }

  // 更新购物车信息
  updateCartInfo() {
    const cartItems = this.cartStore.getCartItems()
    this.cartItemCount = cartItems.reduce((total, item) => total + item.quantity, 0)
    this.cartTotalPrice = cartItems.reduce((total, item) => total + (item.price * item.quantity), 0)
    // 更新触发器，强制UI重新渲染
    this.cartUpdateTrigger = Date.now()
  }

  // 添加到购物车
  addToCart(dish: Dish) {
    this.cartStore.addToCart(dish.id, dish.name, dish.imageUrl || '', dish.price)
    promptAction.showToast({
      message: `${dish.name} 已加入购物车`,
      duration: 1500
    })
  }

  // 跳转到购物车页面
  goToCart() {
    if (this.cartItemCount > 0) {
      router.pushUrl({
        url: 'pages/CartPage'
      })
    } else {
      promptAction.showToast({
        message: '购物车为空',
        duration: 1500
      })
    }
  }

  async loadCategories() {
    try {
      // 模拟分类数据，实际应从后端获取
      this.categories = [
        { id: 0, name: '全部', sort: 0 },
        { id: 1, name: '热菜', sort: 1 },
        { id: 2, name: '凉菜', sort: 2 },
        { id: 3, name: '汤类', sort: 3 },
        { id: 4, name: '主食', sort: 4 },
        { id: 5, name: '饮品', sort: 5 },
        { id: 6, name: '甜品', sort: 6 }
      ]
    } catch (error) {
      console.error('加载分类失败:', error)
    }
  }

  async loadAllDishes() {
    try {
      this.isLoading = true

      // 模拟菜品数据，按分类组织
      this.allDishes = [
        // 热菜类 (categoryId: 1)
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

        // 凉菜类 (categoryId: 2)
        {
          id: 5,
          name: '凉拌黄瓜',
          price: 8.0,
          imageUrl: $r('app.media.liangbanhuanggua'),
          description: '清爽爽口的凉拌黄瓜，夏日必备开胃菜',
          categoryId: 2,
          sales: 650,
          rating: 4.5,
          favorites: 320
        },
        {
          id: 6,
          name: '拍黄瓜',
          price: 10.0,
          imageUrl: $r('app.media.paihuanggua'),
          description: '蒜香浓郁的拍黄瓜，爽脆可口',
          categoryId: 2,
          sales: 580,
          rating: 4.4,
          favorites: 280
        },
        {
          id: 7,
          name: '凉拌木耳',
          price: 12.0,
          imageUrl: $r('app.media.liangbanmuer'),
          description: '黑木耳配胡萝卜丝，营养丰富',
          categoryId: 2,
          sales: 420,
          rating: 4.3,
          favorites: 200
        },

        // 汤类 (categoryId: 3)
        {
          id: 8,
          name: '西红柿鸡蛋汤',
          price: 15.0,
          imageUrl: $r('app.media.xihongshijidantang'),
          description: '酸甜开胃的家常汤品，营养丰富',
          categoryId: 3,
          sales: 890,
          rating: 4.6,
          favorites: 350
        },
        {
          id: 9,
          name: '紫菜蛋花汤',
          price: 12.0,
          imageUrl: $r('app.media.zicaidanhuatang'),
          description: '清淡鲜美的紫菜蛋花汤，口感顺滑',
          categoryId: 3,
          sales: 760,
          rating: 4.4,
          favorites: 300
        },
        {
          id: 10,
          name: '冬瓜排骨汤',
          price: 28.0,
          imageUrl: $r('app.media.dongguapaigutang'),
          description: '清热解腻的冬瓜排骨汤，汤鲜味美',
          categoryId: 3,
          sales: 640,
          rating: 4.7,
          favorites: 280
        },

        // 主食类 (categoryId: 4)
        {
          id: 11,
          name: '扬州炒饭',
          price: 18.0,
          imageUrl: $r('app.media.yangzhouchaofen'),
          description: '粒粒分明的扬州炒饭，配菜���富',
          categoryId: 4,
          sales: 1120,
          rating: 4.8,
          favorites: 480
        },
        {
          id: 12,
          name: '蛋炒饭',
          price: 12.0,
          imageUrl: $r('app.media.danchaofen'),
          description: '经典蛋炒饭，香喷喷的家常味道',
          categoryId: 4,
          sales: 950,
          rating: 4.5,
          favorites: 380
        },
        {
          id: 13,
          name: '牛肉面',
          price: 22.0,
          imageUrl: $r('app.media.niuroumian'),
          description: '劲道面条配香浓牛肉汤，料足味美',
          categoryId: 4,
          sales: 820,
          rating: 4.6,
          favorites: 360
        },

        // 饮品类 (categoryId: 5)
        {
          id: 14,
          name: '柠檬蜂蜜茶',
          price: 15.0,
          imageUrl: $r('app.media.ningmengfengmicha'),
          description: '清香的柠檬配天然蜂蜜，酸甜可口',
          categoryId: 5,
          sales: 680,
          rating: 4.5,
          favorites: 320
        },
        {
          id: 15,
          name: '珍珠奶茶',
          price: 18.0,
          imageUrl: $r('app.media.zhenzhunaicha'),
          description: '经典珍珠奶茶，Q弹珍珠配香浓奶茶',
          categoryId: 5,
          sales: 920,
          rating: 4.7,
          favorites: 450
        },
        {
          id: 16,
          name: '鲜榨橙汁',
          price: 20.0,
          imageUrl: $r('app.media.xinzhachengzhi'),
          description: '新鲜橙子现榨，维C丰富',
          categoryId: 5,
          sales: 540,
          rating: 4.6,
          favorites: 280
        },

        // 甜品类 (categoryId: 6)
        {
          id: 17,
          name: '提拉米苏',
          price: 25.0,
          imageUrl: $r('app.media.tilamisu'),
          description: '经典意式甜品，层次丰富口感顺滑',
          categoryId: 6,
          sales: 420,
          rating: 4.8,
          favorites: 250
        },
        {
          id: 18,
          name: '芒果布丁',
          price: 15.0,
          imageUrl: $r('app.media.mangguobuding'),
          description: '香甜芒果布丁，口感Q弹',
          categoryId: 6,
          sales: 380,
          rating: 4.5,
          favorites: 200
        },
        {
          id: 19,
          name: '红豆冰',
          price: 12.0,
          imageUrl: $r('app.media.hongdoubing'),
          description: '清甜红豆配刨冰，夏日消暑佳品',
          categoryId: 6,
          sales: 340,
          rating: 4.4,
          favorites: 180
        }
      ]

      // 过滤当前选中分类的菜品
      this.filteredDishes = this.selectedCategoryId === 0
        ? this.allDishes
        : this.allDishes.filter(dish => dish.categoryId === this.selectedCategoryId)

    } catch (error) {
      console.error('加载菜品数据失败:', error)
    } finally {
      this.isLoading = false
    }
  }

  filterDishesByCategory(categoryId: number) {
    if (categoryId === 0) {
      // 显示所有菜品
      this.dishes = [...this.allDishes]
    } else {
      // 按分类过滤菜品
      this.dishes = this.allDishes.filter(dish => dish.categoryId === categoryId)
    }
  }

  onCategoryChange(categoryId: number) {
    this.selectedCategoryId = categoryId
    this.filterDishesByCategory(categoryId)
  }

  // 搜索功能
  onSearchChange(searchText: string) {
    this.searchText = searchText
    if (searchText.trim() === '') {
      // 如果搜索框为空，显示当前分类的所有菜品
      this.filterDishesByCategory(this.selectedCategoryId)
    } else {
      // 在当前分类的菜品中搜索
      let filteredDishes = this.selectedCategoryId === 0 ?
        this.allDishes :
        this.allDishes.filter(dish => dish.categoryId === this.selectedCategoryId)

      this.dishes = filteredDishes.filter(dish =>
        dish.name.toLowerCase().includes(searchText.toLowerCase()) ||
        (dish.description && dish.description.toLowerCase().includes(searchText.toLowerCase()))
      )
    }
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        // 搜索栏
        this.SearchBar()

        Row() {
          // 左侧分类列表
          this.CategoryList()

          // 右侧菜品列表
          this.DishList()
        }
        .width('100%')
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')

      // 悬浮购物车按钮
      this.CartFloatingButton()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  // 悬浮购物车按钮
  @Builder CartFloatingButton() {
    if (this.cartItemCount > 0) {
      Button() {
        Row() {
          Stack() {
            Circle({ width: 40, height: 40 })
              .fill('#FF6B35')

            Text('🛒')
              .fontSize(20)

            if (this.cartItemCount > 0) {
              Text(`${this.cartItemCount > 99 ? '99+' : this.cartItemCount}`)
                .fontSize(10)
                .fontColor(Color.White)
                .backgroundColor('#FF3D71')
                .borderRadius(8)
                .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                .position({ x: 28, y: -4 })
            }
          }
          .margin({ right: 12 })

          Column() {
            Text(`¥${this.cartTotalPrice.toFixed(2)}`)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
            Text(`共${this.cartItemCount}件`)
              .fontSize(10)
              .fontColor('#FFE0B2')
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Text('去结算')
            .fontSize(14)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Bold)
            .margin({ left: 20 })
        }
        .padding({ left: 8, right: 16 })
      }
      .width('calc(100% - 32vp)')
      .height(56)
      .backgroundColor('#FF6B35')
      .borderRadius(28)
      .margin({ left: 16, right: 16, bottom: 16 })
      .onClick(() => {
        this.goToCart()
      })
      .shadow({
        radius: 8,
        color: '#4DFF6B35',
        offsetX: 0,
        offsetY: 4
      })
    }
  }

  @Builder SearchBar() {
    Row() {
      if (this.showSearch) {
        TextInput({ placeholder: '搜索菜品...', text: this.searchText })
          .layoutWeight(1)
          .height(36)
          .backgroundColor('#F0F0F0')
          .borderRadius(18)
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.onSearchChange(value)
          })

        Button('取消')
          .height(36)
          .backgroundColor(Color.Transparent)
          .fontColor('#FF6B35')
          .margin({ left: 12 })
          .onClick(() => {
            this.showSearch = false
            this.searchText = ''
            this.filterDishesByCategory(this.selectedCategoryId)
          })
      } else {
        Text('菜品列表')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Blank()

        Image($r('app.media.app_foreground'))
          .width(24)
          .height(24)
          .fillColor('#666666')
          .onClick(() => {
            this.showSearch = true
          })
      }
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor(Color.White)
  }

  @Builder CategoryList() {
    List() {
      ForEach(this.categories, (category: DishCategory) => {
        ListItem() {
          Text(category.name)
            .fontSize(14)
            .fontColor(this.selectedCategoryId === category.id ? '#FF6B35' : '#666666')
            .fontWeight(this.selectedCategoryId === category.id ? FontWeight.Medium : FontWeight.Normal)
            .textAlign(TextAlign.Center)
            .width('100%')
            .height(48)
            .backgroundColor(this.selectedCategoryId === category.id ? Color.White : '#F5F5F5')
            .onClick(() => {
              this.onCategoryChange(category.id)
            })
        }
      })
    }
    .width(80)
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder DishList() {
    if (this.isLoading) {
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
    } else if (this.dishes.length === 0) {
      Column() {
        Text('暂无菜品')
          .fontSize(16)
          .fontColor('#999999')
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor(Color.White)
    } else {
      List({ scroller: this.scroller }) {
        ForEach(this.dishes, (dish: Dish) => {
          ListItem() {
            this.DishItem(dish)
          }
        })
      }
      .width('100%')
      .height('100%')
      .backgroundColor(Color.White)
      .padding({ left: 16, right: 16 })
      .divider({
        strokeWidth: 1,
        color: '#F0F0F0',
        startMargin: 0,
        endMargin: 0
      })
    }
  }

  @Builder DishItem(dish: Dish) {
    Row() {
      Image(dish.imageUrl || $r('app.media.default_dish'))
        .width(80)
        .height(80)
        .objectFit(ImageFit.Cover)
        .borderRadius(8)

      Column() {
        Text(dish.name)
          .fontSize(16)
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
          Text(`销量${dish.sales || 0}`)
            .fontSize(12)
            .fontColor('#999999')

          Text('★')
            .fontSize(12)
            .fontColor('#FFD700')
            .margin({ left: 12 })

          Text(`${dish.rating || 0}`)
            .fontSize(12)
            .fontColor('#999999')
            .margin({ left: 2 })
        }
        .margin({ top: 8 })

        Row() {
          Text(`¥${dish.price.toFixed(2)}`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF6B35')

          Blank()

          this.AddToCartButton(dish)
        }
        .width('100%')
        .margin({ top: 8 })
      }
      .layoutWeight(1)
      .margin({ left: 12 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({ top: 16, bottom: 16 })
    .alignItems(VerticalAlign.Top)
  }

  @Builder AddToCartButton(dish: Dish) {
    // 使用cartUpdateTrigger强制UI更新 - 关键修复
    // let quantity = this.cartStore.getDishQuantity(dish.id)
    // let hasItems = quantity > 0

    // 添加cartUpdateTrigger的依赖，��保UI能够响应状态变化
    if (this.cartUpdateTrigger && this.cartStore.getDishQuantity(dish.id) === 0) {
      // 使用适合列表布局的小尺寸按钮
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
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .onClick(() => {
        this.cartStore.addToCart(dish.id, dish.name, dish.imageUrl || '', dish.price)
        try {
          promptAction.showToast({
            message: `${dish.name} 已加入购物车`,
            duration: 1000
          })
        } catch (error) {
          console.log('Toast显示失败:', error)
        }
      })
    } else if (this.cartUpdateTrigger && this.cartStore.getDishQuantity(dish.id) > 0) {
      // 使用紧凑型数量选择器，适合列表布局
      Row({ space: 4 }) {
        Stack() {
          Circle({ width: 20, height: 20 })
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
          if (this.cartStore.getDishQuantity(dish.id) > 1) {
            this.cartStore.updateQuantity(dish.id, this.cartStore.getDishQuantity(dish.id) - 1)
          } else {
            this.cartStore.removeFromCart(dish.id)
          }
        })

        // 数量显示 - 紧凑尺寸
        Text(`${this.cartStore.getDishQuantity(dish.id)}`)
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .textAlign(TextAlign.Center)
          .width(18)
          .height(20)
          .backgroundColor('#F8F8F8')
          .borderRadius(3)

        Stack() {
          Circle({ width: 20, height: 20 })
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
        })
      }
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
    } else {
      // 默认显示添加按钮（兼容性处理）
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
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .onClick(() => {
        this.cartStore.addToCart(dish.id, dish.name, dish.imageUrl || '', dish.price)
        try {
          promptAction.showToast({
            message: `${dish.name} 已加入购物车`,
            duration: 1000
          })
        } catch (error) {
          console.log('Toast显示失败:', error)
        }
      })
    }
  }
}
