import { AppError, Category, Product } from '../domain';
import { ProductProvider } from '../providers/ProductProvider';

const byRating = (a: Product, b: Product) => b.rating.rate - a.rating.rate || b.rating.count - a.rating.count;
const titleCase = (s: string) => s.charAt(0).toUpperCase() + s.slice(1);

export class CatalogService {
  constructor(
    private provider: ProductProvider,
    private opts: { featuredIds: number[]; topRatedPerCategory: number },
  ) {}

  async featured(): Promise<Product[]> {
    const all = await this.provider.listProducts();
    if (this.opts.featuredIds.length) {
      const chosen = this.opts.featuredIds.map((id) => all.find((p) => p.id === id)).filter((p): p is Product => !!p);
      if (chosen.length) return chosen.slice(0, 5);
    }
    return [...all].sort(byRating).slice(0, 5);
  }

  async categories(): Promise<Category[]> {
    return (await this.provider.listCategories()).map((id) => ({ id, name: titleCase(id) }));
  }

  async byCategory(categoryId: string) {
    const known = await this.provider.listCategories();
    if (!known.includes(categoryId)) throw new AppError(404, 'Category not found');
    const sorted = [...(await this.provider.listByCategory(categoryId))].sort(byRating);
    const n = this.opts.topRatedPerCategory;
    return { topRated: sorted.slice(0, n), more: sorted.slice(n) };
  }

  async search(term: string): Promise<Product[]> {
    const t = term.trim().toLowerCase();
    return (await this.provider.listProducts()).filter((p) =>
      [p.title, p.description, p.category].some((f) => f.toLowerCase().includes(t)),
    );
  }

  async get(id: number): Promise<Product> {
    const p = await this.provider.getProduct(id);
    if (!p) throw new AppError(404, 'Product not found');
    return p;
  }
}
