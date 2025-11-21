import http from '@ohos.net.http';
import { NetworkConfig } from '../common/NetworkConfig';

export class HttpUtil {
  private static readonly BASE_URL = NetworkConfig.getCurrentUrl();

  /**
   * GET请求
   */
  static async get(url: string): Promise<any> {
    return this.request('GET', url);
  }

  /**
   * POST请求
   */
  static async post(url: string, data?: any): Promise<any> {
    return this.request('POST', url, data);
  }

  /**
   * PUT请求
   */
  static async put(url: string, data?: any): Promise<any> {
    return this.request('PUT', url, data);
  }

  /**
   * DELETE请求
   */
  static async delete(url: string): Promise<any> {
    return this.request('DELETE', url);
  }

  /**
   * 通用请求方法
   */
  private static async request(method: string, url: string, data?: any): Promise<any> {
    const fullUrl = url.startsWith('http') ? url : `${this.BASE_URL}${url}`;

    console.log(`发起${method}请求: ${fullUrl}`);
    if (data) {
      console.log('请求数据:', JSON.stringify(data));
    }

    const httpRequest = http.createHttp();

    try {
      // 获取用户token
      const token = AppStorage.Get('userToken') as string;
      const headers: Record<string, string> = {
        'Content-Type': 'application/json',
      };

      // 如果有token，添加到请求头
      if (token) {
        headers['Authorization'] = `Bearer ${token}`;
        console.log('添加Authorization头:', `Bearer ${token.substring(0, 20)}...`);
      } else {
        console.log('未找到用户token');
      }

      const response = await httpRequest.request(fullUrl, {
        method: method as http.RequestMethod,
        header: headers,
        extraData: data ? JSON.stringify(data) : undefined,
        connectTimeout: 60000,
        readTimeout: 60000
      });

      console.log(`响应状态码: ${response.responseCode}`);
      console.log(`响应内容: ${response.result}`);

      if (response.responseCode === 200) {
        try {
          return JSON.parse(response.result as string);
        } catch (parseError) {
          console.error('JSON解析失败:', parseError);
          throw new Error(`响应数据解析失败: ${response.result}`);
        }
      } else {
        throw new Error(`HTTP请求失败: 状态码${response.responseCode}, 响应: ${response.result}`);
      }
    } catch (error) {
      // 改进错误日志输出
      if (error instanceof Error) {
        console.error('HTTP请求异常:', error.message);
        throw new Error(`网络请求失败: ${error.message}`);
      } else {
        console.error('HTTP请求异常:', JSON.stringify(error));
        throw new Error(`网络请求失败: ${JSON.stringify(error)}`);
      }
    } finally {
      httpRequest.destroy();
    }
  }
}
