/**
 * 地址解析结果接口
 */
export interface AddressParseResult {
  province: string;
  city: string;
  district: string;
  detail: string;
}

/**
 * 地址解析工具类
 * 用于外卖平台地址处理
 */
export class AddressUtils {
  /**
   * 解析地址字符串，提取省市区和详细地址
   * @param fullAddress 完整地址字符串
   * @returns 解析后的地址对象
   */
  static parseAddress(fullAddress: string): AddressParseResult {
    if (!fullAddress) {
      return { province: '', city: '', district: '', detail: '' };
    }

    // 常见的省份后缀
    const provincePattern = /(.*?)(省|自治区|特别行政区|市)/;
    // 常见的城市后缀
    const cityPattern = /(.*?)(市|州|盟|地区)/;
    // 常见的区县后缀
    const districtPattern = /(.*?)(区|县|旗|市)/;

    let province = '';
    let city = '';
    let district = '';
    let detail = '';

    try {
      // 处理直辖市的情况
      const municipalities = ['北京', '上海', '天津', '重庆'];
      let remainingAddress = fullAddress;

      // 检查是否为直辖市
      const municipality = municipalities.find(m => fullAddress.includes(m));
      if (municipality) {
        province = municipality + '市';
        city = municipality + '市';
        remainingAddress = fullAddress.replace(municipality, '').replace(/^市/, '');
      } else {
        // 提取省份
        const provinceMatch = remainingAddress.match(provincePattern);
        if (provinceMatch) {
          province = provinceMatch[0];
          remainingAddress = remainingAddress.replace(provinceMatch[0], '');
        }

        // 提取城市
        const cityMatch = remainingAddress.match(cityPattern);
        if (cityMatch) {
          city = cityMatch[0];
          remainingAddress = remainingAddress.replace(cityMatch[0], '');
        }
      }

      // 提取区县
      const districtMatch = remainingAddress.match(districtPattern);
      if (districtMatch) {
        district = districtMatch[0];
        remainingAddress = remainingAddress.replace(districtMatch[0], '');
      }

      // 剩余部分作为详细地址
      detail = remainingAddress.trim();

    } catch (error) {
      console.error('地址解析失败:', error);
      // 如果解析失败，将整个地址作为详细地址
      detail = fullAddress;
    }

    const result: AddressParseResult = { province, city, district, detail };
    return result;
  }

  /**
   * 验证地址是否在配送范围内
   * @param latitude 纬度
   * @param longitude 经度
   * @returns 是否在配送范围内
   */
  static isInDeliveryRange(latitude: number, longitude: number): boolean {
    // 这里可以根据实际业务需求设置配送范围
    // 示例：北京工业大学周边5公里范围
    const bjutLatitude = 39.9437; // 北京工业大学纬度
    const bjutLongitude = 116.3683; // 北京工业大学经度
    const maxDistance = 5000; // 5公里

    const distance = AddressUtils.calculateDistance(latitude, longitude, bjutLatitude, bjutLongitude);
    return distance <= maxDistance;
  }

  /**
   * 计算两点之间的距离（米）
   * @param lat1 第一个点的纬度
   * @param lon1 第一个点的经度
   * @param lat2 第二个点的纬度
   * @param lon2 第二个点的经度
   * @returns 距离（米）
   */
  static calculateDistance(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const R = 6371; // 地球半径（公里）
    const dLat = AddressUtils.toRadians(lat2 - lat1);
    const dLon = AddressUtils.toRadians(lon2 - lon1);
    const a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(AddressUtils.toRadians(lat1)) * Math.cos(AddressUtils.toRadians(lat2)) *
      Math.sin(dLon / 2) * Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c * 1000; // 转换为米
  }

  /**
   * 角度转弧度
   * @param degrees 角度
   * @returns 弧度
   */
  private static toRadians(degrees: number): number {
    return degrees * (Math.PI / 180);
  }

  /**
   * 格式化配送地址显示
   * @param province 省份
   * @param city 城市
   * @param district 区县
   * @param detail 详细地址
   * @returns 格式化后的地址字符串
   */
  static formatDeliveryAddress(province: string, city: string, district: string, detail: string): string {
    const parts = [province, city, district, detail].filter(part => part && part.trim());
    return parts.join(' ');
  }

  /**
   * 获取配送时间估算
   * @param distance 距离（米）
   * @returns 配送时间描述
   */
  static getDeliveryTimeEstimate(distance: number): string {
    if (distance <= 1000) {
      return '15-25分钟';
    } else if (distance <= 3000) {
      return '25-35分钟';
    } else if (distance <= 5000) {
      return '35-45分钟';
    } else {
      return '超出配送范围';
    }
  }
}
