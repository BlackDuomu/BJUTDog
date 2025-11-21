import { AmapGeocodingService } from './AmapGeocodingService';
import { MockGeocodingService } from './MockGeocodingService';
import { AddressInfo, POIInfo, CoordinateInfo } from './GeocodingTypes';

/**
 * 统一的地理编码服务
 * 会自动检测是否配置了真实API密钥，没有则使用模拟服务
 */
export class GeocodingService {

  /**
   * 根据坐标获取地址信息
   * @param latitude 纬度
   * @param longitude 经度
   * @returns 地址信息
   */
  static async getAddressByCoordinates(latitude: number, longitude: number): Promise<AddressInfo> {
    try {
      // 检查是否配置了真实API密钥
      if (AmapGeocodingService.isApiKeyConfigured()) {
        console.log('使用高德地图真实API进行逆地理编码');
        const result = await AmapGeocodingService.getAddressByCoordinates(latitude, longitude);
        const addressInfo: AddressInfo = {
          formattedAddress: result.formattedAddress,
          province: result.province,
          city: result.city,
          district: result.district,
          street: result.street,
          streetNumber: result.streetNumber
        };
        return addressInfo;
      } else {
        console.log('使用模拟地理编码服务');
        return await MockGeocodingService.getAddressByCoordinates(latitude, longitude);
      }
    } catch (error) {
      console.error('逆地理编码失败，使用模拟服务:', error);
      // 如果真实API失败，降级到模拟服务
      return await MockGeocodingService.getAddressByCoordinates(latitude, longitude);
    }
  }

  /**
   * 根据坐标获取附近的POI（兴趣点）
   * @param latitude 纬度
   * @param longitude 经度
   * @returns POI列表
   */
  static async getNearbyPOI(latitude: number, longitude: number): Promise<Array<POIInfo>> {
    try {
      if (AmapGeocodingService.isApiKeyConfigured()) {
        console.log('使用高德地图真实API获取POI');
        const pois = await AmapGeocodingService.getNearbyPOI(latitude, longitude);
        return pois.map(poi => {
          const poiInfo: POIInfo = {
            name: poi.name,
            type: poi.type,
            distance: poi.distance
          };
          return poiInfo;
        });
      } else {
        console.log('使用模拟POI服务');
        return await MockGeocodingService.getNearbyPOI(latitude, longitude);
      }
    } catch (error) {
      console.error('获取POI失败，使用模拟服务:', error);
      return await MockGeocodingService.getNearbyPOI(latitude, longitude);
    }
  }

  /**
   * 地理编码 - 将地址转换为坐标
   * @param address 地址字符串
   * @returns 坐标信息
   */
  static async getCoordinatesByAddress(address: string): Promise<CoordinateInfo | null> {
    try {
      if (AmapGeocodingService.isApiKeyConfigured()) {
        const result = await AmapGeocodingService.getCoordinatesByAddress(address);
        if (result) {
          const coordinateInfo: CoordinateInfo = {
            latitude: result.latitude,
            longitude: result.longitude
          };
          return coordinateInfo;
        }
        return null;
      } else {
        // 模拟地理编码（简单处理）
        // 这里可以根据需要实现简单的地址匹配
        const coordinateInfo: CoordinateInfo = {
          latitude: 39.9437 + (Math.random() - 0.5) * 0.01,
          longitude: 116.3683 + (Math.random() - 0.5) * 0.01
        };
        return coordinateInfo;
      }
    } catch (error) {
      console.error('地理编码失败:', error);
      return null;
    }
  }

  /**
   * 检查是否使用真实API
   * @returns 是否使用真实API
   */
  static isUsingRealAPI(): boolean {
    return AmapGeocodingService.isApiKeyConfigured();
  }
}
