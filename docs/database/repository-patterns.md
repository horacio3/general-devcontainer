# Repository & Query Patterns

Implementation patterns for data access layer, repository pattern, transaction management, and query builders.

## Repository Pattern Implementation

### Generic Repository Interface
```typescript
interface IRepository<T, ID> {
  findById(id: ID): Promise<T | null>;
  findAll(filters?: any): Promise<T[]>;
  create(data: Partial<T>): Promise<T>;
  update(id: ID, data: Partial<T>): Promise<T | null>;
  delete(id: ID): Promise<boolean>;
}

// Implementation Example
class UserRepository implements IRepository<User, string> {
  constructor(private db: Pool) {}
  
  async findById(id: string): Promise<User | null> {
    const result = await this.db.query(
      'SELECT * FROM users WHERE id = $1 AND deleted_at IS NULL',
      [id]
    );
    return result.rows[0] || null;
  }
  
  async findAll(filters: { limit?: number; offset?: number } = {}): Promise<User[]> {
    const { limit = 20, offset = 0 } = filters;
    
    const result = await this.db.query(`
      SELECT * FROM users 
      WHERE deleted_at IS NULL 
      ORDER BY created_at DESC 
      LIMIT $1 OFFSET $2
    `, [limit, offset]);
    
    return result.rows;
  }
  
  async create(userData: Partial<User>): Promise<User> {
    const { name, email } = userData;
    
    const result = await this.db.query(`
      INSERT INTO users (name, email) 
      VALUES ($1, $2) 
      RETURNING *
    `, [name, email]);
    
    return result.rows[0];
  }
  
  async update(id: string, userData: Partial<User>): Promise<User | null> {
    const fields = Object.keys(userData);
    const values = Object.values(userData);
    
    if (fields.length === 0) return this.findById(id);
    
    const setClause = fields.map((field, index) => 
      `${field} = $${index + 2}`
    ).join(', ');
    
    const result = await this.db.query(`
      UPDATE users 
      SET ${setClause}, updated_at = NOW() 
      WHERE id = $1 AND deleted_at IS NULL 
      RETURNING *
    `, [id, ...values]);
    
    return result.rows[0] || null;
  }
  
  async delete(id: string): Promise<boolean> {
    // Soft delete
    const result = await this.db.query(`
      UPDATE users 
      SET deleted_at = NOW() 
      WHERE id = $1 AND deleted_at IS NULL
    `, [id]);
    
    return result.rowCount > 0;
  }
}
```

## Transaction Management

### Transaction Wrapper
```typescript
class DatabaseTransaction {
  private client: PoolClient | null = null;
  private committed = false;
  private rolledBack = false;
  
  constructor(private pool: Pool) {}
  
  async begin(): Promise<void> {
    this.client = await this.pool.connect();
    await this.client.query('BEGIN');
  }
  
  async query(text: string, params?: any[]): Promise<QueryResult> {
    if (!this.client) throw new Error('Transaction not started');
    return this.client.query(text, params);
  }
  
  async commit(): Promise<void> {
    if (!this.client) throw new Error('Transaction not started');
    if (this.rolledBack) throw new Error('Transaction already rolled back');
    
    try {
      await this.client.query('COMMIT');
      this.committed = true;
    } finally {
      this.client.release();
    }
  }
  
  async rollback(): Promise<void> {
    if (!this.client) throw new Error('Transaction not started');
    if (this.committed) throw new Error('Transaction already committed');
    
    try {
      await this.client.query('ROLLBACK');
      this.rolledBack = true;
    } finally {
      this.client.release();
    }
  }
}

// Usage with Service Layer
class UserService {
  constructor(
    private userRepo: UserRepository,
    private auditRepo: AuditRepository,
    private db: Pool
  ) {}
  
  async createUserWithAudit(userData: CreateUserData): Promise<User> {
    const transaction = new DatabaseTransaction(this.db);
    
    try {
      await transaction.begin();
      
      // Create user
      const user = await this.userRepo.create(userData, transaction);
      
      // Create audit log
      await this.auditRepo.create({
        entityType: 'user',
        entityId: user.id,
        action: 'create',
        userId: userData.createdBy
      }, transaction);
      
      await transaction.commit();
      return user;
    } catch (error) {
      await transaction.rollback();
      throw error;
    }
  }
}
```

