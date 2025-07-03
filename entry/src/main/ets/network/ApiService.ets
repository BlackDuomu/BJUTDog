import http from '@ohos.net.http';
import { ApiResponse } from '../model/Common';
import { Banner } from '../model/Banner';
import { Dish } from '../model/Dish';
import { User, LoginRequest, RegisterRequest } from '../model/User';
import { Order } from '../model/Order';
import { EnvConfig } from '../common/constants';

/**
 * 订单提交数据接口
 */
export interface OrderSubmitData {
  items: OrderItemData[];
  totalAmount: number;
}

/**
 * 订单项数据接口
 */
export interface OrderItemData {
  dishId: number;
  quantity: number;
  price: number;
}

/**
 * 登录响应数据接口
 */
interface LoginResponseData {
  token: string;
  user: User;
}

/**
 * API服务类
 */
export class ApiService {
  private static readonly BASE_URL = EnvConfig.getCurrentUrl();

  /**
   * 发送HTTP请求
   */
  private static async request<T>(
    url: string,
    method: http.RequestMethod = http.RequestMethod.GET,
    data?: Object
  ): Promise<ApiResponse<T>> {
    return new Promise((resolve, reject) => {
      const httpRequest = http.createHttp();

      const options: http.HttpRequestOptions = {
        method: method,
        header: {
          'Content-Type': 'application/json',
          'Authorization': ApiService.getToken()
        },
        extraData: data ? JSON.stringify(data) : undefined
      };

      httpRequest.request(ApiService.BASE_URL + url, options, (err, data) => {
        if (!err) {
          try {
            const response = JSON.parse(data.result.toString()) as ApiResponse<T>;
            resolve(response);
          } catch (parseError) {
            reject(parseError);
          }
        } else {
          reject(err);
        }
        httpRequest.destroy();
      });
    });
  }

  /**
   * 获取存储的token
   */
  private static getToken(): string {
    // 从preferences中获取token
    const token = AppStorage.Get('userToken') as string;
    return token ? `Bearer ${token}` : '';
  }

  /**
   * 保存token
   */
  static saveToken(token: string): void {
    AppStorage.SetOrCreate('userToken', token);
  }

  /**
   * 清除token
   */
  static clearToken(): void {
    AppStorage.Delete('userToken');
  }

  // ================ 轮播图相关API ================
  /**
   * 获取轮播图列表
   */
  static async getBanners(): Promise<ApiResponse<Banner[]>> {
    return ApiService.request<Banner[]>('/banner/list');
  }

  // ================ 菜品相关API ================
  /**
   * 获取推荐菜品
   */
  static async getRecommendDishes(): Promise<ApiResponse<Dish[]>> {
    return ApiService.request<Dish[]>('/dish/recommend');
  }

  /**
   * 获取菜品列表
   */
  static async getDishList(categoryId?: number): Promise<ApiResponse<Dish[]>> {
    const url = categoryId ? `/dish/list?categoryId=${categoryId}` : '/dish/list';
    return ApiService.request<Dish[]>(url);
  }

  /**
   * 获取热销菜品排行
   */
  static async getDishRank(): Promise<ApiResponse<Dish[]>> {
    return ApiService.request<Dish[]>('/dish/rank');
  }

  /**
   * 获取菜品详情
   */
  static async getDishDetail(dishId: number): Promise<ApiResponse<Dish>> {
    return ApiService.request<Dish>(`/dish/${dishId}`);
  }

  // ================ 用户相关API ================
  /**
   * 用户登录
   */
  static async login(loginData: LoginRequest): Promise<ApiResponse<LoginResponseData>> {
    return ApiService.request<LoginResponseData>('/user/login', http.RequestMethod.POST, loginData);
  }

  /**
   * 用户注册
   */
  static async register(registerData: RegisterRequest): Promise<ApiResponse<User>> {
    return ApiService.request<User>('/user/register', http.RequestMethod.POST, registerData);
  }

  /**
   * 获取用户信息
   */
  static async getUserInfo(): Promise<ApiResponse<User>> {
    return ApiService.request<User>('/user/info');
  }

  /**
   * 用户登出
   */
  static async logout(): Promise<ApiResponse<ESObject>> {
    return ApiService.request<ESObject>('/user/logout', http.RequestMethod.POST);
  }

  // ================ 订单相关API ================
  /**
   * 获取订单历史
   */
  static async getOrderHistory(): Promise<ApiResponse<Order[]>> {
    return ApiService.request<Order[]>('/order/history');
  }

  /**
   * 提交订单
   */
  static async submitOrder(orderData: OrderSubmitData): Promise<ApiResponse<Order>> {
    return ApiService.request<Order>('/order/submit', http.RequestMethod.POST, orderData);
  }

  /**
   * 获取订单详情
   */
  static async getOrderDetail(orderId: number): Promise<ApiResponse<Order>> {
    return ApiService.request<Order>(`/order/${orderId}`);
  }

  // ================ 购物车相关API ================
  /**
   * 获取购物车列表
   */
  static async getCartList(): Promise<ApiResponse<ESObject[]>> {
    return ApiService.request<ESObject[]>('/cart/list');
  }

  /**
   * 添加到购物车
   */
  static async addToCart(dishId: number, quantity: number): Promise<ApiResponse<ESObject>> {
    const requestData: ESObject = {};
    requestData.dishId = dishId;
    requestData.quantity = quantity;
    return ApiService.request<ESObject>('/cart/add', http.RequestMethod.POST, requestData);
  }

  /**
   * 更新购物车商品数量
   */
  static async updateCart(cartId: number, quantity: number): Promise<ApiResponse<ESObject>> {
    const requestData: ESObject = {};
    requestData.cartId = cartId;
    requestData.quantity = quantity;
    return ApiService.request<ESObject>('/cart/update', http.RequestMethod.PUT, requestData);
  }

  /**
   * 删除购物车商品
   */
  static async removeFromCart(cartId: number): Promise<ApiResponse<ESObject>> {
    return ApiService.request<ESObject>(`/cart/remove/${cartId}`, http.RequestMethod.DELETE);
  }
}
