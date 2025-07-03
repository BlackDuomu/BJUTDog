/**
 * 地理编码相关的类型定义
 */

/**
 * 地址信息接口
 */
export interface AddressInfo {
  formattedAddress: string;
  province: string;
  city: string;
  district: string;
  street: string;
  streetNumber: string;
}

/**
 * 高德地图API地址信息扩展接口
 */
export interface AmapAddressInfo extends AddressInfo {
  building: string;
}

/**
 * POI信息接口
 */
export interface POIInfo {
  name: string;
  type: string;
  distance: number;
}

/**
 * 高德地图POI信息扩展接口
 */
export interface AmapPOIInfo extends POIInfo {
  id: string;
  typecode: string;
  address: string;
}

/**
 * 坐标信息接口
 */
export interface CoordinateInfo {
  latitude: number;
  longitude: number;
}

/**
 * 高德地图坐标信息扩展接口
 */
export interface AmapCoordinateInfo extends CoordinateInfo {
  level: string;
}

/**
 * 高德地图API响应数据结构
 */
export interface AmapRegeocodeData {
  status: string;
  info: string;
  regeocode: AmapRegeocodeInfo;
}

/**
 * 高德地图逆地理编码信息
 */
export interface AmapRegeocodeInfo {
  formatted_address: string;
  addressComponent: AmapAddressComponent;
}

/**
 * 高德地图地址组件
 */
export interface AmapAddressComponent {
  province: string;
  city: string;
  district: string;
  streetNumber?: AmapStreetNumber;
  building?: AmapBuilding;
}

/**
 * 高德地图街道门牌号
 */
export interface AmapStreetNumber {
  street: string;
  number: string;
}

/**
 * 高德地图建筑物信息
 */
export interface AmapBuilding {
  name: string;
}

/**
 * 高德地图POI搜索响应数据结构
 */
export interface AmapPOIData {
  status: string;
  info: string;
  pois: Array<AmapPOIItem>;
}

/**
 * 高德地图POI项目
 */
export interface AmapPOIItem {
  id: string;
  name: string;
  type: string;
  typecode: string;
  distance: string;
  address: string;
}

/**
 * 高德地图地理编码响应数据结构
 */
export interface AmapGeocodeData {
  status: string;
  info: string;
  geocodes: Array<AmapGeocodeItem>;
}

/**
 * 高德地图地理编码项目
 */
export interface AmapGeocodeItem {
  location: string;
  level: string;
}
