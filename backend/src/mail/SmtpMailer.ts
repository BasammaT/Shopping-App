import nodemailer from 'nodemailer';
import { Email, Mailer } from './Mailer';

/** Works with Mailpit locally and with Amazon SES via its SMTP endpoint (set host/port/credentials). */
export class SmtpMailer implements Mailer {
  private transport: nodemailer.Transporter;
  constructor(host: string, port: number, auth?: { user: string; pass: string }) {
    this.transport = nodemailer.createTransport({ host, port, secure: false, auth });
  }
  async send(email: Email) {
    await this.transport.sendMail(email);
  }
}
