import geoLocationManager from '@ohos.geoLocationManager';
import abilityAccessCtrl from '@ohos.abilityAccessCtrl';
import promptAction from '@ohos.promptAction';

/**
 * 简化版地图组件 - 用于开发测试
 * 生产环境请使用完整的华为Map Kit
 */
@Component
export struct SimpleMapComponent {
  @Prop latitude: number = 39.908823; // 默认北京天安门
  @Prop longitude: number = 116.397470;
  // 移除@Prop装饰器，改为普通属性
  onLocationSelected?: (lat: number, lng: number, address: string) => void;
  @State selectedLatitude: number = 0;
  @State selectedLongitude: number = 0;
  @State currentAddress: string = '';
  @State isLocating: boolean = false;

  aboutToAppear() {
    this.selectedLatitude = this.latitude;
    this.selectedLongitude = this.longitude;
    this.updateAddress();
  }

  /**
   * 请求位置权限
   */
  async requestLocationPermission(): Promise<boolean> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const result = await atManager.requestPermissionsFromUser(getContext(), [
        'ohos.permission.LOCATION',
        'ohos.permission.APPROXIMATELY_LOCATION'
      ]);

      return result.authResults[0] === 0;
    } catch (error) {
      console.error('请求位置权限失败:', error);
      return false;
    }
  }

  /**
   * 获取当前位置
   */
  async getCurrentLocation() {
    this.isLocating = true;

    try {
      const hasPermission = await this.requestLocationPermission();
      if (!hasPermission) {
        promptAction.showToast({ message: '需要位置权限才能获取当前位置' });
        this.isLocating = false;
        return;
      }

      const locationEnabled = await geoLocationManager.isLocationEnabled();
      if (!locationEnabled) {
        promptAction.showToast({ message: '请先开启位置服务' });
        this.isLocating = false;
        return;
      }

      const requestInfo: geoLocationManager.CurrentLocationRequest = {
        priority: geoLocationManager.LocationRequestPriority.FIRST_FIX,
        scenario: geoLocationManager.LocationRequestScenario.UNSET,
        maxAccuracy: 0,
        timeoutMs: 10000,
      };

      geoLocationManager.getCurrentLocation(requestInfo, (err, location) => {
        this.isLocating = false;

        if (err) {
          console.error('获取位置失败:', err);
          promptAction.showToast({ message: '获取位置失败，请稍后重试' });
          return;
        }

        this.selectedLatitude = location.latitude;
        this.selectedLongitude = location.longitude;
        this.updateAddress();
        promptAction.showToast({ message: '位置获取成功' });
      });
    } catch (error) {
      this.isLocating = false;
      console.error('位置服务异常:', error);
      promptAction.showToast({ message: '位置服务异常' });
    }
  }

  /**
   * 更新地址信息
   */
  updateAddress() {
    // 改进版本，显示更有意义的地址信息
    const lat = this.selectedLatitude.toFixed(6);
    const lng = this.selectedLongitude.toFixed(6);

    // 根据经纬度范围大概判断位置区域
    let locationInfo = '';
    if (this.selectedLatitude >= 39.8 && this.selectedLatitude <= 40.1 &&
        this.selectedLongitude >= 116.2 && this.selectedLongitude <= 116.6) {
      locationInfo = '📍 北京市区域';
    } else if (this.selectedLatitude >= 31.1 && this.selectedLatitude <= 31.4 &&
               this.selectedLongitude >= 121.3 && this.selectedLongitude <= 121.7) {
      locationInfo = '📍 上海市区域';
    } else if (this.selectedLatitude >= 23.0 && this.selectedLatitude <= 23.3 &&
               this.selectedLongitude >= 113.1 && this.selectedLongitude <= 113.5) {
      locationInfo = '📍 广州市区域';
    } else {
      locationInfo = '📍 其他区域';
    }

    this.currentAddress = `${locationInfo}\n纬度: ${lat}\n经度: ${lng}\n\n💡 提示：这是模拟地图，实际部署时会显示真实地址`;
  }

  /**
   * 模拟地图点击 - 调整坐标
   */
  simulateMapClick(direction: string) {
    const step = 0.001; // 约100米

    switch (direction) {
      case 'up':
        this.selectedLatitude += step;
        break;
      case 'down':
        this.selectedLatitude -= step;
        break;
      case 'left':
        this.selectedLongitude -= step;
        break;
      case 'right':
        this.selectedLongitude += step;
        break;
    }

    this.updateAddress();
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
      // 模拟地图区域
      Stack() {
        // 地图背景
        Column() {
          Text('地图模拟器')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#666666')
            .margin({ bottom: 16 })

          Text('实际部署时将使用华为Map Kit')
            .fontSize(14)
            .fontColor('#999999')
            .margin({ bottom: 24 })

          // 坐标调整控制器
          Column() {
            // 上
            Button('↑')
              .width(50)
              .height(40)
              .fontSize(18)
              .backgroundColor('#E8F4FD')
              .fontColor('#007DFF')
              .onClick(() => this.simulateMapClick('up'))

            Row() {
              // 左
              Button('←')
                .width(50)
                .height(40)
                .fontSize(18)
                .backgroundColor('#E8F4FD')
                .fontColor('#007DFF')
                .onClick(() => this.simulateMapClick('left'))

              // 中心位置指示器
              Column() {
                Image($r('app.media.ic_location'))
                  .width(32)
                  .height(32)
                  .fillColor('#FF6B35')

                Text('当前位置')
                  .fontSize(12)
                  .fontColor('#FF6B35')
                  .margin({ top: 4 })
              }
              .width(100)
              .justifyContent(FlexAlign.Center)

              // 右
              Button('→')
                .width(50)
                .height(40)
                .fontSize(18)
                .backgroundColor('#E8F4FD')
                .fontColor('#007DFF')
                .onClick(() => this.simulateMapClick('right'))
            }
            .justifyContent(FlexAlign.SpaceBetween)
            .alignItems(VerticalAlign.Center)
            .margin({ top: 8, bottom: 8 })

            // 下
            Button('↓')
              .width(50)
              .height(40)
              .fontSize(18)
              .backgroundColor('#E8F4FD')
              .fontColor('#007DFF')
              .onClick(() => this.simulateMapClick('down'))
          }
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .backgroundColor('#F0F8FF')
        .borderRadius(12)
        .padding(20)
      }
      .layoutWeight(1)
      .width('100%')
      .margin(16)

      // 位置信息显示
      Column() {
        Text('选中位置信息')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .margin({ bottom: 12 })

        Text(this.currentAddress)
          .fontSize(14)
          .fontColor('#666666')
          .textAlign(TextAlign.Center)
          .lineHeight(20)
          .margin({ bottom: 16 })

        // 操作按钮
        Row() {
          Button(this.isLocating ? '定位中...' : '获取当前位置')
            .width(120)
            .height(40)
            .fontSize(14)
            .backgroundColor('#F0F0F0')
            .fontColor('#333333')
            .enabled(!this.isLocating)
            .onClick(() => {
              this.getCurrentLocation();
            })

          Button('确认选择')
            .width(120)
            .height(40)
            .fontSize(14)
            .backgroundColor('#FF6B35')
            .fontColor('#FFFFFF')
            .margin({ left: 16 })
            .onClick(() => {
              this.confirmSelection();
            })
        }
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius({ topLeft: 12, topRight: 12 })
    }
  }
}
