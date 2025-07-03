import mapCommon from '@hms.core.map.map-common';
import map from '@hms.core.map.map-component-kit';
import { geoLocationManager } from '@kit.LocationKit';
import { abilityAccessCtrl, PermissionRequestResult } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';

/**
 * 华为地图组件封装
 */
@Component
export struct HuaweiMapComponent {
  @State mapController?: mapCommon.MapComponentController;
  @Prop latitude: number = 39.908823; // 默认北京天安门
  @Prop longitude: number = 116.397470;
  @Prop onLocationSelected?: (lat: number, lng: number, address: string) => void;
  @State selectedLatitude: number = 0;
  @State selectedLongitude: number = 0;
  @State currentAddress: string = '';
  @State isMapReady: boolean = false;

  aboutToAppear() {
    this.selectedLatitude = this.latitude;
    this.selectedLongitude = this.longitude;
    this.requestLocationPermission();
  }

  /**
   * 请求位置权限
   */
  async requestLocationPermission() {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const result = await atManager.requestPermissionsFromUser(getContext(), [
        'ohos.permission.LOCATION',
        'ohos.permission.APPROXIMATELY_LOCATION'
      ]);

      if (result.authResults[0] === 0) {
        console.log('位置权限获取成功');
        this.getCurrentLocation();
      } else {
        console.log('位置权限被拒绝');
      }
    } catch (error) {
      console.error('请求位置权限失败:', error);
    }
  }

  /**
   * 获取当前位置
   */
  async getCurrentLocation() {
    try {
      const locationEnabled = await geoLocationManager.isLocationEnabled();
      if (!locationEnabled) {
        console.log('位置服务未开启');
        return;
      }

      const requestInfo: geoLocationManager.CurrentLocationRequest = {
        priority: geoLocationManager.LocationRequestPriority.FIRST_FIX,
        scenario: geoLocationManager.LocationRequestScenario.UNSET,
        maxAccuracy: 0,
        timeoutMs: 10000,
      };

      geoLocationManager.getCurrentLocation(requestInfo, (err, location) => {
        if (err) {
          console.error('获取位置失败:', err);
          return;
        }

        this.selectedLatitude = location.latitude;
        this.selectedLongitude = location.longitude;

        if (this.mapController && this.isMapReady) {
          this.updateMapCenter(location.latitude, location.longitude);
        }

        this.reverseGeocode(location.latitude, location.longitude);
      });
    } catch (error) {
      console.error('位置服务异常:', error);
    }
  }

  /**
   * 逆地理编码
   */
  async reverseGeocode(latitude: number, longitude: number) {
    // 简化版本，实际项目中应该调用华为地图的逆地理编码API
    this.currentAddress = `纬度: ${latitude.toFixed(6)}, 经度: ${longitude.toFixed(6)}`;
  }

  /**
   * 地图初始化回调
   */
  onMapReady(controller: mapCommon.MapComponentController) {
    this.mapController = controller;
    this.isMapReady = true;

    // 设置地图中心点
    this.updateMapCenter(this.selectedLatitude, this.selectedLongitude);

    // 添加标记点
    this.addMarker(this.selectedLatitude, this.selectedLongitude);
  }

  /**
   * 更新地图中心点
   */
  updateMapCenter(lat: number, lng: number) {
    if (this.mapController) {
      const position: mapCommon.LatLng = { latitude: lat, longitude: lng };
      this.mapController.moveCamera({
        target: position,
        zoom: 15
      });
    }
  }

  /**
   * 添加标记点
   */
  addMarker(lat: number, lng: number) {
    if (this.mapController) {
      const markerOptions: mapCommon.MarkerOptions = {
        position: { latitude: lat, longitude: lng },
        markerId: 'selected_location',
        draggable: true
      };
      this.mapController.addMarker(markerOptions);
    }
  }

  /**
   * 地图点击事件
   */
  onMapClick(event: mapCommon.MapClickEvent) {
    this.selectedLatitude = event.target.latitude;
    this.selectedLongitude = event.target.longitude;

    // 更新标记点位置
    if (this.mapController) {
      this.mapController.removeMarker('selected_location');
      this.addMarker(this.selectedLatitude, this.selectedLongitude);
    }

    // 逆地理编码获取地址
    this.reverseGeocode(this.selectedLatitude, this.selectedLongitude);
  }

  /**
   * 确认选择位置
   */
  confirmSelection() {
    if (this.onLocationSelected) {
      this.onLocationSelected(this.selectedLatitude, this.selectedLongitude, this.currentAddress);
    }
  }

  build() {
    Column() {
      // 地图容器
      Stack() {
        // 华为地图组件
        map.MapComponent({
          mapOptions: {
            position: {
              target: {
                latitude: this.selectedLatitude,
                longitude: this.selectedLongitude
              },
              zoom: 15
            }
          },
          mapCallback: (err, controller) => {
            if (err) {
              console.error('地图初始化失败:', err);
              return;
            }
            this.onMapReady(controller!);
          }
        })
        .width('100%')
        .height('100%')
        .onClick((event) => {
          // 将点击事件转换为地图坐标
          // 注意：这里需要根据实际的华为地图API来实现坐标转换
        })

        // 中心定位标记
        Image($r('app.media.ic_location'))
          .width(32)
          .height(32)
          .fillColor('#FF6B35')
          .position({ x: '50%', y: '50%' })
          .translate({ x: '-50%', y: '-100%' })
      }
      .layoutWeight(1)
      .width('100%')

      // 底部信息栏
      Column() {
        if (this.currentAddress) {
          Text('选中位置')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .margin({ bottom: 8 })

          Text(this.currentAddress)
            .fontSize(12)
            .fontColor('#666666')
            .textAlign(TextAlign.Center)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }

        Row() {
          Button('当前位置')
            .width(100)
            .height(36)
            .fontSize(14)
            .backgroundColor('#F0F0F0')
            .fontColor('#333333')
            .onClick(() => {
              this.getCurrentLocation();
            })

          Button('确认选择')
            .width(100)
            .height(36)
            .fontSize(14)
            .backgroundColor('#FF6B35')
            .fontColor('#FFFFFF')
            .margin({ left: 16 })
            .onClick(() => {
              this.confirmSelection();
            })
        }
        .justifyContent(FlexAlign.Center)
        .margin({ top: 16 })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')
    }
  }
}
