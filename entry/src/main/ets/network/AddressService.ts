import { Address, AddressRequest } from '../model/Address';
import { ApiResponse } from '../model/ApiResponse';
import { HttpUtil } from './HttpUtil';

export class AddressService {
  /**
   * 获取用户地址列表
   */
  static async getAddressList(userId: number): Promise<ApiResponse<Address[]>> {
    try {
      const response = await HttpUtil.get(`/address/list?userId=${userId}`);
      return response;
    } catch (error) {
      console.error('获取地址列表失败:', error);
      throw error;
    }
  }

  /**
   * 添加地址
   */
  static async addAddress(address: AddressRequest): Promise<ApiResponse<string>> {
    try {
      const response = await HttpUtil.post(`/address/add`, address);
      return response;
    } catch (error) {
      console.error('添加地址失败:', error);
      throw error;
    }
  }

  /**
   * 更新地址
   */
  static async updateAddress(address: Address): Promise<ApiResponse<string>> {
    try {
      const response = await HttpUtil.put(`/address/update`, address);
      return response;
    } catch (error) {
      console.error('更新地址失败:', error);
      throw error;
    }
  }

  /**
   * 删除地址
   */
  static async deleteAddress(id: number): Promise<ApiResponse<string>> {
    try {
      const response = await HttpUtil.delete(`/address/delete/${id}`);
      return response;
    } catch (error) {
      console.error('删除地址失败:', error);
      throw error;
    }
  }

  /**
   * 设置默认地址
   */
  static async setDefaultAddress(userId: number, addressId: number): Promise<ApiResponse<string>> {
    try {
      const response = await HttpUtil.put(`/address/setDefault?userId=${userId}&addressId=${addressId}`);
      return response;
    } catch (error) {
      console.error('设置默认地址失败:', error);
      throw error;
    }
  }

  /**
   * 获取默认地址
   */
  static async getDefaultAddress(userId: number): Promise<ApiResponse<Address>> {
    try {
      const response = await HttpUtil.get(`/address/default?userId=${userId}`);
      return response;
    } catch (error) {
      console.error('获取默认地址失败:', error);
      throw error;
    }
  }
}
