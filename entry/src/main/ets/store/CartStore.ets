import { CartItem } from '../model/Order';

/**
 * 购物车状态管理
 */
export class CartStore {
  private static instance: CartStore;
  private cartItems: CartItem[] = [];
  private listeners: (() => void)[] = [];

  private constructor() {}

  static getInstance(): CartStore {
    if (!CartStore.instance) {
      CartStore.instance = new CartStore();
    }
    return CartStore.instance;
  }

  /**
   * 添加监听器
   */
  addListener(listener: () => void): void {
    this.listeners.push(listener);
  }

  /**
   * 移除监听器
   */
  removeListener(listener: () => void): void {
    const index = this.listeners.indexOf(listener);
    if (index > -1) {
      this.listeners.splice(index, 1);
    }
  }

  /**
   * 通知监听器
   */
  private notifyListeners(): void {
    this.listeners.forEach(listener => listener());
  }

  /**
   * 获取购物车商品列表
   */
  getCartItems(): CartItem[] {
    return [...this.cartItems];
  }

  /**
   * 获取指定菜品的数量
   */
  getDishQuantity(dishId: number): number {
    const item = this.cartItems.find(item => item.dishId === dishId);
    return item ? item.quantity : 0;
  }

  /**
   * 获取购物车总数量
   */
  getTotalQuantity(): number {
    return this.cartItems.reduce((total, item) => total + item.quantity, 0);
  }

  /**
   * 获取购物车总价格
   */
  getTotalPrice(): number {
    return this.cartItems.reduce((total, item) => total + (item.price * item.quantity), 0);
  }

  /**
   * 添加商品到购物车
   */
  addToCart(dishId: number, dishName: string, dishImage: Resource | string, price: number, quantity: number = 1): void {
    const existingItem = this.cartItems.find(item => item.dishId === dishId);

    if (existingItem) {
      existingItem.quantity += quantity;
    } else {
      this.cartItems.push({
        dishId,
        dishName,
        dishImage,
        price,
        quantity
      });
    }

    this.notifyListeners();
  }

  /**
   * 更新商品数量
   */
  updateQuantity(dishId: number, quantity: number): void {
    const item = this.cartItems.find(item => item.dishId === dishId);
    if (item) {
      if (quantity <= 0) {
        this.removeFromCart(dishId);
      } else {
        item.quantity = quantity;
        this.notifyListeners();
      }
    }
  }

  /**
   * 从购物车移除商品
   */
  removeFromCart(dishId: number): void {
    const index = this.cartItems.findIndex(item => item.dishId === dishId);
    if (index > -1) {
      this.cartItems.splice(index, 1);
      this.notifyListeners();
    }
  }

  /**
   * 清空购物车
   */
  clearCart(): void {
    this.cartItems = [];
    this.notifyListeners();
  }
}

