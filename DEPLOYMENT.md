# Deployment Guide for Neuraltale E-commerce

## Architecture Overview
- **Frontend**: Vercel (Free)
- **Backend Services**: Railway ($5/month)
- **Databases**: Railway PostgreSQL + MongoDB (included)
- **Domain**: neuraltale.com (~$10-15/year)

## Total Cost: ~$5-10/month + domain

---

## 1. Prepare for Production

### Update Environment Variables for Production

#### Client App (.env.production)
```bash
NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY=pk_live_your_production_key
NEXT_PUBLIC_CLERK_SIGN_IN_URL=/sign-in
NEXT_PUBLIC_CLERK_SIGN_UP_URL=/sign-up

# Production API URLs
NEXT_PUBLIC_PRODUCT_SERVICE_URL=https://api.neuraltale.com/products
NEXT_PUBLIC_ORDER_SERVICE_URL=https://api.neuraltale.com/orders
NEXT_PUBLIC_PAYMENT_SERVICE_URL=https://api.neuraltale.com/payments
NEXT_PUBLIC_AUTH_SERVICE_URL=https://api.neuraltale.com/auth
```

#### Services (Railway Environment)
```bash
# Clerk
CLERK_SECRET_KEY=sk_live_your_production_key

# Databases (Railway will provide these)
DATABASE_URL=postgresql://user:pass@railway.app:5432/db
MONGO_URI=mongodb://user:pass@railway.app:27017/orders

# Stripe
STRIPE_SECRET_KEY=sk_live_your_stripe_key
STRIPE_WEBHOOK_SECRET=whsec_your_webhook_secret

# Google OAuth (for email)
GOOGLE_CLIENT_ID=your_oauth_client_id
GOOGLE_CLIENT_SECRET=your_oauth_client_secret
GOOGLE_REFRESH_TOKEN=your_refresh_token
```

---

## 2. Frontend Deployment (Vercel)

### A. Deploy Client App
1. **Connect GitHub to Vercel**
   - Go to vercel.com
   - Import your repository
   - Select `apps/client` as the project root

2. **Configure Build Settings**
   ```
   Framework: Next.js
   Root Directory: apps/client
   Build Command: cd ../.. && pnpm build --filter=client
   Output Directory: .next
   Install Command: cd ../.. && pnpm install
   ```

3. **Set Environment Variables**
   - Add all production environment variables
   - Set `NODE_ENV=production`

4. **Custom Domain**
   - Add `neuraltale.com` in Vercel domain settings
   - Update DNS records as instructed

### B. Deploy Admin App
1. **Create Second Vercel Project**
   - Import same repository
   - Select `apps/admin` as root
   - Configure subdomain: `admin.neuraltale.com`

---

## 3. Backend Deployment (Railway)

### A. Setup Railway Account
1. Sign up at railway.app
2. Connect your GitHub repository
3. Create new project from repository

### B. Deploy Services (Create 5 separate services)

#### Service 1: Product Service
```yaml
# railway.toml for product-service
[build]
buildCommand = "cd ../.. && pnpm install && pnpm build --filter=product-service"
startCommand = "cd apps/product-service && node dist/index.js"

[deploy]
healthcheckPath = "/health"
healthcheckTimeout = 300
restartPolicyType = "ON_FAILURE"
```

#### Service 2: Auth Service  
```yaml
# railway.toml for auth-service
[build]
buildCommand = "cd ../.. && pnpm install && pnpm build --filter=auth-service"
startCommand = "cd apps/auth-service && node dist/index.js"
```

#### Service 3: Order Service
```yaml
# railway.toml for order-service  
[build]
buildCommand = "cd ../.. && pnpm install && pnpm build --filter=order-service"
startCommand = "cd apps/order-service && node dist/index.js"
```

#### Service 4: Payment Service
```yaml
# railway.toml for payment-service
[build]
buildCommand = "cd ../.. && pnpm install && pnpm build --filter=payment-service"  
startCommand = "cd apps/payment-service && node dist/index.js"
```

#### Service 5: Email Service
```yaml
# railway.toml for email-service
[build]
buildCommand = "cd ../.. && pnpm install && pnpm build --filter=email-service"
startCommand = "cd apps/email-service && node dist/index.js"
```

### C. Add Databases
1. **PostgreSQL** (for products)
   - Add PostgreSQL plugin in Railway
   - Copy DATABASE_URL to product-service environment

2. **MongoDB** (for orders)  
   - Add MongoDB plugin in Railway
   - Copy connection string to order-service environment

3. **Redis** (for Kafka alternative - optional)
   - For cost savings, consider Redis pub/sub instead of Kafka
   - Add Redis plugin in Railway

---

## 4. Domain Configuration

### A. Purchase Domain
- Buy neuraltale.com from Namecheap, GoDaddy, or Cloudflare
- Use Cloudflare for free DNS management

### B. DNS Records
```
Type    Name     Value                           TTL
A       @        76.76.19.19 (Vercel IP)       Auto  
CNAME   admin    admin.neuraltale.vercel.app   Auto
CNAME   api      your-railway-domain.up.railway.app  Auto
CNAME   www      neuraltale.com                Auto
```

---

## 5. Cost Breakdown

### Monthly Costs:
- **Vercel**: $0 (Free tier)
- **Railway**: $5 (Hobby plan)
- **Domain**: ~$1/month ($12/year)

### Annual Costs:
- **Domain renewal**: $10-15
- **Potential scaling**: $0-20/month as you grow

**Total: ~$6-10/month to start**

---

## 6. Alternative Ultra-Low-Cost Options

### Option A: All-Free Tier (~$0-15/year)
- **Frontend**: Vercel (free)
- **Backend**: Railway free tier (500 hours/month)
- **Database**: PlanetScale free tier or Supabase
- **Domain**: $10-15/year

### Option B: Cloudflare Pages + Workers (~$5/month)
- **Frontend**: Cloudflare Pages (free)
- **Backend**: Cloudflare Workers ($5/month)
- **Database**: D1 (free tier)
- **Domain**: Free with Cloudflare

---

## 7. Production Optimizations

### A. Security
- Set up CORS properly for production domains
- Use HTTPS everywhere
- Set secure environment variables

### B. Performance  
- Enable caching in Vercel
- Optimize images and assets
- Use CDN for static files

### C. Monitoring
- Set up error tracking (Sentry free tier)
- Monitor uptime (UptimeRobot free)
- Performance monitoring (Vercel Analytics)

---

## Quick Start Commands

```bash
# 1. Prepare production build
pnpm build

# 2. Test production builds locally
pnpm start

# 3. Deploy to Vercel
npx vercel --prod

# 4. Deploy to Railway  
railway up
```