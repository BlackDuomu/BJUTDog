/**
 * 订单数据模型
 */
export interface Order {
  id: number;
  userId: number;
  orderNumber: string;
  totalAmount: number;
  status: number;
  statusText: string;
  createTime: string;
  orderItems: OrderItem[];
}

/**
 * 订单项模型
 */
export interface OrderItem {
  id: number;
  orderId: number;
  dishId: number;
  dishName: string;
  dishImage: string;
  price: number;
  quantity: number;
  amount: number;
}

/**
 * 购物车项模型
 */
export interface CartItem {
  dishId: number;
  dishName: string;
  dishImage: Resource | string;
  price: number;
  quantity: number;
}
