/**
 * 轮播图数据模型
 */
export interface Banner {
  id: number;
  title: string;
  imageUrl: string;
  linkUrl?: string;
  sort: number;
  status: number;
}

