import geoLocationManager from '@ohos.geoLocationManager';
import abilityAccessCtrl from '@ohos.abilityAccessCtrl';
import promptAction from '@ohos.promptAction';
import { GeocodingService } from '../common/GeocodingService';

/**
 * 建筑物标记接口
 */
interface BuildingMarker {
  x: string;
  y: string;
  name: string;
}

/**
 * 可视化地图组件 - 支持地址自动填充
 */
@Component
export struct RealMapComponent {
  @Prop latitude: number = 39.908823; // 默认北京天安门
  @Prop longitude: number = 116.397470;
  onLocationSelected?: (lat: number, lng: number, address: string) => void;
  @State selectedLatitude: number = 0;
  @State selectedLongitude: number = 0;
  @State currentAddress: string = '';
  @State isLocating: boolean = false;
  @State isGeocodingLoading: boolean = false;

  aboutToAppear() {
    this.selectedLatitude = this.latitude;
    this.selectedLongitude = this.longitude;
    // 初始加载当前位置的地址
    this.loadAddressForCurrentLocation();
  }

  /**
   * 为当前位置加载地址信息
   */
  async loadAddressForCurrentLocation() {
    if (this.selectedLatitude !== 0 && this.selectedLongitude !== 0) {
      await this.updateAddressInfo(this.selectedLatitude, this.selectedLongitude);
    }
  }

  /**
   * 更新地址信息
   */
  async updateAddressInfo(lat: number, lng: number) {
    this.isGeocodingLoading = true;
    try {
      console.log(`开始获取坐标 ${lat}, ${lng} 的地址信息`);
      const addressInfo = await GeocodingService.getAddressByCoordinates(lat, lng);
      this.currentAddress = addressInfo.formattedAddress;

      console.log('获取到地址:', this.currentAddress);

      // 通知父组件位置已选择
      if (this.onLocationSelected) {
        this.onLocationSelected(lat, lng, this.currentAddress);
      }

      promptAction.showToast({
        message: GeocodingService.isUsingRealAPI() ? '已获取真实地址信息' : '已获取模拟地址信息'
      });
    } catch (error) {
      console.error('获取地址信息失败:', error);
      this.currentAddress = `位置: ${lat.toFixed(4)}, ${lng.toFixed(4)}`;
      if (this.onLocationSelected) {
        this.onLocationSelected(lat, lng, this.currentAddress);
      }
    } finally {
      this.isGeocodingLoading = false;
    }
  }

  /**
   * 地图点击事件
   */
  onMapAreaClick(event: ClickEvent) {
    if (this.isGeocodingLoading) return;

    // 获取点击位置相对于组件的坐标
    const x = event.x;
    const y = event.y;

    // 简单的坐标转换，根据点击位置计算新的经纬度
    const latOffset = (y - 200) * 0.0005; // 调整比例因子使变化更明显
    const lngOffset = (x - 180) * 0.0005;

    const newLat = this.latitude + latOffset;
    const newLng = this.longitude + lngOffset;

    this.selectedLatitude = newLat;
    this.selectedLongitude = newLng;

    console.log(`用户点击了地图，新坐标: ${newLat}, ${newLng}`);

    // 立即更新地址信息
    this.updateAddressInfo(newLat, newLng);
  }

  /**
   * 获取当前定位
   */
  async getCurrentLocation() {
    try {
      this.isLocating = true;
      console.log('开始获取当前位置');

      // 检查权限
      const atManager = abilityAccessCtrl.createAtManager();
      const permission = 'ohos.permission.APPROXIMATELY_LOCATION';
      const result = await atManager.checkAccessToken(0, permission);

      if (result !== abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        promptAction.showToast({ message: '请授予位置权限' });
        return;
      }

      // 获取当前位置
      const request: geoLocationManager.CurrentLocationRequest = {
        priority: geoLocationManager.LocationRequestPriority.FIRST_FIX,
        scenario: geoLocationManager.LocationRequestScenario.UNSET,
        maxAccuracy: 0
      };

      const location = await geoLocationManager.getCurrentLocation(request);
      this.selectedLatitude = location.latitude;
      this.selectedLongitude = location.longitude;

      console.log(`获取到当前位置: ${location.latitude}, ${location.longitude}`);

      await this.updateAddressInfo(this.selectedLatitude, this.selectedLongitude);
      promptAction.showToast({ message: '定位成功' });

    } catch (error) {
      console.error('定位失败:', error);
      promptAction.showToast({ message: '定位失败，请手动选择位置' });
    } finally {
      this.isLocating = false;
    }
  }

