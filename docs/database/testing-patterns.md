# Database Testing Patterns

Comprehensive guide for database testing strategies, test data management, and test automation patterns.

## Test Database Setup

### Node.js/TypeScript Test Setup
```typescript
import { Pool } from 'pg';
import { readFileSync } from 'fs';
import { join } from 'path';

class TestDatabase {
  private pool: Pool;
  
  constructor() {
    this.pool = new Pool({
      connectionString: process.env.TEST_DATABASE_URL,
      max: 1 // Single connection for tests
    });
  }
  
  async setup(): Promise<void> {
    // Run migrations
    const schema = readFileSync(join(__dirname, 'test-schema.sql'), 'utf8');
    await this.pool.query(schema);
  }
  
  async cleanup(): Promise<void> {
    // Clean all tables
    const result = await this.pool.query(`
      SELECT tablename FROM pg_tables 
      WHERE schemaname = 'public' 
      AND tablename != 'migrations'
    `);
    
    for (const row of result.rows) {
      await this.pool.query(`TRUNCATE ${row.tablename} CASCADE`);
    }
  }
  
  async seed(table: string, data: any[]): Promise<void> {
    if (data.length === 0) return;
    
    const columns = Object.keys(data[0]);
    const placeholders = data.map((_, i) => 
      `(${columns.map((_, j) => `$${i * columns.length + j + 1}`).join(', ')})`
    ).join(', ');
    
    const values = data.flatMap(record => columns.map(col => record[col]));
    
    await this.pool.query(
      `INSERT INTO ${table} (${columns.join(', ')}) VALUES ${placeholders}`,
      values
    );
  }
  
  async close(): Promise<void> {
    await this.pool.end();
  }
  
  getPool(): Pool {
    return this.pool;
  }
}

// Usage in tests
describe('UserRepository', () => {
  let testDb: TestDatabase;
  let userRepo: UserRepository;
  
  beforeAll(async () => {
    testDb = new TestDatabase();
    await testDb.setup();
    userRepo = new UserRepository(testDb.getPool());
  });
  
  afterAll(async () => {
    await testDb.close();
  });
  
  beforeEach(async () => {
    await testDb.cleanup();
    
    // Seed test data
    await testDb.seed('users', [
      { id: '1', name: 'John Doe', email: 'john@example.com' },
      { id: '2', name: 'Jane Smith', email: 'jane@example.com' }
    ]);
  });
  
  it('should find user by id', async () => {
    const user = await userRepo.findById('1');
    
    expect(user).toMatchObject({
      id: '1',
      name: 'John Doe',
      email: 'john@example.com'
    });
  });
});
```

## Test Data Factories

### Factory Pattern for Test Data
```typescript
interface UserData {
  id?: string;
  name?: string;
  email?: string;
  status?: string;
  created_at?: Date;
}

class UserFactory {
  private static counter = 0;
  
  static create(overrides: UserData = {}): UserData {
    this.counter++;
    
    return {
      id: `user-${this.counter}`,
      name: `Test User ${this.counter}`,
      email: `user${this.counter}@example.com`,
      status: 'active',
      created_at: new Date(),
      ...overrides
    };
  }
  
  static createMany(count: number, overrides: UserData = {}): UserData[] {
    return Array.from({ length: count }, () => this.create(overrides));
  }
  
  static createWithStatus(status: string): UserData {
    return this.create({ status });
  }
}

// Usage in tests
describe('User Status Tests', () => {
  it('should handle different user statuses', async () => {
    const activeUser = UserFactory.createWithStatus('active');
    const inactiveUser = UserFactory.createWithStatus('inactive');
    
    await testDb.seed('users', [activeUser, inactiveUser]);
    
    const activeUsers = await userRepo.findByStatus('active');
    expect(activeUsers).toHaveLength(1);
    expect(activeUsers[0].status).toBe('active');
  });
});
```

### Builder Pattern for Complex Objects
```typescript
class UserBuilder {
  private data: Partial<UserData> = {};
  
  withName(name: string): this {
    this.data.name = name;
    return this;
  }
  
  withEmail(email: string): this {
    this.data.email = email;
    return this;
  }
  
  withStatus(status: string): this {
    this.data.status = status;
    return this;
  }
  
  inactive(): this {
    this.data.status = 'inactive';
    this.data.deleted_at = new Date();
    return this;
  }
  
  createdAt(date: Date): this {
    this.data.created_at = date;
    return this;
  }
  
  build(): UserData {
    return {
      id: this.data.id || `user-${Math.random()}`,
      name: this.data.name || 'Test User',
      email: this.data.email || 'test@example.com',
      status: this.data.status || 'active',
      created_at: this.data.created_at || new Date(),
      ...this.data
    };
  }
}

// Usage
const user = new UserBuilder()
  .withName('John Doe')
  .withEmail('john@example.com')
  .inactive()
  .build();
```