## Query Builder Pattern

### Simple Query Builder
```typescript
class QueryBuilder {
  private query = {
    select: ['*'],
    from: '',
    where: [] as string[],
    orderBy: [] as string[],
    limit: null as number | null,
    offset: null as number | null
  };
  
  private params: any[] = [];
  
  select(fields: string | string[]): this {
    this.query.select = Array.isArray(fields) ? fields : [fields];
    return this;
  }
  
  from(table: string): this {
    this.query.from = table;
    return this;
  }
  
  where(condition: string, value?: any): this {
    if (value !== undefined) {
      this.params.push(value);
      this.query.where.push(`${condition} $${this.params.length}`);
    } else {
      this.query.where.push(condition);
    }
    return this;
  }
  
  orderBy(field: string, direction: 'ASC' | 'DESC' = 'ASC'): this {
    this.query.orderBy.push(`${field} ${direction}`);
    return this;
  }
  
  limit(count: number): this {
    this.query.limit = count;
    return this;
  }
  
  offset(count: number): this {
    this.query.offset = count;
    return this;
  }
  
  build(): { text: string; values: any[] } {
    let sql = `SELECT ${this.query.select.join(', ')} FROM ${this.query.from}`;
    
    if (this.query.where.length > 0) {
      sql += ` WHERE ${this.query.where.join(' AND ')}`;
    }
    
    if (this.query.orderBy.length > 0) {
      sql += ` ORDER BY ${this.query.orderBy.join(', ')}`;
    }
    
    if (this.query.limit) {
      this.params.push(this.query.limit);
      sql += ` LIMIT $${this.params.length}`;
    }
    
    if (this.query.offset) {
      this.params.push(this.query.offset);
      sql += ` OFFSET $${this.params.length}`;
    }
    
    return { text: sql, values: this.params };
  }
}

// Usage
const getUsersQuery = new QueryBuilder()
  .select(['id', 'name', 'email'])
  .from('users')
  .where('deleted_at IS NULL')
  .where('created_at >', '2024-01-01')
  .orderBy('created_at', 'DESC')
  .limit(20)
  .offset(0)
  .build();
```

## Batch Operations

### Batch Insert/Update Operations
```typescript
class BatchOperations {
  constructor(private pool: Pool) {}
  
  async batchInsert(table: string, records: any[], batchSize = 100): Promise<void> {
    if (records.length === 0) return;
    
    const columns = Object.keys(records[0]);
    const placeholders = columns.map((_, i) => `$${i + 1}`).join(', ');
    
    for (let i = 0; i < records.length; i += batchSize) {
      const batch = records.slice(i, i + batchSize);
      const values: any[] = [];
      const valueStrings: string[] = [];
      
      batch.forEach((record, index) => {
        const recordValues = columns.map(col => record[col]);
        values.push(...recordValues);
        
        const offset = index * columns.length;
        const recordPlaceholders = columns.map((_, i) => 
          `$${offset + i + 1}`
        ).join(', ');
        valueStrings.push(`(${recordPlaceholders})`);
      });
      
      const query = `
        INSERT INTO ${table} (${columns.join(', ')}) 
        VALUES ${valueStrings.join(', ')}
      `;
      
      await this.pool.query(query, values);
    }
  }
  
  async batchUpdate(table: string, updates: Array<{ id: any; data: any }>): Promise<void> {
    if (updates.length === 0) return;
    
    const transaction = await this.pool.connect();
    
    try {
      await transaction.query('BEGIN');
      
      for (const { id, data } of updates) {
        const fields = Object.keys(data);
        const values = Object.values(data);
        
        const setClause = fields.map((field, index) => 
          `${field} = $${index + 2}`
        ).join(', ');
        
        await transaction.query(
          `UPDATE ${table} SET ${setClause} WHERE id = $1`,
          [id, ...values]
        );
      }
      
      await transaction.query('COMMIT');
    } catch (error) {
      await transaction.query('ROLLBACK');
      throw error;
    } finally {
      transaction.release();
    }
  }
}
```

