import { Dish, DishCategory } from '../model/Dish'
import { ApiService } from '../network/ApiService'
import { CartStore } from '../store/CartStore'
@Entry
@Component
export struct MenuPage {
  @State categories: DishCategory[] = []
  @State dishes: Dish[] = []
  @State selectedCategoryId: number = 0
  @State isLoading: boolean = true
  @State searchText: string = ''
  @State showSearch: boolean = false
  private cartStore: CartStore = CartStore.getInstance()
  private scroller: Scroller = new Scroller()

  aboutToAppear() {
    this.loadCategories()
    this.loadDishes()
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

  async loadDishes(categoryId?: number) {
    try {
      this.isLoading = true
      const result = await ApiService.getDishList(categoryId)

      if (result.code === 200) {
        this.dishes = result.data || []
      }
    } catch (error) {
      console.error('加载菜品失败:', error)
    } finally {
      this.isLoading = false
    }
  }

  onCategoryChange(categoryId: number) {
    this.selectedCategoryId = categoryId
    this.loadDishes(categoryId === 0 ? undefined : categoryId)
  }

  build() {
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
    .backgroundColor('#F5F5F5')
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
            this.searchText = value
            // 实现搜索逻辑
          })

        Button('取消')
          .height(36)
          .backgroundColor(Color.Transparent)
          .fontColor('#FF6B35')
          .margin({ left: 12 })
          .onClick(() => {
            this.showSearch = false
            this.searchText = ''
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
          Text(`销量${dish.sales}`)
            .fontSize(12)
            .fontColor('#999999')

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
    if (this.cartStore.getDishQuantity(dish.id) === 0) {
      Button('+')
        .width(32)
        .height(32)
        .fontSize(16)
        .fontColor(Color.White)
        .backgroundColor('#FF6B35')
        .borderRadius(16)
        .onClick(() => {
          this.cartStore.addToCart(dish.id, dish.name, dish.imageUrl || '', dish.price)
        })
    } else {
      Row() {
        Button('-')
          .width(28)
          .height(28)
          .fontSize(16)
          .fontColor('#FF6B35')
          .backgroundColor(Color.White)
          .border({ width: 1, color: '#FF6B35' })
          .borderRadius(14)
          .onClick(() => {
            this.cartStore.updateQuantity(dish.id, this.cartStore.getDishQuantity(dish.id) - 1)
          })

        Text(`${this.cartStore.getDishQuantity(dish.id)}`)
          .fontSize(16)
          .fontColor('#333333')
          .margin({ left: 12, right: 12 })
          .minFontSize(14)

        Button('+')
          .width(28)
          .height(28)
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .borderRadius(14)
          .onClick(() => {
            this.cartStore.updateQuantity(dish.id, this.cartStore.getDishQuantity(dish.id) + 1)
          })
      }
    }
  }
}