  /**
   * 微调位置
   */
  adjustLocation(latOffset: number, lngOffset: number) {
    this.selectedLatitude += latOffset;
    this.selectedLongitude += lngOffset;
    console.log(`微调位置: ${this.selectedLatitude}, ${this.selectedLongitude}`);
    this.updateAddressInfo(this.selectedLatitude, this.selectedLongitude);
  }

  build() {
    Column() {
      // 地图显示区域
      Stack() {
        // 地图背景 - 模拟街道地图样式
        Column() {
          // 创建网格背景模拟地图
          Grid() {
            ForEach(Array.from<number, number>({length: 64}, (_, i: number) => i), (index: number) => {
              GridItem() {
                Column()
                  .width('100%')
                  .height('100%')
                  .backgroundColor(index % 2 === 0 ? '#F5F5F5' : '#E8E8E8')
                  .border({
                    width: 0.5,
                    color: '#DDDDDD'
                  })
              }
            })
          }
          .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr')
          .rowsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr')
          .width('100%')
          .height('100%')

          // 模拟街道线条
          Stack() {
            // 横向街道
            ForEach([0, 1, 2, 3], (index: number) => {
              Column()
                .width('100%')
                .height(2)
                .backgroundColor('#CCCCCC')
                .position({
                  x: 0,
                  y: `${25 * index + 12}%`
                })
            })

            // 纵向街道
            ForEach([0, 1, 2, 3], (index: number) => {
              Column()
                .width(2)
                .height('100%')
                .backgroundColor('#CCCCCC')
                .position({
                  x: `${25 * index + 12}%`,
                  y: 0
                })
            })
          }
          .width('100%')
          .height('100%')
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#F0F8FF')
        .onClick((event: ClickEvent) => {
          this.onMapAreaClick(event);
        })

        // 地图标记和建筑物
        Stack() {
          // 模拟一些建筑物标记
          ForEach([
            { x: '20%', y: '30%', name: '银行' } as BuildingMarker,
            { x: '60%', y: '25%', name: '商店' } as BuildingMarker,
            { x: '35%', y: '60%', name: '餐厅' } as BuildingMarker,
            { x: '70%', y: '70%', name: '医院' } as BuildingMarker
          ], (building: BuildingMarker) => {
            Row() {
              Text('🏢')
                .fontSize(12)
                .margin({ right: 2 })
              Text(building.name)
                .fontSize(10)
                .fontColor('#666666')
            }
            .padding({ left: 4, right: 4, top: 2, bottom: 2 })
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .border({ width: 1, color: '#E0E0E0' })
            .position({
              x: building.x,
              y: building.y
            })
          })
        }
        .width('100%')
        .height('100%')

        // 中心标记 - 当前选中位置
        Column() {
          Image($r('app.media.ic_location'))
            .width(24)
            .height(24)
            .fillColor('#FF6B35')

          Text('📍')
            .fontSize(20)
            .position({ y: -8 })
        }
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .opacity(this.isGeocodingLoading ? 0.5 : 1.0)

        // 加载指示器
        if (this.isGeocodingLoading) {
          Column() {
            LoadingProgress()
              .width(30)
              .height(30)
              .color('#FF6B35')

            Text('获取地址中...')
              .fontSize(12)
              .fontColor('#FF6B35')
              .margin({ top: 8 })
          }
          .backgroundColor('#FFFFFF')
          .padding(16)
          .borderRadius(12)
          .shadow({ radius: 8, color: '#1F000000' })
        }

        // 控制按钮区域
        Column() {
          // 定位按钮
          Button() {
            Row() {
              Image($r('app.media.ic_location'))
                .width(18)
                .height(18)
                .fillColor('#FFFFFF')
                .margin({ right: this.isLocating ? 6 : 0 })

              if (this.isLocating) {
                Text('定位中')
                  .fontSize(11)
                  .fontColor('#FFFFFF')
              }
            }
          }
          .width(this.isLocating ? 70 : 40)
          .height(40)
          .backgroundColor('#FF6B35')
          .borderRadius(20)
          .enabled(!this.isLocating && !this.isGeocodingLoading)
          .onClick(() => {
            this.getCurrentLocation();
          })

          // 微调按钮组
          Column() {
            Button('▲')
              .width(32)
              .height(32)
              .fontSize(16)
              .fontColor('#333333')
              .backgroundColor('#FFFFFF')
              .borderRadius(16)
              .enabled(!this.isGeocodingLoading)
              .onClick(() => this.adjustLocation(0.001, 0))

            Row() {
              Button('◀')
                .width(32)
                .height(32)
                .fontSize(16)
                .fontColor('#333333')
                .backgroundColor('#FFFFFF')
                .borderRadius(16)
                .enabled(!this.isGeocodingLoading)
                .onClick(() => this.adjustLocation(0, -0.001))

              Button('▶')
                .width(32)
                .height(32)
                .fontSize(16)
                .fontColor('#333333')
                .backgroundColor('#FFFFFF')
                .borderRadius(16)
                .margin({ left: 6 })
                .enabled(!this.isGeocodingLoading)
                .onClick(() => this.adjustLocation(0, 0.001))
            }
            .margin({ top: 6 })

            Button('▼')
              .width(32)
              .height(32)
              .fontSize(16)
              .fontColor('#333333')
              .backgroundColor('#FFFFFF')
              .borderRadius(16)
              .margin({ top: 6 })
              .enabled(!this.isGeocodingLoading)
              .onClick(() => this.adjustLocation(-0.001, 0))
          }
          .margin({ top: 12 })
        }
        .alignItems(HorizontalAlign.End)
        .justifyContent(FlexAlign.End)
        .width('100%')
        .height('100%')
        .padding({ right: 12, bottom: 80 })
      }
      .layoutWeight(1)
      .width('100%')
      .border({ width: 2, color: '#E0E0E0' })
      .borderRadius(12)

      // 地址信息和状态显示
      Column() {
        // API状态指示
        Row() {
          if (GeocodingService.isUsingRealAPI()) {
            Text('🌐')
              .fontSize(16)
              .margin({ right: 6 })
            Text('使用真实地图API')
              .fontSize(12)
              .fontColor('#007AFF')
          } else {
            Text('🔧')
              .fontSize(16)
              .margin({ right: 6 })
            Text('使用模拟地址服务')
              .fontSize(12)
              .fontColor('#FF9500')
          }
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ bottom: 12 })

        // 当前地址显示
        if (this.currentAddress) {
          Column() {
            Row() {
              Image($r('app.media.ic_location'))
                .width(18)
                .height(18)
                .fillColor('#FF6B35')
                .margin({ right: 6 })

              Text('选中地址')
                .fontSize(14)
                .fontColor('#666666')
            }
            .width('100%')
            .margin({ bottom: 6 })

            Text(this.currentAddress)
              .fontSize(15)
              .fontColor('#333333')
              .fontWeight(FontWeight.Medium)
              .width('100%')
              .textAlign(TextAlign.Start)
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            Text(`坐标: ${this.selectedLatitude.toFixed(4)}, ${this.selectedLongitude.toFixed(4)}`)
              .fontSize(11)
              .fontColor('#999999')
              .width('100%')
              .margin({ top: 4 })
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FFFFFF')
          .borderRadius(8)
          .border({ width: 1, color: '#E0E0E0' })
          .margin({ bottom: 8 })
        }

        // 操作说明
        Text('💡 点击地图选择位置，使用方向键微调')
          .fontSize(12)
          .fontColor('#999999')
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .padding(12)
      .backgroundColor('#F8F8F8')
    }
    .width('100%')
    .height('100%')
    .padding(8)
    .backgroundColor('#F5F5F5')
  }
}
