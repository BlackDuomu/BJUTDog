import { Address, AddressRequest } from '../model/Address';
import { AddressService } from '../network/AddressService';
import { AddressUtils } from '../common/AddressUtils';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Entry
@Component
struct AddressEditPage {
  @State consignee: string = '';
  @State phone: string = '';
  @State province: string = '';
  @State city: string = '';
  @State district: string = '';
  @State detail: string = '';
  @State longitude: number = 0;
  @State latitude: number = 0;
  @State isEdit: boolean = false;
  @State addressId: number = 0;
  @State isLoading: boolean = false;
  @State isInDeliveryRange: boolean = true;
  @State deliveryTime: string = '';
  @State fullAddress: string = '';
  private userId: number = 1; // 从用户状态管理中获取

  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    this.isEdit = params?.isEdit as boolean || false;

    // 处理从地图选择页面返回的位置信息
    if (params?.fromMapSelect && params?.selectedLatitude && params?.selectedLongitude) {
      this.latitude = params.selectedLatitude as number;
      this.longitude = params.selectedLongitude as number;

      // 检查是否在配送范围内
      this.isInDeliveryRange = AddressUtils.isInDeliveryRange(this.latitude, this.longitude);

      if (this.isInDeliveryRange) {
        // 计算配送时间
        const distance = AddressUtils.calculateDistance(
          this.latitude, this.longitude,
          39.9437, 116.3683 // 北京工业大学坐标
        );
        this.deliveryTime = AddressUtils.getDeliveryTimeEstimate(distance);
      }

      if (params.selectedAddress) {
        this.fullAddress = params.selectedAddress as string;
        // 自动解析地址并填充表单
        this.parseAndFillAddress(this.fullAddress);
        promptAction.showToast({
          message: this.isInDeliveryRange ? '位置选择成功，已自动填充地址' : '该位置超出配送范围'
        });
      }
    }

