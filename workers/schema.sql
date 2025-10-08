-- Neuraltale D1 Database Schema
-- Run with: wrangler d1 execute neuraltale-products --file=schema.sql

-- Categories table
CREATE TABLE categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  description TEXT,
  created_at TEXT NOT NULL
);

-- Products table
CREATE TABLE products (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  short_description TEXT NOT NULL,
  description TEXT NOT NULL,
  price INTEGER NOT NULL,
  sizes TEXT NOT NULL, -- JSON array
  colors TEXT NOT NULL, -- JSON array  
  images TEXT NOT NULL, -- JSON object
  category_id INTEGER,
  popular BOOLEAN DEFAULT FALSE,
  created_at TEXT NOT NULL,
  FOREIGN KEY (category_id) REFERENCES categories (id)
);

-- Orders table (for D1)
CREATE TABLE orders (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending',
  total_amount INTEGER NOT NULL,
  items TEXT NOT NULL, -- JSON array of order items
  shipping_address TEXT NOT NULL, -- JSON object
  payment_intent_id TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

-- Order items table
CREATE TABLE order_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  order_id INTEGER NOT NULL,
  product_id INTEGER NOT NULL,
  quantity INTEGER NOT NULL,
  price INTEGER NOT NULL,
  size TEXT,
  color TEXT,
  FOREIGN KEY (order_id) REFERENCES orders (id),
  FOREIGN KEY (product_id) REFERENCES products (id)
);

-- Users table (for user management)
CREATE TABLE users (
  id TEXT PRIMARY KEY, -- Clerk user ID
  email TEXT NOT NULL UNIQUE,
  first_name TEXT,
  last_name TEXT,
  role TEXT DEFAULT 'user',
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

-- Insert sample categories
INSERT INTO categories (name, description, created_at) VALUES
('T-Shirts', 'Comfortable and stylish t-shirts for everyday wear', datetime('now')),
('Hoodies', 'Cozy hoodies perfect for cool weather', datetime('now')),
('Accessories', 'Stylish accessories to complete your look', datetime('now')),
('Shoes', 'Comfortable and fashionable footwear', datetime('now'));

-- Insert sample products
INSERT INTO products (name, short_description, description, price, sizes, colors, images, category_id, popular, created_at) VALUES
(
  'Classic Cotton T-Shirt',
  'Soft and comfortable cotton tee',
  'Made from 100% premium cotton, this classic t-shirt offers comfort and style for everyday wear. Features a relaxed fit and durable construction.',
  2999,
  '["S", "M", "L", "XL", "XXL"]',
  '["White", "Black", "Navy", "Gray"]',
  '{"main": "/products/tshirt-1.jpg", "gallery": ["/products/tshirt-1-1.jpg", "/products/tshirt-1-2.jpg"]}',
  1,
  true,
  datetime('now')
),
(
  'Premium Hoodie',
  'Cozy hoodie with kangaroo pocket',
  'Ultra-soft fleece hoodie with adjustable drawstring hood and spacious front pocket. Perfect for casual wear or layering.',
  5999,
  '["S", "M", "L", "XL"]',
  '["Black", "Gray", "Navy", "Burgundy"]',
  '{"main": "/products/hoodie-1.jpg", "gallery": ["/products/hoodie-1-1.jpg", "/products/hoodie-1-2.jpg"]}',
  2,
  true,
  datetime('now')
);