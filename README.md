# Development Setup Guide

## Prerequisites
1. **Docker Desktop** - Install and start Docker Desktop
2. **Node.js 18+** - Already have this ✓
3. **pnpm** - Already have this ✓

## Setup Steps

### 1. Install Dependencies
```bash
pnpm install
```

### 2. Start Kafka (Required for all services)
```bash
cd packages/kafka
docker-compose up -d
```

### 3. Setup Databases

#### PostgreSQL (for product-service)
```bash
# Install PostgreSQL locally or use Docker
docker run --name postgres -e POSTGRES_PASSWORD=password -e POSTGRES_DB=products -p 5432:5432 -d postgres:13

# Update DATABASE_URL in apps/product-service/.env
DATABASE_URL="postgresql://postgres:password@localhost:5432/products"
```

#### MongoDB (for order-service)
```bash
# Install MongoDB locally or use Docker
docker run --name mongodb -p 27017:27017 -d mongo:latest

# Update MONGO_URI in apps/order-service/.env
MONGO_URI="mongodb://localhost:27017/orders"
```

### 4. Setup External Services

#### Clerk Authentication
1. Create account at https://clerk.com
2. Get your keys and update all .env files:
   - `CLERK_SECRET_KEY` (for backend services)
   - `NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY` (for frontend apps)

#### Stripe (for payments)
1. Create account at https://stripe.com
2. Update `apps/payment-service/.env`:
   - `STRIPE_SECRET_KEY`
   - `STRIPE_WEBHOOK_SECRET`

### 5. Generate Prisma Client
```bash
pnpm turbo db:generate --filter=@repo/product-db
```

### 6. Run Database Migrations
```bash
pnpm turbo db:migrate --filter=@repo/product-db
```

### 7. Start All Services
```bash
pnpm dev
```

## Service Ports
- product-service: http://localhost:8000
- order-service: http://localhost:8001  
- payment-service: http://localhost:8002
- auth-service: http://localhost:8003
- client: http://localhost:3002
- admin: http://localhost:3003

## Troubleshooting

### Common Issues
1. **"turbo not found"** - Run `pnpm install` first
2. **Services failing to start** - Check that Kafka is running
3. **Database connection errors** - Verify PostgreSQL/MongoDB are running
4. **Auth errors** - Check Clerk keys are set correctly

### Useful Commands
```bash
# Check if services are running
pnpm turbo dev --filter=product-service  # Start single service
pnpm turbo build                          # Build all packages
pnpm turbo check-types                    # TypeScript check

# Database operations
pnpm turbo db:generate --filter=@repo/product-db
pnpm turbo db:migrate --filter=@repo/product-db

# Kafka operations
cd packages/kafka
docker-compose up -d    # Start Kafka
docker-compose down     # Stop Kafka
```