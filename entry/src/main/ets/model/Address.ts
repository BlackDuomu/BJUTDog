// 地址相关的数据模型
export interface Address {
  id?: number;
  userId: number;
  consignee: string;
  phone: string;
  province: string;
  city: string;
  district: string;
  detail: string;
  longitude?: number;
  latitude?: number;
  isDefault: number;
  createTime?: string;
  updateTime?: string;
}

export interface AddressRequest {
  userId: number;
  consignee: string;
  phone: string;
  province: string;
  city: string;
  district: string;
  detail: string;
  longitude?: number;
  latitude?: number;
  isDefault?: number;
}
