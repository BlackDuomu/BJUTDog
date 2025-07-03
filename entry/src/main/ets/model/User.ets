/**
 * 用户数据模型
 */
export interface User {
  id: number;
  username: string;
  phone: string;
  avatar?: string;
  nickname?: string;
  createTime: string;
}

/**
 * 登录请求模型
 */
export interface LoginRequest {
  phone: string;
  password: string;
}

/**
 * 注册请求模型
 */
export interface RegisterRequest {
  username: string;
  password: string;
  phone: string;
  email?: string;
}
