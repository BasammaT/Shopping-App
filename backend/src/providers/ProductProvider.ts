import { Product } from '../domain';

/** Port for any product data source (Fake Store today; DB / CMS / ERP later). */
export interface ProductProvider {
  listProducts(): Promise<Product[]>;
  listByCategory(categoryId: string): Promise<Product[]>;
  listCategories(): Promise<string[]>;
  getProduct(id: number): Promise<Product | null>;
}
