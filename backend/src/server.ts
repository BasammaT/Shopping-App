import { createApp } from './app';
import { loadConfig } from './config';
import { SmtpMailer } from './mail/SmtpMailer';
import { CachingProvider } from './providers/CachingProvider';
import { FakeStoreProvider } from './providers/FakeStoreProvider';
import { CatalogService } from './services/CatalogService';
import { EnquiryService } from './services/EnquiryService';

// Composition root: the only place concrete implementations are chosen.
const cfg = loadConfig();
const provider = new CachingProvider(new FakeStoreProvider(cfg.fakeStoreBaseUrl));
const mailer = new SmtpMailer(cfg.smtp.host, cfg.smtp.port);
const app = createApp(
  new CatalogService(provider, cfg),
  new EnquiryService(provider, mailer, { to: cfg.salesEmail, from: cfg.mailFrom }),
);
app.listen(cfg.port, () => console.log(`API listening on :${cfg.port}`));
