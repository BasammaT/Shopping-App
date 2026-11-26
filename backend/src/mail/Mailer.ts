export interface Email {
  to: string;
  from: string;
  replyTo?: string;
  subject: string;
  text: string;
}

/** Port for any email provider (SMTP/Mailpit now; SES, SendGrid, ... later). */
export interface Mailer {
  send(email: Email): Promise<void>;
}
