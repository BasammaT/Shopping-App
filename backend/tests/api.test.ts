import request from 'supertest';
import { beforeEach, describe, expect, it } from 'vitest';
import { createApp } from '../src/app';
import { Product } from '../src/domain';
import { Email, Mailer } from '../src/mail/Mailer';
import { ProductProvider } from '../src/providers/ProductProvider';
import { CatalogService } from '../src/services/CatalogService';
import { EnquiryService } from '../src/services/EnquiryService';

const mk = (id: number, category: string, rate: number, title = `Item ${id}`): Product => ({
  id, title, price: 10 + id, description: `desc ${id}`, category, imageUrl: 'http://img', rating: { rate, count: 10 },
});
const data = [
  mk(1, 'electronics', 4.9, 'Gaming Monitor'), mk(2, 'electronics', 3.0), mk(3, 'electronics', 4.0),
  mk(4, 'jewelery', 4.5, 'Gold Ring'), mk(5, 'jewelery', 2.0), mk(6, 'clothes', 4.8), mk(7, 'clothes', 1.0),
];

class FakeProvider implements ProductProvider {
  fail = false;
  private guard() { if (this.fail) throw new Error('down'); }
  async listProducts() { this.guard(); return data; }
  async listByCategory(c: string) { return data.filter((p) => p.category === c); }
  async listCategories() { return ['electronics', 'jewelery', 'clothes']; }
  async getProduct(id: number) { return data.find((p) => p.id === id) ?? null; }
}
class FakeMailer implements Mailer {
  sent: Email[] = [];
  fail = false;
  async send(e: Email) { if (this.fail) throw new Error('smtp'); this.sent.push(e); }
}

let mailer: FakeMailer;
let app: ReturnType<typeof createApp>;
beforeEach(() => {
  mailer = new FakeMailer();
  const provider = new FakeProvider();
  app = createApp(
    new CatalogService(provider, { featuredIds: [], topRatedPerCategory: 2 }),
    new EnquiryService(provider, mailer, { to: 'sales@x.com', from: 'cat@x.com' }),
  );
});

describe('home', () => {
  it('returns exactly 5 featured products, best rated first', async () => {
    const res = await request(app).get('/api/products/featured');
    expect(res.status).toBe(200);
    expect(res.body.map((p: Product) => p.id)).toEqual([1, 6, 4, 3, 2]);
  });
  it('honours configured featured ids', async () => {
    const provider = new FakeProvider();
    const a = createApp(new CatalogService(provider, { featuredIds: [7, 5], topRatedPerCategory: 2 }), new EnquiryService(provider, mailer, { to: '', from: '' }));
    const res = await request(a).get('/api/products/featured');
    expect(res.body.map((p: Product) => p.id)).toEqual([7, 5]);
  });
});

describe('category', () => {
  it('splits top rated from additional products', async () => {
    const res = await request(app).get('/api/categories/electronics/products');
    expect(res.body.topRated.map((p: Product) => p.id)).toEqual([1, 3]);
    expect(res.body.more.map((p: Product) => p.id)).toEqual([2]);
  });
  it('404s for unknown category', async () => {
    expect((await request(app).get('/api/categories/nope/products')).status).toBe(404);
  });
});

describe('search', () => {
  it('only returns matching products (case-insensitive)', async () => {
    const res = await request(app).get('/api/products').query({ search: 'MONITOR' });
    expect(res.body.map((p: Product) => p.id)).toEqual([1]);
  });
  it('rejects empty search', async () => {
    expect((await request(app).get('/api/products').query({ search: ' ' })).status).toBe(400);
  });
});

describe('product', () => {
  it('returns details', async () => expect((await request(app).get('/api/products/4')).body.title).toBe('Gold Ring'));
  it('404 for missing, 400 for junk id', async () => {
    expect((await request(app).get('/api/products/999')).status).toBe(404);
    expect((await request(app).get('/api/products/abc')).status).toBe(400);
  });
});

describe('enquiry', () => {
  const valid = { productId: 1, name: 'Ann', email: 'ann@example.com', message: 'Is it in stock?' };
  it('emails sales and returns 201', async () => {
    const res = await request(app).post('/api/enquiries').send(valid);
    expect(res.status).toBe(201);
    expect(mailer.sent).toHaveLength(1);
    expect(mailer.sent[0]).toMatchObject({ to: 'sales@x.com', replyTo: 'ann@example.com' });
    expect(mailer.sent[0].text).toContain('Gaming Monitor');
  });
  it('validates input and sends nothing', async () => {
    const res = await request(app).post('/api/enquiries').send({ ...valid, email: 'bad' });
    expect(res.status).toBe(400);
    expect(mailer.sent).toHaveLength(0);
  });
  it('404s for unknown product', async () => {
    expect((await request(app).post('/api/enquiries').send({ ...valid, productId: 99 })).status).toBe(404);
  });
  it('surfaces mail failure as 502 without leaking details', async () => {
    mailer.fail = true;
    const res = await request(app).post('/api/enquiries').send(valid);
    expect(res.status).toBe(502);
    expect(JSON.stringify(res.body)).not.toContain('smtp');
  });
});
