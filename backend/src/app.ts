import express, { NextFunction, Request, Response } from 'express';
import helmet from 'helmet';
import { z } from 'zod';
import { AppError } from './domain';
import { CatalogService } from './services/CatalogService';
import { EnquiryService, EnquirySchema } from './services/EnquiryService';

export function createApp(catalog: CatalogService, enquiries: EnquiryService) {
  const app = express();
  app.use(helmet());
  app.use(express.json({ limit: '10kb' }));

  const api = express.Router();
  api.get('/products/featured', async (_req, res) => res.json(await catalog.featured()));
  api.get('/products', async (req, res) => {
    const { search } = z.object({ search: z.string().trim().min(1).max(100) }).parse(req.query);
    res.json(await catalog.search(search));
  });
  api.get('/products/:id', async (req, res) => {
    const id = z.coerce.number().int().positive().parse(req.params.id);
    res.json(await catalog.get(id));
  });
  api.get('/categories', async (_req, res) => res.json(await catalog.categories()));
  api.get('/categories/:id/products', async (req, res) => res.json(await catalog.byCategory(req.params.id)));
  api.post('/enquiries', async (req, res) => {
    await enquiries.submit(EnquirySchema.parse(req.body));
    res.status(201).json({ status: 'sent' });
  });

  app.get('/health', (_req, res) => res.json({ status: 'ok' }));
  app.use('/api', api);

  // Express 5 forwards async errors here.
  app.use((err: unknown, _req: Request, res: Response, _next: NextFunction) => {
    if (err instanceof z.ZodError) {
      return res.status(400).json({ error: { message: err.issues.map((i) => `${i.path.join('.')}: ${i.message}`).join('; ') } });
    }
    if (err instanceof AppError) return res.status(err.status).json({ error: { message: err.message } });
    console.error(err);
    res.status(500).json({ error: { message: 'Internal server error' } });
  });
  return app;
}
