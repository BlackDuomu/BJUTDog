/**
 * 菜品数据模型
 */
export interface Dish {
  id: number;
  name: string;
  description: string;
  price: number;
  imageUrl: string;
  categoryId: number;
  categoryName?: string;
  status: number;
  sales: number;
  rating: number;
}

/**
 * 菜品分类模型
 */
export interface DishCategory {
  id: number;
  name: string;
  sort: number;
}
