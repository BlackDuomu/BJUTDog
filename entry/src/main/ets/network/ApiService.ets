import http from '@ohos.net.http';
import { ApiResponse } from '../model/Common';
import { Banner } from '../model/Banner';
import { User, LoginRequest, RegisterRequest } from '../model/User';
import { EnvConfig } from '../common/constants';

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

}
