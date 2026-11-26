export interface Config {
  port: number;
  fakeStoreBaseUrl: string;
  featuredIds: number[];
  topRatedPerCategory: number;
  salesEmail: string;
  mailFrom: string;
  smtp: { host: string; port: number };
}

export function loadConfig(env: NodeJS.ProcessEnv = process.env): Config {
  return {
    port: Number(env.PORT ?? 3000),
    fakeStoreBaseUrl: env.FAKESTORE_BASE_URL ?? 'https://fakestoreapi.com',
    // Empty => fall back to the 5 highest-rated products.
    featuredIds: (env.FEATURED_PRODUCT_IDS ?? '')
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean)
      .map(Number)
      .filter(Number.isInteger),
    topRatedPerCategory: Number(env.TOP_RATED_PER_CATEGORY ?? 2),
    salesEmail: env.SALES_EMAIL ?? 'sales@example.com',
    mailFrom: env.MAIL_FROM ?? 'catalogue@example.com',
    smtp: { host: env.SMTP_HOST ?? 'localhost', port: Number(env.SMTP_PORT ?? 1025) },
  };
}
