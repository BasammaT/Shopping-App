// Our own product model. Nothing outside providers/ knows about Fake Store's shape.
export interface Product {
  id: number;
  title: string;
  price: number;
  description: string;
  category: string;
  imageUrl: string;
  rating: { rate: number; count: number };
}

export interface Category {
  id: string; // stable key used in URLs, e.g. "men's clothing"
  name: string; // display name
}

export class AppError extends Error {
  constructor(public status: number, message: string, public details?: unknown) {
    super(message);
  }
}
