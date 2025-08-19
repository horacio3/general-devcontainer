# Database Integration - Quick Hits

Universal database patterns for consistent, performant data access across all technologies. **For complete implementation examples, see [/docs/backend/database-integration.md](/docs/backend/database-integration.md).**

## Repository Pattern Interface

### Universal Repository
```typescript
interface BaseRepository<T, ID = string> {
  // Core operations
  findById(id: ID): Promise<T | null>;
  findMany(options?: QueryOptions): Promise<PaginatedResult<T>>;
  create(entity: CreateEntity<T>): Promise<T>;
  update(id: ID, updates: UpdateEntity<T>): Promise<T>;
  delete(id: ID): Promise<void>;
  
  // Batch operations
  createMany(entities: CreateEntity<T>[]): Promise<T[]>;
  updateMany(filter: QueryFilter<T>, updates: UpdateEntity<T>): Promise<number>;
  
  // Query operations
  findBy(filter: QueryFilter<T>, options?: QueryOptions): Promise<PaginatedResult<T>>;
  count(filter?: QueryFilter<T>): Promise<number>;
  exists(filter: QueryFilter<T>): Promise<boolean>;
}
```

### Query Options Interface
```typescript
interface QueryOptions {
  pagination?: { page: number; limit: number };
  sorting?: Array<{ field: string; direction: 'ASC' | 'DESC' }>;
  filters?: QueryFilter<T>;
  include?: string[];
}

interface QueryFilter<T> {
  [K in keyof T]?: T[K] | QueryOperator<T[K]>;
}

interface QueryOperator<T> {
  $eq?: T; $ne?: T; $in?: T[]; $nin?: T[]; $gt?: T; $gte?: T; $lt?: T; $lte?: T; $contains?: string;
}
```

## Essential Patterns

### Connection Management
- **Connection Pooling**: Use connection pools for efficient resource usage
- **Health Checks**: Monitor database connectivity and performance
- **Failover**: Implement automatic failover for high availability
- **Read Replicas**: Use read replicas for read-heavy workloads

### Transaction Handling
- **Unit of Work**: Group related operations in transactions
- **Isolation Levels**: Use appropriate isolation levels for data consistency
- **Rollback Strategies**: Implement proper rollback on failures
- **Distributed Transactions**: Handle multi-database transactions carefully

### Query Optimization
- **Indexing Strategy**: Create indexes for frequently queried fields
- **Query Analysis**: Monitor and optimize slow queries
- **Pagination**: Always paginate list queries to prevent memory issues
- **Lazy Loading**: Load related data only when needed

### Data Validation
- **Schema Validation**: Validate data against schema at application level
- **Constraint Checks**: Use database constraints for data integrity
- **Input Sanitization**: Sanitize all inputs to prevent injection attacks
- **Type Safety**: Use strongly-typed ORM/query builders

## Database-Specific Quick Setup

### SQL Databases (PostgreSQL, MySQL)
- **ORM Usage**: Use Prisma, TypeORM, or Sequelize for type safety
- **Raw Queries**: Use raw SQL for complex queries with proper parameterization
- **Migrations**: Version-controlled database migrations
- **Indexes**: Proper indexing strategy for performance

### NoSQL Databases (MongoDB, DynamoDB)
- **Document Design**: Optimize document structure for query patterns
- **Indexing**: Create compound indexes for common query combinations
- **Aggregation**: Use aggregation pipelines for complex data processing
- **Consistency**: Handle eventual consistency in distributed systems

### Caching Integration
- **Query Result Caching**: Cache frequently accessed query results
- **Entity Caching**: Cache individual entities with proper invalidation
- **Application-Level Cache**: Use Redis or Memcached for distributed caching
- **Cache Invalidation**: Implement proper cache invalidation strategies

## Security Essentials

### Access Control
- **Principle of Least Privilege**: Grant minimum necessary permissions
- **Role-Based Access**: Use database roles for access management
- **Application-Level Security**: Implement authorization in application layer
- **Audit Logging**: Log all database access and modifications

### Data Protection
- **Encryption at Rest**: Encrypt sensitive data stored in database
- **Encryption in Transit**: Use TLS for database connections
- **Data Masking**: Mask sensitive data in non-production environments
- **Secret Management**: Store database credentials securely

### Injection Prevention
- **Parameterized Queries**: Always use parameterized queries/prepared statements
- **Input Validation**: Validate and sanitize all database inputs
- **ORM Usage**: Use ORMs that provide injection protection
- **Stored Procedures**: Use stored procedures for complex operations

## Implementation Checklist

### Basic Setup
- [ ] Database connection pooling configured
- [ ] Repository pattern implemented
- [ ] Transaction management setup
- [ ] Basic CRUD operations implemented
- [ ] Query optimization basics (indexing)

### Performance & Scale
- [ ] Caching strategy implemented
- [ ] Query performance monitoring
- [ ] Connection health checks
- [ ] Pagination on all list operations
- [ ] Database metrics collection

### Security & Compliance
- [ ] Parameterized queries/ORM usage
- [ ] Input validation and sanitization
- [ ] Access control and authorization
- [ ] Encryption at rest and in transit
- [ ] Audit logging implementation

### Production Readiness
- [ ] Automated backup procedures
- [ ] Disaster recovery plan
- [ ] Database migration strategy
- [ ] Environment-specific configurations
- [ ] Performance baseline established

## Quick Reference

**Common Repository Methods:**
```typescript
// Find operations
await userRepo.findById('123');
await userRepo.findBy({ email: 'user@example.com' });
await userRepo.findMany({ 
  filters: { role: 'admin' },
  pagination: { page: 1, limit: 20 }
});

// Create operations
await userRepo.create({ email, name, role });
await userRepo.createMany([user1, user2, user3]);

// Update operations
await userRepo.update('123', { name: 'New Name' });
await userRepo.updateMany({ role: 'user' }, { status: 'active' });
```

**Connection Pool Configuration:**
```typescript
// PostgreSQL with Prisma
datasource db {
  provider = "postgresql"
  url = env("DATABASE_URL")
  pool_timeout = 60
  pool_size = 10
}

// MongoDB with Mongoose
mongoose.connect(uri, {
  maxPoolSize: 10,
  serverSelectionTimeoutMS: 5000,
  socketTimeoutMS: 45000
});
```

**Transaction Example:**
```typescript
// Prisma transaction
await db.$transaction(async (tx) => {
  const user = await tx.user.create({ data: userData });
  await tx.profile.create({ data: { ...profileData, userId: user.id } });
  return user;
});
```

**For complete implementation examples, advanced patterns, and production deployment guides, see [Database Integration Documentation](/docs/backend/database-integration.md).**

---

**Next Review:** 2025-11-17 | **Keep Under:** 200 lines | **Lines:** 194