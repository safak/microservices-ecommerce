# Copilot Instructions for E-commerce Microservices

This is a Turborepo-based e-commerce platform with microservices architecture using Kafka for inter-service communication.

## Architecture Overview

### Core Services (Backend)
- **auth-service** (port 8003): User authentication using Clerk, Express.js
- **product-service** (port 8000): Product catalog management, Express.js + Prisma
- **order-service** (port 8001): Order processing, Fastify framework
- **payment-service** (port 8002): Payment processing with Stripe, Fastify
- **email-service**: Email notifications (Kafka consumer only)

### Frontend Applications
- **client** (port 3002): Customer-facing Next.js app with Clerk auth
- **admin** (port 3003): Admin dashboard, Next.js app

### Shared Packages
- `@repo/kafka`: Kafka client/producer/consumer utilities
- `@repo/product-db`: Prisma schema and client for products
- `@repo/order-db`: MongoDB client for orders
- `@repo/types`: Shared TypeScript types across services
- `@repo/typescript-config`: Shared TypeScript configurations

## Key Patterns

### Service Communication
- **Kafka**: All services use Kafka for async messaging (3-broker cluster on ports 9094-9096)
- **REST APIs**: Synchronous communication between frontend and services
- **Service Discovery**: Hardcoded ports (8000-8003 for services, 3002-3003 for frontends)

### Authentication Flow
- **Clerk**: Used across all services and frontends for authentication
- **Middleware**: `shouldBeUser` and `shouldBeAdmin` patterns in each service
- **Token Validation**: Clerk JWT validation in service middleware

### Database Strategy
- **Product Service**: PostgreSQL via Prisma ORM (`@repo/product-db`)
- **Order Service**: MongoDB via custom client (`@repo/order-db`)
- **No shared database**: Each service owns its data

## Development Workflow

### Starting Services
```bash
# Start Kafka cluster first
cd packages/kafka && docker-compose up -d

# Start all services in dev mode
pnpm dev

# Or start specific service
turbo dev --filter=product-service
```

### Database Operations
```bash
# Generate Prisma client
turbo db:generate --filter=@repo/product-db

# Run migrations
turbo db:migrate --filter=@repo/product-db
```

### Package Scripts Pattern
- `dev`: Uses `tsx --env-file=.env --watch` for services
- `check-types`: TypeScript compilation check without emit
- Services use `"type": "module"` for ES modules

## Code Conventions

### Service Structure
```
src/
├── index.ts          # Main entry point with server setup
├── routes/           # API route handlers
├── middleware/       # Auth and validation middleware  
├── controllers/      # Business logic (product-service)
└── utils/           # Kafka setup and utilities
```

### Error Handling
- Global error middleware in Express services
- Consistent error response format: `{ message: string }`
- Health check endpoint at `/health` in all services

### TypeScript Setup
- Strict mode enabled via `@repo/typescript-config`
- Shared types in `@repo/types` prevent duplication
- All services use ES modules (`"type": "module"`)

## Integration Points

### Kafka Topics
- Services produce/consume events for order processing, notifications
- Each service creates Kafka client with unique `clientId`
- Connection to brokers: `["localhost:9094", "localhost:9095", "localhost:9096"]`

### Frontend-Backend Communication
- Client app communicates with all services via REST
- Admin app has elevated permissions for user management
- CORS configured per service for specific frontend origins

### External Dependencies
- **Clerk**: Authentication provider for all apps/services
- **Stripe**: Payment processing in payment-service
- **Prisma**: ORM for product database operations
- **KafkaJS**: Message broker client library