// 基础服务配置
export const BaseConfig = {
  REQUEST_TIMEOUT: 30000,  // 接口超时时间（毫秒）
  MAX_RETRY_COUNT: 3,      // 最大重试次数
  API_VERSION: "v1.0.0"    // 接口版本号
};

// 环境配置
export const EnvConfig = {
  DEVELOPMENT: "http://192.168.31.142 :8081",  // 开发环境（本地IP）
  PRODUCTION: "https://api.bjutdog.com",      // 生产环境
  CURRENT: "DEVELOPMENT"  // 当前使用的环境
};

// 接口路径配置
export const ApiEndpoints = {
  AD: {
    SPLASH: "/api/ad/splash",           // 启动页广告
    BANNER: "/api/ad/banner",           // 横幅广告
    CONFIG: "/api/ad/config"            // 广告配置
  },
  AUTH: {
    LOGIN: "/api/auth/login",           // 用户登录
    REGISTER: "/api/auth/register",     // 用户注册
    LOGOUT: "/api/auth/logout",         // 退出登录
    REFRESH_TOKEN: "/api/auth/refresh"  // 刷新Token
  },
  USER: {
    PROFILE: "/api/user/profile",       // 用户信息
    UPDATE_PROFILE: "/api/user/update", // 更新用户信息
    AVATAR: "/api/user/avatar",         // 头像上传
    ADDRESS: "/api/user/address",       // 收货地址管理
    FAVORITES: "/api/user/favorites"    // 收藏商品
  },
  MENU: {
    CATEGORIES: "/api/menu/categories", // 菜品分类
    DISHES: "/api/menu/dishes",         // 菜品列表
    DISH_DETAIL: "/api/menu/dish",      // 菜品详情
    SEARCH: "/api/menu/search"          // 菜品搜索
  },
  ORDER: {
    CREATE: "/api/order/create",        // 创建订单
    LIST: "/api/order/list",            // 订单列表
    DETAIL: "/api/order/detail",        // 订单详情
    CANCEL: "/api/order/cancel",        // 取消订单
    STATUS: "/api/order/status"         // 订单状态查询
  },
  CART: {
    ADD: "/api/cart/add",               // 添加到购物车
    LIST: "/api/cart/list",             // 购物车列表
    UPDATE: "/api/cart/update",         // 更新购物车
    REMOVE: "/api/cart/remove",         // 移除购物车商品
    CLEAR: "/api/cart/clear"            // 清空购物车
  },
  PAYMENT: {
    CREATE: "/api/payment/create",      // 创建支付
    CALLBACK: "/api/payment/callback",  // 支付回调
    STATUS: "/api/payment/status"       // 支付状态查询
  }
};

// 错误码映射表
export const ErrorMessages = {
  "200": "操作成功",
  "400": "请求参数错误",
  "401": "未授权访问，请重新登录",
  "403": "权限不足",
  "404": "请求的资源不存在",
  "500": "服务器内部错误",
  "1001": "用户名或密码错误",
  "1002": "用户已存在",
  "1003": "Token已过期",
  "2001": "菜品不存在",
  "2002": "菜品已下架",
  "3001": "订单不存在",
  "3002": "订单状态错误",
  "3003": "订单已取消",
  "4001": "购物车为空",
  "4002": "商品库存不足",
  "5001": "支付失败",
  "5002": "支付超时",
  "ECONNABORTED": "请求超时，请检查网络连接"
};

// 订单状态常量
export const OrderStatus = {
  PENDING: 0,      // 待支付
  PAID: 1,         // 已支付
  PREPARING: 2,    // 制作中
  READY: 3,        // 待取餐
  COMPLETED: 4,    // 已完成
  CANCELLED: 5     // 已取消
};

// 支付方式常量
export const PaymentType = {
  WECHAT: 1,       // 微信支付
  ALIPAY: 2,       // 支付宝
  CAMPUS_CARD: 3   // 校园卡
};

// 广告类型常量
export const AdType = {
  SPLASH: 1,      // 启动页广告
  BANNER: 2,      // 横幅广告
  POPUP: 3        // 弹窗广告
};