## Advanced Repository Patterns

### Specification Pattern
```typescript
interface Specification<T> {
  toSql(): { where: string; params: any[] };
}

class UserByEmailSpec implements Specification<User> {
  constructor(private email: string) {}
  
  toSql() {
    return {
      where: 'email = $1',
      params: [this.email]
    };
  }
}

class ActiveUsersSpec implements Specification<User> {
  toSql() {
    return {
      where: 'deleted_at IS NULL AND status = $1',
      params: ['active']
    };
  }
}

class CompositeSpec<T> implements Specification<T> {
  constructor(
    private specs: Specification<T>[],
    private operator: 'AND' | 'OR' = 'AND'
  ) {}
  
  toSql() {
    const conditions: string[] = [];
    const allParams: any[] = [];
    let paramOffset = 0;
    
    for (const spec of this.specs) {
      const { where, params } = spec.toSql();
      
      // Adjust parameter numbers
      const adjustedWhere = where.replace(/\$(\d+)/g, (match, num) => 
        `$${paramOffset + parseInt(num)}`
      );
      
      conditions.push(`(${adjustedWhere})`);
      allParams.push(...params);
      paramOffset += params.length;
    }
    
    return {
      where: conditions.join(` ${this.operator} `),
      params: allParams
    };
  }
}

// Enhanced Repository with Specifications
class EnhancedUserRepository {
  constructor(private db: Pool) {}
  
  async findBySpec(spec: Specification<User>): Promise<User[]> {
    const { where, params } = spec.toSql();
    
    const result = await this.db.query(
      `SELECT * FROM users WHERE ${where}`,
      params
    );
    
    return result.rows;
  }
}

// Usage
const emailSpec = new UserByEmailSpec('john@example.com');
const activeSpec = new ActiveUsersSpec();
const combinedSpec = new CompositeSpec([emailSpec, activeSpec], 'AND');

const users = await userRepo.findBySpec(combinedSpec);
```

## Caching Integration

### Repository with Redis Caching
```typescript
import Redis from 'ioredis';

class CachedUserRepository {
  constructor(
    private db: Pool,
    private redis: Redis,
    private ttl: number = 3600 // 1 hour
  ) {}
  
  private getCacheKey(id: string): string {
    return `user:${id}`;
  }
  
  async findById(id: string): Promise<User | null> {
    const cacheKey = this.getCacheKey(id);
    
    // Try cache first
    const cached = await this.redis.get(cacheKey);
    if (cached) {
      return JSON.parse(cached);
    }
    
    // Fallback to database
    const result = await this.db.query(
      'SELECT * FROM users WHERE id = $1 AND deleted_at IS NULL',
      [id]
    );
    
    const user = result.rows[0] || null;
    
    // Cache the result
    if (user) {
      await this.redis.setex(cacheKey, this.ttl, JSON.stringify(user));
    }
    
    return user;
  }
  
  async update(id: string, userData: Partial<User>): Promise<User | null> {
    const user = await this.updateInDb(id, userData);
    
    // Invalidate cache
    const cacheKey = this.getCacheKey(id);
    await this.redis.del(cacheKey);
    
    // Optionally update cache with new data
    if (user) {
      await this.redis.setex(cacheKey, this.ttl, JSON.stringify(user));
    }
    
    return user;
  }
  
  private async updateInDb(id: string, userData: Partial<User>): Promise<User | null> {
    // Implementation similar to previous examples
    // ...
  }
}
```