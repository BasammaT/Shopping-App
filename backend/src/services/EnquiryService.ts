import { z } from 'zod';
import { AppError } from '../domain';
import { Mailer } from '../mail/Mailer';
import { ProductProvider } from '../providers/ProductProvider';

export const EnquirySchema = z.object({
  productId: z.number().int().positive(),
  name: z.string().trim().min(1).max(100),
  email: z.string().trim().email().max(254),
  phone: z.string().trim().regex(/^[0-9+()\-\s]{6,20}$/, 'Invalid phone number').optional(),
  message: z.string().trim().min(1).max(2000),
});
export type Enquiry = z.infer<typeof EnquirySchema>;

const oneLine = (s: string) => s.replace(/[\r\n]+/g, ' ');

export class EnquiryService {
  constructor(private provider: ProductProvider, private mailer: Mailer, private cfg: { to: string; from: string }) {}

  async submit(enquiry: Enquiry): Promise<void> {
    const product = await this.provider.getProduct(enquiry.productId);
    if (!product) throw new AppError(404, 'Product not found');
    try {
      await this.mailer.send({
        to: this.cfg.to,
        from: this.cfg.from,
        replyTo: enquiry.email, // sales can reply straight to the customer
        subject: `New enquiry: ${oneLine(product.title)}`,
        text: [
          `Product: ${product.title} (#${product.id}) - $${product.price}`,
          `Name: ${enquiry.name}`,
          `Email: ${enquiry.email}`,
          `Phone: ${enquiry.phone ?? '-'}`,
          '',
          enquiry.message,
        ].join('\n'),
      });
    } catch (err) {
      console.error('enquiry email failed', err);
      throw new AppError(502, 'We could not send your enquiry. Please try again.');
    }
  }
}
