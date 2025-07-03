import { Address } from '../model/Address';
import { AddressService } from '../network/AddressService';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Entry
@Component
struct AddressListPage {
  @State addressList: Address[] = [];
  @State isLoading: boolean = true;
  private userId: number = 1; // 从用户状态管理中获取

  aboutToAppear() {
    this.loadAddressList();
  }

  async loadAddressList() {
    try {
      this.isLoading = true;
      const response = await AddressService.getAddressList(this.userId);
      if (response.code === 200) {
        this.addressList = response.data || [];
      } else {
        promptAction.showToast({ message: response.message || '获取地址列表失败' });
      }
    } catch (error) {
      promptAction.showToast({ message: '网络错误，请稍后重试' });
    } finally {
      this.isLoading = false;
    }
  }

  async deleteAddress(addressId: number) {
    try {
      const response = await AddressService.deleteAddress(addressId);
      if (response.code === 200) {
        promptAction.showToast({ message: '删除成功' });
        this.loadAddressList();
      } else {
        promptAction.showToast({ message: response.message || '删除失败' });
      }
    } catch (error) {
      promptAction.showToast({ message: '网络错误，请稍后重试' });
    }
  }

  async setDefaultAddress(addressId: number) {
    try {
      const response = await AddressService.setDefaultAddress(this.userId, addressId);
      if (response.code === 200) {
        promptAction.showToast({ message: '设置成功' });
        this.loadAddressList();
      } else {
        promptAction.showToast({ message: response.message || '设置失败' });
      }
    } catch (error) {
      promptAction.showToast({ message: '网络错误，请稍后重试' });
    }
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

        Text('地址管理')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('添加')
          .fontSize(16)
          .fontColor('#FF6B35')
          .onClick(() => {
            router.pushUrl({
              url: 'pages/AddressEditPage',
              params: { isEdit: false }
            });
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FFFFFF')

      if (this.isLoading) {
        // 加载中
        Column() {
          LoadingProgress()
            .width(50)
            .height(50)
            .color('#FF6B35')

          Text('加载中...')
            .fontSize(14)
            .fontColor('#999999')
            .margin({ top: 8 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .backgroundColor('#F5F5F5')
      } else if (this.addressList.length === 0) {
        // 空状态
        Column() {
          Image($r('app.media.ic_empty'))
            .width(100)
            .height(100)
            .opacity(0.5)

          Text('暂无地址')
            .fontSize(16)
            .fontColor('#999999')
            .margin({ top: 16 })

          Button('添加地址')
            .width(120)
            .height(40)
            .fontSize(14)
            .backgroundColor('#FF6B35')
            .margin({ top: 20 })
            .onClick(() => {
              router.pushUrl({
                url: 'pages/AddressEditPage',
                params: { isEdit: false }
              });
            })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .backgroundColor('#F5F5F5')
      } else {
        // 地址列表
        List() {
          ForEach(this.addressList, (address: Address) => {
            ListItem() {
              Row() {
                Column() {
                  // 收货人信息
                  Row() {
                    Text(address.consignee)
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#333333')

                    Text(address.phone)
                      .fontSize(14)
                      .fontColor('#666666')
                      .margin({ left: 12 })

                    if (address.isDefault === 1) {
                      Text('默认')
                        .fontSize(12)
                        .fontColor('#FFFFFF')
                        .backgroundColor('#FF6B35')
                        .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                        .borderRadius(4)
                        .margin({ left: 8 })
                    }
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)

                  // 地址信息
                  Text(`${address.province}${address.city}${address.district}${address.detail}`)
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ top: 8 })
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                // 操作按钮
                Row() {
                  if (address.isDefault !== 1) {
                    Text('设为默认')
                      .fontSize(12)
                      .fontColor('#FF6B35')
                      .border({ width: 1, color: '#FF6B35' })
                      .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                      .borderRadius(4)
                      .onClick(() => {
                        this.setDefaultAddress(address.id!);
                      })
                  }

                  Text('编辑')
                    .fontSize(12)
                    .fontColor('#666666')
                    .border({ width: 1, color: '#CCCCCC' })
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .borderRadius(4)
                    .margin({ left: 8 })
                    .onClick(() => {
                      router.pushUrl({
                        url: 'pages/AddressEditPage',
                        params: { isEdit: true, address: address }
                      });
                    })

                  Text('删除')
                    .fontSize(12)
                    .fontColor('#FF4444')
                    .border({ width: 1, color: '#FF4444' })
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .borderRadius(4)
                    .margin({ left: 8 })
                    .onClick(() => {
                      this.deleteAddress(address.id!);
                    })
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .margin({ top: 8, left: 16, right: 16 })
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('#F5F5F5')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
