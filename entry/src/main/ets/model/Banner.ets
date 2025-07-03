/**
 * 轮播图数据模型
 */
export interface Banner {
  id: number;
  title: string;
  image: string;        // 改为 image，与后端一致
  link?: string;        // 改为 link，与后端一致
  sort: number;
  status: number;
}
