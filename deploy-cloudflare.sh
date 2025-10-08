#!/bin/bash
# Neuraltale Cloudflare Quick Deploy Script

echo "🌟 Neuraltale E-commerce - Cloudflare Deployment"
echo "================================================"

# Check prerequisites
command -v wrangler >/dev/null 2>&1 || { 
    echo "❌ Wrangler CLI not found. Installing..."
    npm install -g wrangler
}

command -v pnpm >/dev/null 2>&1 || { 
    echo "❌ pnpm is required but not installed. Aborting." >&2
    exit 1
}

echo "✅ Prerequisites check passed"

# Login check
if ! wrangler whoami >/dev/null 2>&1; then
    echo "🔐 Please login to Cloudflare..."
    wrangler auth login
fi

echo "📦 Installing dependencies..."
pnpm install

echo "🏗️  Building packages..."
pnpm build

echo "🗄️  Creating D1 database..."
if ! wrangler d1 list | grep -q "neuraltale-products"; then
    wrangler d1 create neuraltale-products
    echo "✅ Database created"
else
    echo "ℹ️  Database already exists"
fi

echo "📊 Applying database schema..."
wrangler d1 execute neuraltale-products --file=workers/schema.sql

echo "🚀 Deploying Workers..."

# Deploy Product Service
cd workers/product-service
echo "  📦 Deploying product-service..."
wrangler deploy
cd ../..

# Deploy API Gateway
cd workers/api-gateway  
echo "  📦 Deploying api-gateway..."
wrangler deploy
cd ../..

echo "🔐 Setting up secrets..."
echo "Please enter your Clerk secret key:"
wrangler secret put CLERK_SECRET_KEY --name neuraltale-api-gateway

echo "Please enter your Stripe secret key:"
wrangler secret put STRIPE_SECRET_KEY --name neuraltale-api-gateway

echo "✅ Backend deployment complete!"
echo ""
echo "🌐 Next Steps:"
echo "1. Go to https://pages.cloudflare.com"
echo "2. Connect your GitHub repository"
echo "3. Deploy apps/client as 'neuraltale-client'"
echo "4. Deploy apps/admin as 'neuraltale-admin'"
echo "5. Configure custom domains:"
echo "   - neuraltale.com → client app"
echo "   - admin.neuraltale.com → admin app"
echo ""
echo "🎉 Your Neuraltale e-commerce platform will be live soon!"
echo "💰 Total cost: $0-5/month + domain"