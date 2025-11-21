import http from '@ohos.net.http';
import {
  AmapAddressInfo,
  AmapPOIInfo,
  AmapCoordinateInfo,
  AmapRegeocodeData,
  AmapPOIData,
  AmapGeocodeData
} from './GeocodingTypes';

/**
 * 高德地图逆地理编码服务
 * 需要申请高德地图API密钥
 */
export class AmapGeocodingService {
  // 高德地图API密钥
  private static readonly API_KEY = '34b9ae41a5140f24aceebc1b03fd8d6f';
  private static readonly BASE_URL = 'https://restapi.amap.com/v3';

  /**
   * 根据坐标获取地址信息（逆地理编码）
   */
  static async getAddressByCoordinates(latitude: number, longitude: number): Promise<AmapAddressInfo> {
    try {
      const httpRequest = http.createHttp();

      // 构建请求URL
      const url = `${AmapGeocodingService.BASE_URL}/geocode/regeo?key=${AmapGeocodingService.API_KEY}&location=${longitude},${latitude}&extensions=all&batch=false&roadlevel=0`;

      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json'
        }
      });

      httpRequest.destroy();

      if (response.responseCode === 200) {
        const data = JSON.parse(response.result.toString()) as AmapRegeocodeData;

        if (data.status === '1' && data.regeocode) {
          const regeocode = data.regeocode;
          const addressComponent = regeocode.addressComponent;

          const result: AmapAddressInfo = {
            formattedAddress: regeocode.formatted_address || '',
            province: addressComponent.province || '',
            city: addressComponent.city || addressComponent.district || '',
            district: addressComponent.district || '',
            street: addressComponent.streetNumber?.street || '',
            streetNumber: addressComponent.streetNumber?.number || '',
            building: addressComponent.building?.name || ''
          };
          return result;
        } else {
          throw new Error(`API错误: ${data.info}`);
        }
      } else {
        throw new Error(`HTTP错误: ${response.responseCode}`);
      }
    } catch (err) {
      console.error('逆地理编码失败:', err);
      if (err instanceof Error) {
        throw err;
      } else {
        throw new Error('逆地理编码失败');
      }
    }
  }

  /**
   * 根据坐标获取附近的POI（兴趣点）
   */
  static async getNearbyPOI(latitude: number, longitude: number, radius: number = 1000): Promise<Array<AmapPOIInfo>> {
    try {
      const httpRequest = http.createHttp();

      // 构建请求URL - 周边搜索
      const url = `${AmapGeocodingService.BASE_URL}/place/around?key=${AmapGeocodingService.API_KEY}&location=${longitude},${latitude}&radius=${radius}&types=&sortrule=distance_asc&offset=20&page=1&extensions=all`;

      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json'
        }
      });

      httpRequest.destroy();

      if (response.responseCode === 200) {
        const data = JSON.parse(response.result.toString()) as AmapPOIData;

        if (data.status === '1' && data.pois) {
          return data.pois.map((poi) => {
            const poiInfo: AmapPOIInfo = {
              id: poi.id || '',
              name: poi.name || '',
              type: poi.type || '',
              typecode: poi.typecode || '',
              distance: parseInt(poi.distance) || 0,
              address: poi.address || ''
            };
            return poiInfo;
          });
        } else {
          throw new Error(`API错误: ${data.info}`);
        }
      } else {
        throw new Error(`HTTP错误: ${response.responseCode}`);
      }
    } catch (error) {
      console.error('获取POI失败:', error);
      return [];
    }
  }

  /**
   * 地理编码 - 将地址转换为坐标
   */
  static async getCoordinatesByAddress(address: string): Promise<AmapCoordinateInfo | null> {
    try {
      const httpRequest = http.createHttp();

      // 构建请求URL
      const url = `${AmapGeocodingService.BASE_URL}/geocode/geo?key=${AmapGeocodingService.API_KEY}&address=${encodeURIComponent(address)}&batch=false`;

      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json'
        }
      });

      httpRequest.destroy();

      if (response.responseCode === 200) {
        const data = JSON.parse(response.result.toString()) as AmapGeocodeData;

        if (data.status === '1' && data.geocodes && data.geocodes.length > 0) {
          const geocode = data.geocodes[0];
          const location = geocode.location.split(',');

          const result: AmapCoordinateInfo = {
            longitude: parseFloat(location[0]),
            latitude: parseFloat(location[1]),
            level: geocode.level || ''
          };
          return result;
        } else {
          throw new Error(`API错误: ${data.info}`);
        }
      } else {
        throw new Error(`HTTP错误: ${response.responseCode}`);
      }
    } catch (error) {
      console.error('地理编码失败:', error);
      return null;
    }
  }

  /**
   * 检查API密钥是否已配置
   */
  static isApiKeyConfigured(): boolean {
    // 检查API密钥是否为空或者是默认的占位符值
    return AmapGeocodingService.API_KEY.length > 0 && !AmapGeocodingService.API_KEY.startsWith('YOUR_');
  }
}
