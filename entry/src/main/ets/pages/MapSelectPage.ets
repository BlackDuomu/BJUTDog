import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { RealMapComponent } from '../components/RealMapComponent';
import { AddressUtils } from '../common/AddressUtils';
import { GeocodingService } from '../common/GeocodingService';

@Entry
@Component
struct MapSelectPage {
  @State currentLatitude: number = 39.908823; // 默认北京
  @State currentLongitude: number = 116.397470;
  @State currentAddress: string = '';
  @State selectedLatitude: number = 0;
  @State selectedLongitude: number = 0;
  @State selectedAddress: string = '';
  @State isInDeliveryRange: boolean = true;
  @State deliveryTime: string = '';
  @State isLoading: boolean = false;
  @State isGeocodingLoading: boolean = false;

  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    if (params?.currentLatitude) {
      this.currentLatitude = params.currentLatitude as number;
    }
    if (params?.currentLongitude) {
      this.currentLongitude = params.currentLongitude as number;
    }
    if (params?.currentAddress) {
      this.currentAddress = params.currentAddress as string;
    }

    this.selectedLatitude = this.currentLatitude;
    this.selectedLongitude = this.currentLongitude;
    this.selectedAddress = this.currentAddress;

    // 初始检查配送范围
    this.checkDeliveryRange();
  }

  /**
   * 检查配送范围和计算配送时间
   */
  checkDeliveryRange() {
    if (this.selectedLatitude === 0 || this.selectedLongitude === 0) {
      return;
    }

    this.isInDeliveryRange = AddressUtils.isInDeliveryRange(this.selectedLatitude, this.selectedLongitude);

    if (this.isInDeliveryRange) {
      const distance = AddressUtils.calculateDistance(
        this.selectedLatitude, this.selectedLongitude,
        39.9437, 116.3683 // 北京工业大学坐标
      );
      this.deliveryTime = AddressUtils.getDeliveryTimeEstimate(distance);
    } else {
      this.deliveryTime = '';
    }
  }

  /**
   * 位置选择回调
   */
  onLocationSelected = async (lat: number, lng: number, address: string) => {
    this.selectedLatitude = lat;
    this.selectedLongitude = lng;

    // 检查新选择的位置是否在配送范围内
    this.checkDeliveryRange();

    // 使用地理编码服务获取详细地址
    this.isGeocodingLoading = true;
    try {
      const geoResult = await GeocodingService.getAddressByCoordinates(lat, lng);
      this.selectedAddress = geoResult.formattedAddress || address;

      // 显示API状态
      if (GeocodingService.isUsingRealAPI()) {
        console.log('使用真实API获取地址:', this.selectedAddress);
      } else {
        console.log('使用模拟服务获取地址:', this.selectedAddress);
      }
    } catch (error) {
      console.error('获取地址失败:', error);
      this.selectedAddress = address || `位置: ${lat.toFixed(4)}, ${lng.toFixed(4)}`;
    } finally {
      this.isGeocodingLoading = false;
    }
  }

  /**
   * 确认选择
   */
  confirmSelection() {
    if (this.selectedLatitude === 0 || this.selectedLongitude === 0) {
      promptAction.showToast({ message: '请在地图上选择位置' });
      return;
    }

    if (!this.isInDeliveryRange) {
      promptAction.showToast({ message: '该位置超出配送范围，请重新选择' });
      return;
    }

    console.log('确认选择位置:', this.selectedLatitude, this.selectedLongitude, this.selectedAddress);

    // 返回地址编辑页面
    router.replaceUrl({
      url: 'pages/AddressEditPage',
      params: {
        isEdit: false,
        selectedLatitude: this.selectedLatitude,
        selectedLongitude: this.selectedLongitude,
        selectedAddress: this.selectedAddress,
        fromMapSelect: true
      }
    });
  }

  build() {
    Column() {
      // 头部
      Row() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .onClick(() => {
            router.back();
          })

        Text('选择收货位置')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('确定')
          .fontSize(16)
          .fontColor(this.isInDeliveryRange ? '#FF6B35' : '#CCCCCC')
          .onClick(() => {
            this.confirmSelection();
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FFFFFF')
      .border({ width: { bottom: 1 }, color: '#F0F0F0' })

      // 配送范围和时间提示
      Column() {
        if (!this.isInDeliveryRange && (this.selectedLatitude !== 0 || this.selectedLongitude !== 0)) {
          Row() {
            Image($r('app.media.ic_location'))
              .width(16)
              .height(16)
              .fillColor('#FF4444')
              .margin({ right: 8 })

            Text('该位置超出配送范围')
              .fontSize(14)
              .fontColor('#FF4444')
              .layoutWeight(1)
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FFE6E6')
        }

        if (this.isInDeliveryRange && this.deliveryTime) {
          Row() {
            Image($r('app.media.ic_service'))
              .width(16)
              .height(16)
              .fillColor('#00AA00')
              .margin({ right: 8 })

            Text(`预计送达时间：${this.deliveryTime}`)
              .fontSize(14)
              .fontColor('#00AA00')
              .layoutWeight(1)
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#E6FFE6')
        }

        // API状态提示
        if (GeocodingService.isUsingRealAPI()) {
          Row() {
            Image($r('app.media.ic_service'))
              .width(14)
              .height(14)
              .fillColor('#007AFF')
              .margin({ right: 6 })

            Text('使用真实地图API获取地址')
              .fontSize(12)
              .fontColor('#007AFF')
          }
          .width('100%')
          .padding(8)
          .backgroundColor('#E6F3FF')
        } else {
          Row() {
            Image($r('app.media.ic_settings'))
              .width(14)
              .height(14)
              .fillColor('#FF9500')
              .margin({ right: 6 })

            Text('使用模拟地址服务，建议配置真实API')
              .fontSize(12)
              .fontColor('#FF9500')
          }
          .width('100%')
          .padding(8)
          .backgroundColor('#FFF3E6')
        }
      }
      .width('100%')

      // 地图组件
      RealMapComponent({
        latitude: this.currentLatitude,
        longitude: this.currentLongitude,
        onLocationSelected: this.onLocationSelected
      })
      .layoutWeight(1)
      .width('100%')

      // 底部信息栏
      Column() {
        if (this.selectedAddress || this.isGeocodingLoading) {
          Row() {
            Image($r('app.media.ic_location'))
              .width(20)
              .height(20)
              .fillColor('#FF6B35')
              .margin({ right: 8 })

            Column() {
              Text('选中位置')
                .fontSize(12)
                .fontColor('#999999')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 4 })

              if (this.isGeocodingLoading) {
                Text('正在获取地址信息...')
                  .fontSize(14)
                  .fontColor('#FF6B35')
                  .alignSelf(ItemAlign.Start)
              } else {
                Text(this.selectedAddress)
                  .fontSize(14)
                  .fontColor('#333333')
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .alignSelf(ItemAlign.Start)
              }
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)
          .padding(16)
        }

        // 确认按钮
        Button('确认选择此位置')
          .width('100%')
          .height(48)
          .fontSize(16)
          .fontColor('#FFFFFF')
          .backgroundColor(this.isInDeliveryRange && !this.isGeocodingLoading ? '#FF6B35' : '#CCCCCC')
          .margin({ top: 8, left: 16, right: 16, bottom: 16 })
          .enabled(this.isInDeliveryRange && this.selectedLatitude !== 0 && this.selectedLongitude !== 0 && !this.isGeocodingLoading)
          .onClick(() => {
            this.confirmSelection();
          })
      }
      .width('100%')
      .backgroundColor('#FFFFFF')
      .border({ width: { top: 1 }, color: '#F0F0F0' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
