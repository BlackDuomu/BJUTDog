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
  // 运动应用扩展字段
  realName?: string;        // 真实姓名
  studentId?: string;       // 学号
  age?: number;             // 年龄
  gender?: string;          // 性别：'男' | '女'
  height?: number;          // 身高（厘米）
  weight?: number;          // 体重（千克）
  targetWeight?: number;    // 目标体重（千克）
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
