#!/bin/bash

# Neuraltale E-commerce Deployment Script
echo "🚀 Starting Neuraltale E-commerce Deployment..."

# Check if required tools are installed
command -v pnpm >/dev/null 2>&1 || { echo "❌ pnpm is required but not installed. Aborting." >&2; exit 1; }
command -v git >/dev/null 2>&1 || { echo "❌ git is required but not installed. Aborting." >&2; exit 1; }

echo "✅ Prerequisites check passed"

# Build all packages
echo "📦 Building all packages..."
pnpm install
pnpm build

echo "✅ Build completed successfully"

# Prepare production environment files
echo "🔧 Setting up production environment..."

# Check if production env files exist
if [ ! -f "apps/client/.env.production" ]; then
    echo "⚠️  Production environment files missing. Please configure:"
    echo "   - apps/client/.env.production"
    echo "   - Add your Clerk production keys"
    echo "   - Update API URLs after Railway deployment"
fi

echo "🎯 Next steps:"
echo ""
echo "1. 🌐 Frontend Deployment (Vercel):"
echo "   - Go to vercel.com and import this repository"
echo "   - Deploy apps/client to neuraltale.com"
echo "   - Deploy apps/admin to admin.neuraltale.com"
echo ""
echo "2. ⚡ Backend Deployment (Railway):"
echo "   - Go to railway.app and create new project"
echo "   - Deploy each service separately:"
echo "     * product-service"
echo "     * auth-service"
echo "     * order-service"
echo "     * payment-service"
echo "     * email-service"
echo ""
echo "3. 🗄️ Database Setup:"
echo "   - Add PostgreSQL plugin for product-service"
echo "   - Add MongoDB plugin for order-service"
echo ""
echo "4. 🌍 Domain Configuration:"
echo "   - Purchase neuraltale.com"
echo "   - Set up DNS records pointing to Vercel and Railway"
echo ""
echo "💰 Estimated monthly cost: $5-10 (Railway) + $10-15/year (domain)"
echo ""
echo "🔗 Useful links:"
echo "   - Vercel: https://vercel.com"
echo "   - Railway: https://railway.app"
echo "   - Cloudflare: https://cloudflare.com (for DNS)"
echo ""
echo "✨ Happy deploying! Your Neuraltale e-commerce platform will be live soon!"