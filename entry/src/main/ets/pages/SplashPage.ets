import router from '@ohos.router';
import http from '@ohos.net.http';
import { ApiEndpoints, EnvConfig } from '../common/constants';

// 环境类型定义
type EnvType = "DEVELOPMENT" | "PRODUCTION";

// 获取基础URL
const getBaseUrl = (): string => {
  return EnvConfig[EnvConfig.CURRENT as EnvType];
};

// 获取完整API URL
const getApiUrl = (endpoint: string): string => {
  return `${getBaseUrl()}${endpoint}`;
};

// 广告数据接口
interface AdData {
  id: number;
  imageUrl: string;
  linkUrl?: string;
  duration: number;
  type: number;
}

// 后端响应接口
interface ApiResponse<T> {
  code: number;
  message: string;
  data: T;
}

@Entry
@Component
struct SplashPage {
  @State countdownTime: number = 3;
  @State adImageUrl: string | Resource = $r('app.media.ad_splash_default');
  @State adData: AdData | null = null;
  @State isLoading: boolean = true;
  private intervalId: number = -1;

  aboutToAppear(): void {
    this.loadAdData();
  }

  aboutToDisappear(): void {
    this.clearCountdown();
  }

  // 从后端加载广告数据
  private async loadAdData(): Promise<void> {
    try {
      const httpRequest = http.createHttp();
      const url = getApiUrl(ApiEndpoints.AD.SPLASH);

      console.log('请求广告接口:', url);

      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
        connectTimeout: 10000,
        readTimeout: 10000
      });

      console.log('广告接口响应状态:', response.responseCode);
      console.log('广告接口响应数据:', response.result);

      if (response.responseCode === 200) {
        const result: ApiResponse<AdData> = JSON.parse(response.result as string);
        if (result.code === 200 && result.data) {
          this.adData = result.data;
          this.adImageUrl = result.data.imageUrl;
          this.countdownTime = result.data.duration || 3;
          console.log('广告数据加载成功:', this.adData);
        } else {
          console.warn('广告接口返回异常:', result.message);
          this.useDefaultConfig();
        }
      } else {
        console.error('广告接口请求失败, 状态码:', response.responseCode);
        this.useDefaultConfig();
      }

      httpRequest.destroy();
    } catch (error) {
      console.error('加载广告数据失败:', error.message);
      this.useDefaultConfig();
    } finally {
      this.isLoading = false;
      this.startCountdown();
    }
  }

  // 使用默认配置
  private useDefaultConfig(): void {
    this.countdownTime = 3;
    this.adImageUrl = $r('app.media.ad_splash_default');
    this.adData = null;
  }

  // 开始倒计时
  private startCountdown(): void {
    this.intervalId = setInterval(() => {
      this.countdownTime--;
      if (this.countdownTime <= 0) {
        this.clearCountdown();
        this.navigateToHomePage();
      }
    }, 1000);
  }

  // 清除倒计时
  private clearCountdown(): void {
    if (this.intervalId !== -1) {
      clearInterval(this.intervalId);
      this.intervalId = -1;
    }
  }

  // 跳转到首页
  private navigateToHomePage(): void {
    router.pushUrl({
      url: 'pages/HomePage'
    }).catch((error: Error) => {
      console.error('跳转首页失败:', error.message);
    });
  }

  // 跳过广告
  private skipAd(): void {
    this.clearCountdown();
    this.navigateToHomePage();
  }

  // 点击广告处理
  private onAdClick(): void {
    if (this.adData?.linkUrl) {
      console.log('广告点击跳转:', this.adData.linkUrl);
    }
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      // 加载状态
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(50)
            .height(50)
            .color(Color.White)

          Text('加载中...')
            .fontSize(16)
            .fontColor(Color.White)
            .margin({ top: 16 })
        }
      } else {
        // 广告内容
        Stack({ alignContent: Alignment.TopEnd }) {
          // 背景广告图片
          Image(this.adImageUrl)
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Cover)
            .backgroundColor('#000000')
            .onClick(() => this.onAdClick())
            .onError(() => {
              console.error('广告图片加载失败');
              this.adImageUrl = $r('app.media.ad_splash_default');
            })

          // 跳过按钮和倒计时
          Row() {
            Text(`跳过 ${this.countdownTime}s`)
              .fontSize(14)
              .fontColor(Color.White)
              .backgroundColor('rgba(0, 0, 0, 0.6)')
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .borderRadius(15)
              .onClick(() => this.skipAd())
          }
          .width('100%')
          .justifyContent(FlexAlign.End)
          .padding({ top: 50, right: 20 })
        }
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#000000')
  }
}