## Transaction Testing

### Testing Rollback Scenarios
```typescript
describe('Transaction Tests', () => {
  it('should rollback on error', async () => {
    const transaction = new DatabaseTransaction(testDb.getPool());
    
    try {
      await transaction.begin();
      
      // This should succeed
      await transaction.query('INSERT INTO users (name, email) VALUES ($1, $2)', 
        ['John', 'john@example.com']);
      
      // This should fail (duplicate email)
      await transaction.query('INSERT INTO users (name, email) VALUES ($1, $2)', 
        ['Jane', 'john@example.com']);
      
      await transaction.commit();
      fail('Should have thrown an error');
    } catch (error) {
      await transaction.rollback();
    }
    
    // Verify rollback - no users should exist
    const users = await userRepo.findAll();
    expect(users).toHaveLength(0);
  });
  
  it('should commit successful transaction', async () => {
    const transaction = new DatabaseTransaction(testDb.getPool());
    
    await transaction.begin();
    
    await transaction.query('INSERT INTO users (name, email) VALUES ($1, $2)', 
      ['John', 'john@example.com']);
    await transaction.query('INSERT INTO users (name, email) VALUES ($1, $2)', 
      ['Jane', 'jane@example.com']);
    
    await transaction.commit();
    
    // Verify commit - both users should exist
    const users = await userRepo.findAll();
    expect(users).toHaveLength(2);
  });
});
```

## Integration Testing

### API Integration Tests
```typescript
import request from 'supertest';
import { app } from '../src/app';

describe('User API Integration', () => {
  beforeEach(async () => {
    await testDb.cleanup();
  });
  
  describe('POST /users', () => {
    it('should create a new user', async () => {
      const userData = {
        name: 'John Doe',
        email: 'john@example.com'
      };
      
      const response = await request(app)
        .post('/users')
        .send(userData)
        .expect(201);
      
      expect(response.body).toMatchObject(userData);
      expect(response.body.id).toBeDefined();
      
      // Verify in database
      const user = await userRepo.findById(response.body.id);
      expect(user).toMatchObject(userData);
    });
    
    it('should return 400 for duplicate email', async () => {
      await testDb.seed('users', [
        UserFactory.create({ email: 'john@example.com' })
      ]);
      
      const userData = {
        name: 'John Doe',
        email: 'john@example.com'
      };
      
      await request(app)
        .post('/users')
        .send(userData)
        .expect(400);
    });
  });
  
  describe('GET /users/:id', () => {
    it('should return user by id', async () => {
      const user = UserFactory.create();
      await testDb.seed('users', [user]);
      
      const response = await request(app)
        .get(`/users/${user.id}`)
        .expect(200);
      
      expect(response.body).toMatchObject(user);
    });
    
    it('should return 404 for non-existent user', async () => {
      await request(app)
        .get('/users/non-existent-id')
        .expect(404);
    });
  });
});
```

## Performance Testing

### Database Performance Tests
```typescript
describe('Database Performance', () => {
  it('should handle bulk inserts efficiently', async () => {
    const users = UserFactory.createMany(1000);
    const startTime = Date.now();
    
    await testDb.seed('users', users);
    
    const duration = Date.now() - startTime;
    expect(duration).toBeLessThan(1000); // Should complete within 1 second
    
    // Verify all users were inserted
    const count = await testDb.getPool().query('SELECT COUNT(*) FROM users');
    expect(parseInt(count.rows[0].count)).toBe(1000);
  });
  
  it('should query efficiently with proper indexes', async () => {
    // Seed with many users
    const users = UserFactory.createMany(10000);
    await testDb.seed('users', users);
    
    const startTime = Date.now();
    
    // Query by indexed column (email)
    await userRepo.findByEmail('user5000@example.com');
    
    const duration = Date.now() - startTime;
    expect(duration).toBeLessThan(100); // Should be very fast with index
  });
});
```

## Snapshot Testing

