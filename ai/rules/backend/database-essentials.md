# Database Essentials - Quick Reference

Essential database patterns for AI tools - connection pools, indexing strategies, migrations, and repository patterns.

## Connection Patterns

### Basic Pool Setup
```typescript
const pool = new Pool({
  host: process.env.DB_HOST,
  port: parseInt(process.env.DB_PORT || '5432'),
  database: process.env.DB_NAME,
  user: process.env.DB_USER,
  password: process.env.DB_PASS,
  min: 2, max: 10,
  idleTimeoutMillis: 30000
});
```

### Environment Variables
```bash
DATABASE_URL=postgresql://user:pass@localhost:5432/dbname
DB_POOL_MIN=2
DB_POOL_MAX=10
```

## Schema Patterns

### Standard Table
```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

-- Essential indexes
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_status ON users(status) WHERE deleted_at IS NULL;
```

### Index Quick Rules
- **Foreign keys**: Always index `user_id`, `post_id`
- **Filters**: Partial indexes for soft deletes
- **Composite**: `(status, created_at)` for sorted results
- **Search**: GIN for JSON/text search

## Repository Pattern
```typescript
interface IRepository<T, ID> {
  findById(id: ID): Promise<T | null>;
  findAll(filters?: any): Promise<T[]>;
  create(data: Partial<T>): Promise<T>;
  update(id: ID, data: Partial<T>): Promise<T | null>;
  delete(id: ID): Promise<boolean>;
}

class UserRepository {
  constructor(private db: Pool) {}
  
  async findById(id: string) {
    const result = await this.db.query(
      'SELECT * FROM users WHERE id = $1 AND deleted_at IS NULL',
      [id]
    );
    return result.rows[0] || null;
  }
}
```

## Migration Pattern
```typescript
export async function up(knex: Knex) {
  await knex.schema.createTable('users', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.string('email', 255).unique().notNullable();
    table.string('name', 255).notNullable();
    table.timestamptz('created_at').defaultTo(knex.fn.now());
    table.timestamptz('deleted_at').nullable();
    table.index(['email']);
  });
}

export async function down(knex: Knex) {
  await knex.schema.dropTableIfExists('users');
}
```

### Migration Rules
- Add nullable columns first
- Use transactions for multi-step changes
- Always implement rollback
- Create indexes CONCURRENTLY

## Transaction Pattern
```typescript
async function withTransaction(pool: Pool, callback: Function) {
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const result = await callback(client);
    await client.query('COMMIT');
    return result;
  } catch (error) {
    await client.query('ROLLBACK');
    throw error;
  } finally {
    client.release();
  }
}
```

## Query Patterns
```sql
-- Efficient patterns
SELECT * FROM users ORDER BY created_at DESC LIMIT 20;
SELECT u.* FROM users u WHERE EXISTS (SELECT 1 FROM posts p WHERE p.user_id = u.id);
-- Use full-text search instead of LIKE '%term%'
WHERE to_tsvector(name) @@ to_tsquery('john');
```

## Health Check
```typescript
async function healthCheck(pool: Pool) {
  const start = Date.now();
  await pool.query('SELECT 1');
  return {
    responseTime: Date.now() - start,
    connections: pool.totalCount
  };
}
```

## Test Pattern
```typescript
class TestDb {
  async cleanup() {
    const tables = await this.getTables();
    for (const table of tables) {
      await this.pool.query(`TRUNCATE ${table} CASCADE`);
    }
  }
  
  async seed(table: string, data: any[]) {
    // Bulk insert test data
  }
}
```

## Naming Conventions
- **Tables**: `users`, `user_posts` (snake_case, plural)
- **Primary keys**: `id` (UUID)
- **Foreign keys**: `user_id`, `post_id`
- **Timestamps**: `created_at`, `updated_at`, `deleted_at`
- **Indexes**: `idx_users_email`, `idx_posts_user_id`

## Checklist
**Setup**: Connection pool, env vars, health check, migrations
**Schema**: UUID PKs, FK indexes, unique constraints, soft deletes
**Performance**: Query indexes, monitoring, timeouts
**Testing**: Test DB, rollback tests, repository tests

---

## 📚 Complete Documentation

**Detailed implementations:**
- [Connection Management](/docs/database/connection-management.md) - Pool setup, health checks, monitoring
- [Schema Design](/docs/database/schema-design.md) - Table structure, indexing strategies
- [Migration Patterns](/docs/database/migration-patterns.md) - Safe migrations, zero-downtime
- [Repository Patterns](/docs/database/repository-patterns.md) - Data access layer, transactions
- [Testing Patterns](/docs/database/testing-patterns.md) - Test setup, fixtures, mocking

**Related patterns:**
- [API Essentials](./api-essentials.md) - Database integration in REST APIs
- [Auth Essentials](./auth-essentials.md) - User management, sessions