    if (this.isEdit && params?.address) {
      const address = params.address as Address;
      this.addressId = address.id!;
      this.consignee = address.consignee;
      this.phone = address.phone;
      this.province = address.province;
      this.city = address.city;
      this.district = address.district;
      this.detail = address.detail;
      this.longitude = address.longitude || 0;
      this.latitude = address.latitude || 0;
    }
  }

  /**
   * 解析地址并填充表单
   */
  parseAndFillAddress(address: string) {
    const parsed = AddressUtils.parseAddress(address);

    // 只有在字段为空时才自动填充，避免覆盖用户手动输入的内容
    if (!this.province && parsed.province) {
      this.province = parsed.province;
    }
    if (!this.city && parsed.city) {
      this.city = parsed.city;
    }
    if (!this.district && parsed.district) {
      this.district = parsed.district;
    }
    if (!this.detail && parsed.detail) {
      this.detail = parsed.detail;
    }
  }

  validateForm(): boolean {
    if (!this.consignee.trim()) {
      promptAction.showToast({ message: '请输入收货人姓名' });
      return false;
    }
    if (!this.phone.trim()) {
      promptAction.showToast({ message: '请输入手机号' });
      return false;
    }
    if (!/^1[3-9]\d{9}$/.test(this.phone)) {
      promptAction.showToast({ message: '请输入正确的手机号' });
      return false;
    }

    // 外卖平台必须有经纬度坐标
    if (this.longitude === 0 || this.latitude === 0) {
      promptAction.showToast({ message: '请在地图上选择收货位置' });
      return false;
    }

    // 检查配送范围
    if (!this.isInDeliveryRange) {
      promptAction.showToast({ message: '该地址超出配送范围，请重新选择' });
      return false;
    }

    if (!this.province.trim()) {
      promptAction.showToast({ message: '请选择省份' });
      return false;
    }
    if (!this.city.trim()) {
      promptAction.showToast({ message: '请选择城市' });
      return false;
    }
    if (!this.district.trim()) {
      promptAction.showToast({ message: '请选择区/县' });
      return false;
    }
    if (!this.detail.trim()) {
      promptAction.showToast({ message: '请输入详细地址' });
      return false;
    }
    return true;
  }

  async saveAddress() {
    if (!this.validateForm()) {
      return;
    }

    this.isLoading = true;
    try {
      if (this.isEdit) {
        const address: Address = {
          id: this.addressId,
          userId: this.userId,
          consignee: this.consignee,
          phone: this.phone,
          province: this.province,
          city: this.city,
          district: this.district,
          detail: this.detail,
          longitude: this.longitude,
          latitude: this.latitude,
          isDefault: 0
        };
        const response = await AddressService.updateAddress(address);
        if (response.code === 200) {
          promptAction.showToast({ message: '更新成功' });
          router.back();
        } else {
          promptAction.showToast({ message: response.message || '更新失败' });
        }
      } else {
        const addressRequest: AddressRequest = {
          userId: this.userId,
          consignee: this.consignee,
          phone: this.phone,
          province: this.province,
          city: this.city,
          district: this.district,
          detail: this.detail,
          longitude: this.longitude,
          latitude: this.latitude
        };
        const response = await AddressService.addAddress(addressRequest);
        if (response.code === 200) {
          promptAction.showToast({ message: '添加成功' });
          router.back();
        } else {
          promptAction.showToast({ message: response.message || '添加失败' });
        }
      }
    } catch (error) {
      promptAction.showToast({ message: '网络错误，请稍后重试' });
    } finally {
      this.isLoading = false;
    }
  }

  selectLocation() {
    router.pushUrl({
      url: 'pages/MapSelectPage',
      params: {
        currentLatitude: this.latitude,
        currentLongitude: this.longitude,
        currentAddress: `${this.province}${this.city}${this.district}${this.detail}`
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

        Text(this.isEdit ? '编辑收货地址' : '新增收货地址')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('保存')
          .fontSize(16)
          .fontColor('#FF6B35')
          .onClick(() => {
            this.saveAddress();
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FFFFFF')

      Scroll() {
        Column() {
          // 配送范围提示
          if (!this.isInDeliveryRange && (this.longitude !== 0 || this.latitude !== 0)) {
            Row() {
              Image($r('app.media.ic_warning'))
                .width(16)
                .height(16)
                .fillColor('#FF4444')
                .margin({ right: 8 })

              Text('该位置超出配送范围，请重新选择')
                .fontSize(14)
                .fontColor('#FF4444')
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#FFE6E6')
            .borderRadius(8)
            .margin({ top: 8, left: 16, right: 16 })
          }

          // 配送时间显示
          if (this.isInDeliveryRange && this.deliveryTime) {
            Row() {
              Image($r('app.media.ic_time'))
                .width(16)
                .height(16)
                .fillColor('#00AA00')
                .margin({ right: 8 })

              Text(`预计送达时间：${this.deliveryTime}`)
                .fontSize(14)
                .fontColor('#00AA00')
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#E6FFE6')
            .borderRadius(8)
            .margin({ top: 8, left: 16, right: 16 })
          }

          // 收货人信息
          Column() {
            Text('收货人信息')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 16 })

            Row() {
              Text('收货人')
                .fontSize(16)
                .fontColor('#333333')
                .width(80)

              TextInput({ placeholder: '请输入收货人姓名', text: this.consignee })
                .layoutWeight(1)
                .fontSize(16)
                .backgroundColor('#F8F8F8')
                .borderRadius(8)
                .padding({ left: 12, right: 12 })
                .height(44)
                .onChange((value) => {
                  this.consignee = value;
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            .margin({ bottom: 16 })

            Row() {
              Text('手机号')
                .fontSize(16)
                .fontColor('#333333')
                .width(80)

              TextInput({ placeholder: '请输入手机号', text: this.phone })
                .layoutWeight(1)
                .fontSize(16)
                .backgroundColor('#F8F8F8')
                .borderRadius(8)
                .padding({ left: 12, right: 12 })
                .height(44)
                .type(InputType.PhoneNumber)
                .onChange((value) => {
                  this.phone = value;
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(8)
          .margin({ top: 8, left: 16, right: 16 })

          // 地址信息
          Column() {
            Text('收货地址')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 16 })

            // 地图选择 - 放在最上面，突出外卖平台的位置选择重要性
            Column() {
              Row() {
                Image($r('app.media.ic_location'))
                  .width(24)
                  .height(24)
                  .fillColor('#FF6B35')
                  .margin({ right: 8 })

                Column() {
                  Text('在地图上选择收货位置')
                    .fontSize(16)
                    .fontColor('#333333')
                    .alignSelf(ItemAlign.Start)

                  Text('精确定位，确保快速送达')
                    .fontSize(12)
                    .fontColor('#999999')
                    .alignSelf(ItemAlign.Start)
                    .margin({ top: 2 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Image($r('app.media.ic_arrow_right'))
                  .width(16)
                  .height(16)
                  .fillColor('#999999')
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                this.selectLocation();
              })

              if (this.longitude !== 0 && this.latitude !== 0) {
                Divider()
                  .color('#F0F0F0')
                  .margin({ top: 12, bottom: 12 })

                Row() {
                  Column() {
                    Text('已选择位置')
                      .fontSize(12)
                      .fontColor('#666666')
                      .alignSelf(ItemAlign.Start)

                    Text(`坐标：${this.latitude.toFixed(4)}, ${this.longitude.toFixed(4)}`)
                      .fontSize(10)
                      .fontColor('#999999')
                      .alignSelf(ItemAlign.Start)
                      .margin({ top: 2 })
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)

                  Text('重新选择')
                    .fontSize(12)
                    .fontColor('#FF6B35')
                    .onClick(() => {
                      this.selectLocation();
                    })
                }
                .width('100%')
                .alignItems(VerticalAlign.Top)
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor(this.isInDeliveryRange ? '#FFF5F3' : '#FFE6E6')
            .borderRadius(8)
            .border({ width: 1, color: this.isInDeliveryRange ? '#FF6B35' : '#FF4444' })
            .margin({ bottom: 16 })

            // 地址详细信息
            Column() {
              // 省市区选择
              Row() {
                Text('所在地区')
                  .fontSize(16)
                  .fontColor('#333333')
                  .width(80)

                Row() {
                  TextInput({ placeholder: '省', text: this.province })
                    .layoutWeight(1)
                    .fontSize(14)
                    .backgroundColor('#F8F8F8')
                    .borderRadius(6)
                    .padding({ left: 8, right: 8 })
                    .height(36)
                    .onChange((value) => {
                      this.province = value;
                    })

                  TextInput({ placeholder: '市', text: this.city })
                    .layoutWeight(1)
                    .fontSize(14)
                    .backgroundColor('#F8F8F8')
                    .borderRadius(6)
                    .padding({ left: 8, right: 8 })
                    .height(36)
                    .margin({ left: 8 })
                    .onChange((value) => {
                      this.city = value;
                    })

                  TextInput({ placeholder: '区/县', text: this.district })
                    .layoutWeight(1)
                    .fontSize(14)
                    .backgroundColor('#F8F8F8')
                    .borderRadius(6)
                    .padding({ left: 8, right: 8 })
                    .height(36)
                    .margin({ left: 8 })
                    .onChange((value) => {
                      this.district = value;
                    })
                }
                .layoutWeight(1)
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
              .margin({ bottom: 16 })

              // 详细地址
              Row() {
                Text('详细地址')
                  .fontSize(16)
                  .fontColor('#333333')
                  .width(80)

                TextArea({ placeholder: '请输入详细地址，如街道、门牌号、楼层房间号等', text: this.detail })
                  .layoutWeight(1)
                  .fontSize(14)
                  .backgroundColor('#F8F8F8')
                  .borderRadius(8)
                  .padding({ left: 12, right: 12, top: 8, bottom: 8 })
                  .height(80)
                  .onChange((value) => {
                    this.detail = value;
                  })
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)
            }
            .width('100%')
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(8)
          .margin({ top: 8, left: 16, right: 16 })

          // 地址预览
          if (this.province || this.city || this.district || this.detail) {
            Column() {
              Text('地址预览')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 12 })

              Text(AddressUtils.formatDeliveryAddress(this.province, this.city, this.district, this.detail))
                .fontSize(14)
                .fontColor('#666666')
                .textAlign(TextAlign.Start)
                .width('100%')
                .padding(12)
                .backgroundColor('#F8F8F8')
                .borderRadius(8)
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .margin({ top: 8, left: 16, right: 16 })
          }
        }
      }
      .layoutWeight(1)
      .width('100%')
      .backgroundColor('#F5F5F5')

      // 底部保存按钮
      Button(this.isEdit ? '更新收货地址' : '保存收货地址')
        .width('100%')
        .height(48)
        .fontSize(16)
        .fontColor('#FFFFFF')
        .backgroundColor(this.isInDeliveryRange ? '#FF6B35' : '#CCCCCC')
        .margin({ top: 16, left: 16, right: 16, bottom: 16 })
        .enabled(!this.isLoading && this.isInDeliveryRange)
        .onClick(() => {
          this.saveAddress();
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
