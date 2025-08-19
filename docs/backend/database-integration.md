# Database Integration Guide

Database integration patterns, implementations, and best practices for backend development. This extends the quick reference patterns from `/ai/rules/backend/database-integration.md`.

## Table of Contents

- [Repository Pattern Implementation](#repository-pattern-implementation)
- [Database-Specific Implementations](#database-specific-implementations)
- [Transaction Management](#transaction-management)
- [Query Optimization](#query-optimization)
- [Caching Strategies](#caching-strategies)
- [Performance Monitoring](#performance-monitoring)
- [Security Implementation](#security-implementation)
- [Production Deployment](#production-deployment)

## Repository Pattern Implementation

### Complete Base Repository

```typescript
import { PrismaClient } from '@prisma/client';

abstract class BaseRepository<T, CreateT, UpdateT, ID = string> {
  protected db: PrismaClient;
  protected modelName: string;

  constructor(db: PrismaClient, modelName: string) {
    this.db = db;
    this.modelName = modelName;
  }

  async findById(id: ID): Promise<T | null> {
    return this.db[this.modelName].findUnique({
      where: { id }
    });
  }

  async findMany(options: QueryOptions = {}): Promise<PaginatedResult<T>> {
    const { pagination, sorting, filters, include } = options;
    const { page = 1, limit = 20 } = pagination || {};
    const skip = (page - 1) * limit;

    const [data, total] = await Promise.all([
      this.db[this.modelName].findMany({
        where: this.buildWhereClause(filters),
        orderBy: this.buildOrderBy(sorting),
        skip,
        take: limit,
        include: this.buildInclude(include)
      }),
      this.db[this.modelName].count({
        where: this.buildWhereClause(filters)
      })
    ]);

    return {
      data,
      meta: {
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit)
      }
    };
  }

  async create(entity: CreateT): Promise<T> {
    return this.db[this.modelName].create({
      data: entity
    });
  }

  async update(id: ID, updates: UpdateT): Promise<T> {
    return this.db[this.modelName].update({
      where: { id },
      data: updates
    });
  }

  async delete(id: ID): Promise<void> {
    await this.db[this.modelName].delete({
      where: { id }
    });
  }

  async createMany(entities: CreateT[]): Promise<T[]> {
    const result = await this.db[this.modelName].createMany({
      data: entities,
      skipDuplicates: true
    });
    return result;
  }

  async updateMany(filter: QueryFilter<T>, updates: UpdateT): Promise<number> {
    const result = await this.db[this.modelName].updateMany({
      where: this.buildWhereClause(filter),
      data: updates
    });
    return result.count;
  }

  async findBy(filter: QueryFilter<T>, options: QueryOptions = {}): Promise<PaginatedResult<T>> {
    return this.findMany({ ...options, filters: filter });
  }

  async count(filter?: QueryFilter<T>): Promise<number> {
    return this.db[this.modelName].count({
      where: this.buildWhereClause(filter)
    });
  }

  async exists(filter: QueryFilter<T>): Promise<boolean> {
    const count = await this.count(filter);
    return count > 0;
  }

  private buildWhereClause(filters?: QueryFilter<T>) {
    if (!filters) return undefined;

    const where: any = {};
    for (const [key, value] of Object.entries(filters)) {
      if (typeof value === 'object' && value !== null) {
        // Handle query operators
        const operators = value as QueryOperator<any>;
        where[key] = {};
        
        if (operators.$eq !== undefined) where[key] = operators.$eq;
        if (operators.$ne !== undefined) where[key].not = operators.$ne;
        if (operators.$in !== undefined) where[key].in = operators.$in;
        if (operators.$nin !== undefined) where[key].notIn = operators.$nin;
        if (operators.$gt !== undefined) where[key].gt = operators.$gt;
        if (operators.$gte !== undefined) where[key].gte = operators.$gte;
        if (operators.$lt !== undefined) where[key].lt = operators.$lt;
        if (operators.$lte !== undefined) where[key].lte = operators.$lte;
        if (operators.$contains !== undefined) {
          where[key].contains = operators.$contains;
          where[key].mode = 'insensitive';
        }
      } else {
        where[key] = value;
      }
    }
    return where;
  }

  private buildOrderBy(sorting?: Array<{ field: string; direction: 'ASC' | 'DESC' }>) {
    if (!sorting) return undefined;
    return sorting.map(sort => ({
      [sort.field]: sort.direction.toLowerCase()
    }));
  }

  private buildInclude(include?: string[]) {
    if (!include) return undefined;
    const includeObj: any = {};
    include.forEach(relation => {
      includeObj[relation] = true;
    });
    return includeObj;
  }
}
```

### Concrete Repository Example

```typescript
interface User {
  id: string;
  email: string;
  name: string;
  role: string;
  createdAt: Date;
  updatedAt: Date;
}

interface CreateUser {
  email: string;
  name: string;
  role: string;
}

interface UpdateUser {
  name?: string;
  role?: string;
}

class UserRepository extends BaseRepository<User, CreateUser, UpdateUser> {
  constructor(db: PrismaClient) {
    super(db, 'user');
  }

  async findByEmail(email: string): Promise<User | null> {
    return this.db.user.findUnique({
      where: { email }
    });
  }

  async findActiveUsers(): Promise<User[]> {
    return this.db.user.findMany({
      where: {
        deletedAt: null,
        status: 'ACTIVE'
      },
      orderBy: { createdAt: 'desc' }
    });
  }

  async updateLastLogin(userId: string): Promise<void> {
    await this.db.user.update({
      where: { id: userId },
      data: { lastLoginAt: new Date() }
    });
  }
}
```

## Database-Specific Implementations

### PostgreSQL with Prisma

```typescript
// prisma/schema.prisma
generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model User {
  id        String   @id @default(cuid())
  email     String   @unique
  name      String
  role      String   @default("USER")
  posts     Post[]
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt

  @@map("users")
}

model Post {
  id        String   @id @default(cuid())
  title     String
  content   String?
  published Boolean  @default(false)
  author    User     @relation(fields: [authorId], references: [id])
  authorId  String
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt

  @@map("posts")
}
```

```typescript
// database/connection.ts
import { PrismaClient } from '@prisma/client';

class DatabaseConnection {
  private static instance: PrismaClient;

  static getInstance(): PrismaClient {
    if (!DatabaseConnection.instance) {
      DatabaseConnection.instance = new PrismaClient({
        log: process.env.NODE_ENV === 'development' ? ['query', 'info', 'warn', 'error'] : ['error'],
        datasources: {
          db: {
            url: process.env.DATABASE_URL
          }
        }
      });
    }
    return DatabaseConnection.instance;
  }

  static async disconnect(): Promise<void> {
    if (DatabaseConnection.instance) {
      await DatabaseConnection.instance.$disconnect();
    }
  }

  static async healthCheck(): Promise<boolean> {
    try {
      const db = DatabaseConnection.getInstance();
      await db.$queryRaw`SELECT 1`;
      return true;
    } catch (error) {
      console.error('Database health check failed:', error);
      return false;
    }
  }
}

export default DatabaseConnection;
```

### Redis Caching Integration

```typescript
// cache/RedisCache.ts
import Redis from 'ioredis';

class RedisCache {
  private client: Redis;

  constructor() {
    this.client = new Redis({
      host: process.env.REDIS_HOST || 'localhost',
      port: parseInt(process.env.REDIS_PORT || '6379'),
      retryDelayOnFailover: 100,
      maxRetriesPerRequest: 3,
      lazyConnect: true
    });
  }

  async get<T>(key: string): Promise<T | null> {
    try {
      const value = await this.client.get(key);
      return value ? JSON.parse(value) : null;
    } catch (error) {
      console.error('Redis get error:', error);
      return null;
    }
  }

  async set(key: string, value: any, ttlSeconds: number = 3600): Promise<void> {
    try {
      await this.client.setex(key, ttlSeconds, JSON.stringify(value));
    } catch (error) {
      console.error('Redis set error:', error);
    }
  }

  async del(key: string): Promise<void> {
    try {
      await this.client.del(key);
    } catch (error) {
      console.error('Redis delete error:', error);
    }
  }

  async invalidatePattern(pattern: string): Promise<void> {
    try {
      const keys = await this.client.keys(pattern);
      if (keys.length > 0) {
        await this.client.del(...keys);
      }
    } catch (error) {
      console.error('Redis pattern invalidation error:', error);
    }
  }
}

export default new RedisCache();
```

## Transaction Management

### Prisma Transactions

```typescript
// services/UserService.ts
class UserService {
  constructor(
    private userRepo: UserRepository,
    private db: PrismaClient
  ) {}

  async createUserWithProfile(userData: CreateUser, profileData: CreateProfile): Promise<User> {
    return this.db.$transaction(async (tx) => {
      // Create user
      const user = await tx.user.create({
        data: userData
      });

      // Create profile
      await tx.profile.create({
        data: {
          ...profileData,
          userId: user.id
        }
      });

      // Send welcome email (non-transactional)
      await this.sendWelcomeEmail(user.email);

      return user;
    });
  }

  async transferUserData(fromUserId: string, toUserId: string): Promise<void> {
    await this.db.$transaction(async (tx) => {
      // Transfer posts
      await tx.post.updateMany({
        where: { authorId: fromUserId },
        data: { authorId: toUserId }
      });

      // Transfer comments
      await tx.comment.updateMany({
        where: { authorId: fromUserId },
        data: { authorId: toUserId }
      });

      // Deactivate old user
      await tx.user.update({
        where: { id: fromUserId },
        data: { status: 'MERGED' }
      });
    }, {
      maxWait: 5000, // 5 seconds
      timeout: 10000 // 10 seconds
    });
  }
}
```

## Query Optimization

### Index Strategies

```sql
-- PostgreSQL Indexes
-- Single column indexes
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_posts_published ON posts(published);

-- Composite indexes
CREATE INDEX idx_posts_author_published ON posts(author_id, published);
CREATE INDEX idx_users_role_created ON users(role, created_at DESC);

-- Partial indexes
CREATE INDEX idx_posts_published_true ON posts(created_at DESC) WHERE published = true;

-- Full-text search
CREATE INDEX idx_posts_search ON posts USING GIN(to_tsvector('english', title || ' ' || content));
```

### Query Optimization Patterns

```typescript
// services/PostService.ts
class PostService {
  // Use select to limit fields
  async getPostSummaries(): Promise<PostSummary[]> {
    return this.db.post.findMany({
      select: {
        id: true,
        title: true,
        createdAt: true,
        author: {
          select: {
            id: true,
            name: true
          }
        }
      },
      where: { published: true },
      orderBy: { createdAt: 'desc' },
      take: 20
    });
  }

  // Use cursor-based pagination for large datasets
  async getPostsCursor(cursor?: string, limit: number = 20): Promise<CursorResult<Post>> {
    const posts = await this.db.post.findMany({
      take: limit + 1,
      cursor: cursor ? { id: cursor } : undefined,
      where: { published: true },
      orderBy: { createdAt: 'desc' },
      include: {
        author: {
          select: { id: true, name: true }
        }
      }
    });

    const hasNextPage = posts.length > limit;
    const data = hasNextPage ? posts.slice(0, -1) : posts;
    const nextCursor = hasNextPage ? data[data.length - 1].id : null;

    return { data, nextCursor, hasNextPage };
  }

  // Use raw queries for complex operations
  async getPostStatsByAuthor(): Promise<AuthorStats[]> {
    return this.db.$queryRaw`
      SELECT 
        u.id,
        u.name,
        COUNT(p.id) as post_count,
        AVG(p.view_count) as avg_views
      FROM users u
      LEFT JOIN posts p ON u.id = p.author_id AND p.published = true
      GROUP BY u.id, u.name
      HAVING COUNT(p.id) > 0
      ORDER BY post_count DESC
      LIMIT 10
    `;
  }
}
```

## Performance Monitoring

### Database Metrics Collection

```typescript
// monitoring/DatabaseMetrics.ts
import { PrismaClient } from '@prisma/client';
import { createPrometheusMetrics } from './prometheus';

class DatabaseMetrics {
  private metrics = createPrometheusMetrics();

  constructor(private db: PrismaClient) {
    this.setupMiddleware();
  }

  private setupMiddleware() {
    this.db.$use(async (params, next) => {
      const start = Date.now();
      const model = params.model || 'unknown';
      const action = params.action || 'unknown';

      try {
        const result = await next(params);
        const duration = Date.now() - start;
        
        // Record metrics
        this.metrics.queryDuration.observe(
          { model, action, status: 'success' },
          duration
        );
        
        this.metrics.queryCount.inc({
          model,
          action,
          status: 'success'
        });

        return result;
      } catch (error) {
        const duration = Date.now() - start;
        
        this.metrics.queryDuration.observe(
          { model, action, status: 'error' },
          duration
        );
        
        this.metrics.queryCount.inc({
          model,
          action,
          status: 'error'
        });
        
        throw error;
      }
    });
  }
}
```

## Security Implementation

### Input Validation and SQL Injection Prevention

```typescript
// middleware/validation.ts
import { z } from 'zod';

const userCreateSchema = z.object({
  email: z.string().email().toLowerCase(),
  name: z.string().min(2).max(100).trim(),
  role: z.enum(['USER', 'ADMIN', 'MODERATOR']).default('USER')
});

export const validateUserCreate = (data: unknown) => {
  return userCreateSchema.parse(data);
};

// SQL Injection Prevention
class SecureRepository {
  // Always use parameterized queries
  async findUsersByEmailDomain(domain: string): Promise<User[]> {
    // Good: Parameterized query
    return this.db.$queryRaw`
      SELECT * FROM users 
      WHERE email LIKE ${`%@${domain}`}
    `;
  }

  // Input sanitization
  async searchUsers(query: string): Promise<User[]> {
    // Sanitize search input
    const sanitizedQuery = query
      .replace(/[%_]/g, '\\$&') // Escape SQL wildcards
      .trim();

    if (sanitizedQuery.length < 3) {
      throw new Error('Search query too short');
    }

    return this.db.user.findMany({
      where: {
        OR: [
          { name: { contains: sanitizedQuery, mode: 'insensitive' } },
          { email: { contains: sanitizedQuery, mode: 'insensitive' } }
        ]
      },
      take: 50 // Limit results
    });
  }
}
```

## Production Deployment

### Environment Configuration

```typescript
// config/database.ts
interface DatabaseConfig {
  url: string;
  poolSize: number;
  connectionTimeout: number;
  queryTimeout: number;
  ssl: boolean;
}

const getDatabaseConfig = (): DatabaseConfig => {
  const env = process.env.NODE_ENV || 'development';
  
  const baseConfig = {
    url: process.env.DATABASE_URL!,
    ssl: env === 'production'
  };

  switch (env) {
    case 'production':
      return {
        ...baseConfig,
        poolSize: 20,
        connectionTimeout: 60000,
        queryTimeout: 30000
      };
    case 'staging':
      return {
        ...baseConfig,
        poolSize: 10,
        connectionTimeout: 30000,
        queryTimeout: 15000
      };
    default: // development
      return {
        ...baseConfig,
        poolSize: 5,
        connectionTimeout: 10000,
        queryTimeout: 5000
      };
  }
};

export default getDatabaseConfig();
```

### Health Checks and Migration Management

```typescript
// health/DatabaseHealthCheck.ts
class DatabaseHealthCheck {
  constructor(private db: PrismaClient) {}

  async check(): Promise<HealthStatus> {
    const checks = await Promise.allSettled([
      this.checkConnection(),
      this.checkReadWrite(),
      this.checkPerformance()
    ]);

    const results = checks.map((check, index) => ({
      name: ['connection', 'readWrite', 'performance'][index],
      status: check.status === 'fulfilled' ? 'healthy' : 'unhealthy',
      message: check.status === 'fulfilled' ? check.value : check.reason.message,
      timestamp: new Date()
    }));

    const overallStatus = results.every(r => r.status === 'healthy') ? 'healthy' : 'unhealthy';

    return {
      status: overallStatus,
      checks: results
    };
  }

  private async checkConnection(): Promise<string> {
    await this.db.$queryRaw`SELECT 1`;
    return 'Database connection successful';
  }

  private async checkReadWrite(): Promise<string> {
    const testId = `health-check-${Date.now()}`;
    
    // Create test record
    await this.db.healthCheck.create({
      data: { id: testId, timestamp: new Date() }
    });
    
    // Read test record
    const record = await this.db.healthCheck.findUnique({
      where: { id: testId }
    });
    
    if (!record) {
      throw new Error('Failed to read test record');
    }
    
    // Clean up
    await this.db.healthCheck.delete({
      where: { id: testId }
    });
    
    return 'Read/Write operations successful';
  }
}
```

This comprehensive guide covers all aspects of database integration for backend development. For quick reference patterns and essential setup, refer back to `/agents/rules/backend/database-integration.md`.