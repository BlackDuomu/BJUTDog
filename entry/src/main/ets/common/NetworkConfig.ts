/**
 * 网络配置类 - TypeScript版本
 */
export class NetworkConfig {
  private static readonly DEVELOPMENT_URL = 'http://169.254.101.43:8081/api';
  private static readonly PRODUCTION_URL = 'https://your-production-api.com/api';
  private static readonly CURRENT_ENV = 'DEVELOPMENT';

  /**
   * 获取当前环境的API地址
   */
  static getCurrentUrl(): string {
    if (this.CURRENT_ENV === 'DEVELOPMENT') {
      return this.DEVELOPMENT_URL;
    } else {
      return this.PRODUCTION_URL;
    }
  }
}