### Database State Snapshots
```typescript
class DatabaseSnapshot {
  private snapshot: Map<string, any[]> = new Map();
  
  async capture(pool: Pool, tables: string[]): Promise<void> {
    for (const table of tables) {
      const result = await pool.query(`SELECT * FROM ${table} ORDER BY id`);
      this.snapshot.set(table, result.rows);
    }
  }
  
  async compare(pool: Pool, tables: string[]): Promise<{ table: string; differences: any[] }[]> {
    const differences: { table: string; differences: any[] }[] = [];
    
    for (const table of tables) {
      const current = await pool.query(`SELECT * FROM ${table} ORDER BY id`);
      const original = this.snapshot.get(table) || [];
      
      if (JSON.stringify(current.rows) !== JSON.stringify(original)) {
        differences.push({
          table,
          differences: {
            original: original.length,
            current: current.rows.length,
            added: current.rows.length - original.length
          }
        });
      }
    }
    
    return differences;
  }
}

// Usage
describe('Migration Tests', () => {
  it('should only affect intended tables', async () => {
    const snapshot = new DatabaseSnapshot();
    
    // Capture state before migration
    await snapshot.capture(testDb.getPool(), ['users', 'posts', 'comments']);
    
    // Run migration that should only affect users table
    await runMigration('002_add_user_preferences');
    
    // Check changes
    const differences = await snapshot.compare(testDb.getPool(), ['posts', 'comments']);
    
    // These tables should be unchanged
    expect(differences).toHaveLength(0);
  });
});
```

## Mocking and Stubbing

### Database Mock for Unit Tests
```typescript
interface MockDatabase {
  query: jest.MockedFunction<(text: string, params?: any[]) => Promise<{ rows: any[] }>>;
}

class MockUserRepository extends UserRepository {
  constructor(private mockDb: MockDatabase) {
    super(mockDb as any);
  }
}

describe('UserRepository Unit Tests', () => {
  let mockDb: MockDatabase;
  let userRepo: MockUserRepository;
  
  beforeEach(() => {
    mockDb = {
      query: jest.fn()
    };
    userRepo = new MockUserRepository(mockDb);
  });
  
  it('should call database with correct parameters', async () => {
    const mockUser = { id: '1', name: 'John', email: 'john@example.com' };
    mockDb.query.mockResolvedValue({ rows: [mockUser] });
    
    const result = await userRepo.findById('1');
    
    expect(mockDb.query).toHaveBeenCalledWith(
      'SELECT * FROM users WHERE id = $1 AND deleted_at IS NULL',
      ['1']
    );
    expect(result).toEqual(mockUser);
  });
  
  it('should handle database errors gracefully', async () => {
    mockDb.query.mockRejectedValue(new Error('Connection failed'));
    
    await expect(userRepo.findById('1')).rejects.toThrow('Connection failed');
  });
});
```

## Test Configuration

### Test Environment Setup
```typescript
// test/setup.ts
import { config } from 'dotenv';
import { join } from 'path';

// Load test environment variables
config({ path: join(__dirname, '.env.test') });

// Global test setup
beforeAll(async () => {
  // Ensure test database exists
  if (!process.env.TEST_DATABASE_URL) {
    throw new Error('TEST_DATABASE_URL must be set');
  }
});

// jest.config.js
module.exports = {
  testEnvironment: 'node',
  setupFilesAfterEnv: ['<rootDir>/test/setup.ts'],
  testMatch: ['**/__tests__/**/*.test.ts'],
  collectCoverageFrom: [
    'src/**/*.ts',
    '!src/**/*.d.ts',
    '!src/migrations/**',
  ],
  coverageThreshold: {
    global: {
      branches: 80,
      functions: 80,
      lines: 80,
      statements: 80,
    },
  },
};
```

### Docker Test Database
```yaml
# docker-compose.test.yml
version: '3.8'
services:
  test-db:
    image: postgres:15
    environment:
      POSTGRES_DB: testdb
      POSTGRES_USER: testuser
      POSTGRES_PASSWORD: testpass
    ports:
      - "5433:5432"
    tmpfs:
      - /var/lib/postgresql/data  # In-memory for faster tests
```

```bash
# Test script
#!/bin/bash
set -e

# Start test database
docker-compose -f docker-compose.test.yml up -d test-db

# Wait for database to be ready
until docker-compose -f docker-compose.test.yml exec test-db pg_isready -U testuser; do
  echo "Waiting for test database..."
  sleep 1
done

# Run tests
export TEST_DATABASE_URL="postgresql://testuser:testpass@localhost:5433/testdb"
npm test

# Cleanup
docker-compose -f docker-compose.test.yml down
```