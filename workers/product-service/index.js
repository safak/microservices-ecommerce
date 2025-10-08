/**
 * Neuraltale Product Service - Cloudflare Worker
 * Handles all product-related operations using D1 Database
 */

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    const path = url.pathname;
    const method = request.method;

    try {
      // Health check
      if (path === '/health') {
        return Response.json({
          status: 'ok',
          service: 'product-service',
          timestamp: Date.now()
        });
      }

      // Products endpoints
      if (path === '/products') {
        if (method === 'GET') {
          return await getProducts(request, env);
        } else if (method === 'POST') {
          return await createProduct(request, env);
        }
      }

      if (path.startsWith('/products/')) {
        const productId = path.split('/')[2];
        if (method === 'GET') {
          return await getProduct(productId, env);
        } else if (method === 'PUT') {
          return await updateProduct(productId, request, env);
        } else if (method === 'DELETE') {
          return await deleteProduct(productId, env);
        }
      }

      // Categories endpoints
      if (path === '/categories') {
        if (method === 'GET') {
          return await getCategories(env);
        } else if (method === 'POST') {
          return await createCategory(request, env);
        }
      }

      return Response.json({ message: 'Endpoint not found' }, { status: 404 });

    } catch (error) {
      console.error('Product Service Error:', error);
      return Response.json({
        message: 'Internal Server Error',
        error: error.message
      }, { status: 500 });
    }
  },
};

// Product operations
async function getProducts(request, env) {
  const url = new URL(request.url);
  const category = url.searchParams.get('category');
  const search = url.searchParams.get('search');
  const sort = url.searchParams.get('sort') || 'newest';
  const limit = url.searchParams.get('limit');

  let query = 'SELECT * FROM products WHERE 1=1';
  const params = [];

  if (category) {
    query += ' AND category_id = ?';
    params.push(category);
  }

  if (search) {
    query += ' AND (name LIKE ? OR description LIKE ?)';
    params.push(`%${search}%`, `%${search}%`);
  }

  // Sorting
  switch (sort) {
    case 'price_asc':
      query += ' ORDER BY price ASC';
      break;
    case 'price_desc':
      query += ' ORDER BY price DESC';
      break;
    case 'name':
      query += ' ORDER BY name ASC';
      break;
    default:
      query += ' ORDER BY created_at DESC';
  }

  if (limit) {
    query += ' LIMIT ?';
    params.push(parseInt(limit));
  }

  const { results } = await env.DB.prepare(query).bind(...params).all();
  return Response.json(results);
}

async function getProduct(id, env) {
  const { results } = await env.DB.prepare(
    'SELECT * FROM products WHERE id = ?'
  ).bind(id).all();

  if (results.length === 0) {
    return Response.json({ message: 'Product not found' }, { status: 404 });
  }

  return Response.json(results[0]);
}

async function createProduct(request, env) {
  const product = await request.json();
  
  const { success } = await env.DB.prepare(`
    INSERT INTO products (name, short_description, description, price, sizes, colors, images, category_id, created_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
  `).bind(
    product.name,
    product.shortDescription,
    product.description,
    product.price,
    JSON.stringify(product.sizes),
    JSON.stringify(product.colors),
    JSON.stringify(product.images),
    product.categoryId,
    new Date().toISOString()
  ).run();

  if (success) {
    return Response.json({ message: 'Product created successfully' }, { status: 201 });
  }

  return Response.json({ message: 'Failed to create product' }, { status: 500 });
}

async function updateProduct(id, request, env) {
  const product = await request.json();
  
  const { success } = await env.DB.prepare(`
    UPDATE products 
    SET name = ?, short_description = ?, description = ?, price = ?, sizes = ?, colors = ?, images = ?, category_id = ?
    WHERE id = ?
  `).bind(
    product.name,
    product.shortDescription,
    product.description,
    product.price,
    JSON.stringify(product.sizes),
    JSON.stringify(product.colors),
    JSON.stringify(product.images),
    product.categoryId,
    id
  ).run();

  if (success) {
    return Response.json({ message: 'Product updated successfully' });
  }

  return Response.json({ message: 'Failed to update product' }, { status: 500 });
}

async function deleteProduct(id, env) {
  const { success } = await env.DB.prepare(
    'DELETE FROM products WHERE id = ?'
  ).bind(id).run();

  if (success) {
    return Response.json({ message: 'Product deleted successfully' });
  }

  return Response.json({ message: 'Failed to delete product' }, { status: 500 });
}

// Category operations
async function getCategories(env) {
  const { results } = await env.DB.prepare('SELECT * FROM categories ORDER BY name').all();
  return Response.json(results);
}

async function createCategory(request, env) {
  const category = await request.json();
  
  const { success } = await env.DB.prepare(`
    INSERT INTO categories (name, description, created_at)
    VALUES (?, ?, ?)
  `).bind(
    category.name,
    category.description,
    new Date().toISOString()
  ).run();

  if (success) {
    return Response.json({ message: 'Category created successfully' }, { status: 201 });
  }

  return Response.json({ message: 'Failed to create category' }, { status: 500 });
}