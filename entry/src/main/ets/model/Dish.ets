/**
 * 菜品数据模型
 */
export interface Dish {
  id: number;
  name: string;
  price: number;
  image?: string;
  imageUrl?: string;
  description?: string;
  categoryId: number;
  sales?: number;
  rating?: number;
  favorites?: number;
}

/**
 * 菜品分类模型
 */
export interface DishCategory {
  id: number;
  name: string;
  sort: number;
}
