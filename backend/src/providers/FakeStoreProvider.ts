import { z } from 'zod';
import { AppError, Product } from '../domain';
import { ProductProvider } from './ProductProvider';

const Upstream = z.object({
  id: z.number(),
  title: z.string(),
  price: z.number(),
  description: z.string(),
  category: z.string(),
  image: z.string(),
  rating: z.object({ rate: z.number(), count: z.number() }),
});

const toProduct = (raw: unknown): Product => {
  const { image, ...rest } = Upstream.parse(raw);
  return { ...rest, imageUrl: image };
};

export class FakeStoreProvider implements ProductProvider {
  constructor(private baseUrl: string, private timeoutMs = 5000) {}

  private async get(path: string): Promise<unknown> {
    try {
      const res = await fetch(`${this.baseUrl}${path}`, { signal: AbortSignal.timeout(this.timeoutMs) });
      if (!res.ok) throw new Error(`status ${res.status}`);
      const text = await res.text();
      return text ? JSON.parse(text) : null; // Fake Store returns an empty body for unknown ids
    } catch (err) {
      throw new AppError(502, 'Product data source unavailable', String(err));
    }
  }

  private parseList(raw: unknown): Product[] {
    try {
      return z.array(z.unknown()).parse(raw).map(toProduct);
    } catch (err) {
      throw new AppError(502, 'Unexpected response from product data source', String(err));
    }
  }

  async listProducts() {
    return this.parseList(await this.get('/products'));
  }
  async listByCategory(categoryId: string) {
    return this.parseList(await this.get(`/products/category/${encodeURIComponent(categoryId)}`));
  }
  async listCategories() {
    return z.array(z.string()).parse(await this.get('/products/categories'));
  }
  async getProduct(id: number) {
    const raw = await this.get(`/products/${id}`);
    return raw ? toProduct(raw) : null;
  }
}
