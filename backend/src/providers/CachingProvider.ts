import { Product } from '../domain';
import { ProductProvider } from './ProductProvider';

/** Decorator: short TTL cache so we don't hammer the upstream on every screen. */
export class CachingProvider implements ProductProvider {
  private cache = new Map<string, { at: number; value: Promise<unknown> }>();
  constructor(private inner: ProductProvider, private ttlMs = 60_000) {}

  private memo<T>(key: string, load: () => Promise<T>): Promise<T> {
    const hit = this.cache.get(key);
    if (hit && Date.now() - hit.at < this.ttlMs) return hit.value as Promise<T>;
    const value = load().catch((e) => {
      this.cache.delete(key); // never cache failures
      throw e;
    });
    this.cache.set(key, { at: Date.now(), value });
    return value;
  }

  listProducts() { return this.memo('all', () => this.inner.listProducts()); }
  listByCategory(c: string) { return this.memo(`cat:${c}`, () => this.inner.listByCategory(c)); }
  listCategories() { return this.memo('cats', () => this.inner.listCategories()); }
  getProduct(id: number): Promise<Product | null> { return this.memo(`p:${id}`, () => this.inner.getProduct(id)); }
}
