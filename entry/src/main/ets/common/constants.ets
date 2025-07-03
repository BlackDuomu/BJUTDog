/**
 * API接口端点配置类
 */

// 定义各个模块的接口
interface AdEndpoints {
  SPLASH: string;
}

interface BannerEndpoints {
  LIST: string;
}

interface DishEndpoints {
  RECOMMEND: string;
  LIST: string;
  RANK: string;
  DETAIL: string;
}

interface UserEndpoints {
  LOGIN: string;
  REGISTER: string;
  INFO: string;
  LOGOUT: string;
}

interface OrderEndpoints {
  HISTORY: string;
  SUBMIT: string;
  DETAIL: string;
}

interface CartEndpoints {
  LIST: string;
  ADD: string;
  UPDATE: string;
  REMOVE: string;
}

class ApiEndpointsClass {
  // 广告相关接口
  AD: AdEndpoints = {
    SPLASH: '/api/ad/splash'
  }

  // 轮播图接口
  BANNER: BannerEndpoints = {
    LIST: '/api/banner/list'
  }

  // 菜品相关接口
  DISH: DishEndpoints = {
    RECOMMEND: '/api/dish/recommend',
    LIST: '/api/dish/list',
    RANK: '/api/dish/rank',
    DETAIL: '/api/dish'
  }

  // 用户相关接口
  USER: UserEndpoints = {
    LOGIN: '/api/user/login',
    REGISTER: '/api/user/register',
    INFO: '/api/user/info',
    LOGOUT: '/api/user/logout'
  }

  // 订单相关接口
  ORDER: OrderEndpoints = {
    HISTORY: '/api/order/history',
    SUBMIT: '/api/order/submit',
    DETAIL: '/api/order'
  }

  // 购物车相关接口
  CART: CartEndpoints = {
    LIST: '/api/cart/list',
    ADD: '/api/cart/add',
    UPDATE: '/api/cart/update',
    REMOVE: '/api/cart/remove'
  }
}

/**
 * 环境配置类
 */
class EnvConfigClass {
  DEVELOPMENT: string = 'http://169.254.101.43:8081/api'
  PRODUCTION: string = 'https://your-production-api.com/api'
  CURRENT: string = 'DEVELOPMENT' // 当前使用的环境

  getCurrentUrl(): string {
    if (this.CURRENT === 'DEVELOPMENT') {
      return this.DEVELOPMENT
    } else {
      return this.PRODUCTION
    }
  }
}

// 导出实例
export const ApiEndpoints = new ApiEndpointsClass()
export const EnvConfig = new EnvConfigClass()
