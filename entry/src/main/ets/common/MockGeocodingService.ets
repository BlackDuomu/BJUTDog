import { AddressInfo, POIInfo } from './GeocodingTypes';

/**
 * 模拟逆地理编码服务
 * 根据坐标模拟生成地址信息
 */
export class MockGeocodingService {

  /**
   * 根据坐标获取地址信息
   * @param latitude 纬度
   * @param longitude 经度
   * @returns 地址信息
   */
  static async getAddressByCoordinates(latitude: number, longitude: number): Promise<AddressInfo> {
    // 模拟网络请求延迟
    await new Promise<void>(resolve => setTimeout(resolve, 500));

    // 根据坐标范围模拟地址信息
    let province = '';
    let city = '';
    let district = '';
    let street = '';
    let streetNumber = '';

    // 简单的地理区域判断（基于北京地区）
    if (latitude >= 39.8 && latitude <= 40.2 && longitude >= 116.2 && longitude <= 116.7) {
      province = '北京市';
      city = '北京市';

      // 根据具体坐标细分区域
      if (latitude >= 39.9 && latitude <= 40.0) {
        if (longitude >= 116.3 && longitude <= 116.4) {
          district = '朝阳区';
          street = '平乐园路';
          streetNumber = Math.floor(Math.random() * 200 + 1).toString() + '号';
        } else if (longitude >= 116.4 && longitude <= 116.5) {
          district = '朝阳区';
          street = '广渠门外大街';
          streetNumber = Math.floor(Math.random() * 150 + 1).toString() + '号';
        } else {
          district = '东城区';
          street = '东直门外大街';
          streetNumber = Math.floor(Math.random() * 100 + 1).toString() + '号';
        }
      } else if (latitude >= 39.85 && latitude < 39.9) {
        district = '丰台区';
        street = '南三环中路';
        streetNumber = Math.floor(Math.random() * 300 + 1).toString() + '号';
      } else {
        district = '海淀区';
        street = '中关村大街';
        streetNumber = Math.floor(Math.random() * 200 + 1).toString() + '号';
      }
    } else {
      // 其他地区的模拟
      province = '北京市';
      city = '北京市';
      district = '朝阳区';
      street = '建国路';
      streetNumber = Math.floor(Math.random() * 100 + 1).toString() + '号';
    }

    // 添加一些随机的建筑物或地标
    const buildings = ['华联商厦', '银座大厦', '国贸中心', '万达广场', '新世界百货', '朝阳大悦城', '三里屯SOHO'];
    const building = buildings[Math.floor(Math.random() * buildings.length)];

    const formattedAddress = `${province}${city}${district}${street}${streetNumber}${building}附近`;

    const result: AddressInfo = {
      formattedAddress,
      province,
      city,
      district,
      street,
      streetNumber
    };
    return result;
  }

  /**
   * 根据坐标获取附近的POI（兴趣点）
   * @param latitude 纬度
   * @param longitude 经度
   * @returns POI列表
   */
  static async getNearbyPOI(latitude: number, longitude: number): Promise<Array<POIInfo>> {
    await new Promise<void>(resolve => setTimeout(resolve, 300));

    const poi1: POIInfo = { name: '星巴克咖啡', type: '餐饮', distance: Math.random() * 200 + 50 };
    const poi2: POIInfo = { name: '便利店', type: '购物', distance: Math.random() * 150 + 30 };
    const poi3: POIInfo = { name: '中国银行', type: '金融', distance: Math.random() * 300 + 100 };
    const poi4: POIInfo = { name: '地铁站', type: '交通', distance: Math.random() * 400 + 200 };
    const poi5: POIInfo = { name: '麦当劳', type: '餐饮', distance: Math.random() * 250 + 80 };
    const poi6: POIInfo = { name: '药店', type: '医疗', distance: Math.random() * 180 + 60 };

    const pois: Array<POIInfo> = [poi1, poi2, poi3, poi4, poi5, poi6];

    // 随机返回3-5个POI
    const count = Math.floor(Math.random() * 3) + 3;
    return pois.slice(0, count).sort((a, b) => a.distance - b.distance);
  }
}
