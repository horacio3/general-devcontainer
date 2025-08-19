# Database Connection Management

Comprehensive guide for database connection pooling, configuration, and monitoring across different database technologies.

## Connection Pool Configuration

### Node.js/TypeScript (PostgreSQL)
```typescript
import { Pool } from 'pg';

const createDbPool = () => {
  return new Pool({
    host: process.env.DB_HOST,
    port: parseInt(process.env.DB_PORT || '5432'),
    database: process.env.DB_NAME,
    user: process.env.DB_USER,
    password: process.env.DB_PASS,
    
    // Pool configuration
    min: parseInt(process.env.DB_POOL_MIN || '2'),
    max: parseInt(process.env.DB_POOL_MAX || '10'),
    idleTimeoutMillis: 30000,
    connectionTimeoutMillis: 2000,
    
    // Error handling
    application_name: process.env.APP_NAME || 'api-service',
  });
};

// Connection with retry logic
const connectWithRetry = async (pool: Pool, maxRetries = 3) => {
  for (let attempt = 1; attempt <= maxRetries; attempt++) {
    try {
      const client = await pool.connect();
      console.log('Database connected successfully');
      return client;
    } catch (error) {
      console.error(`Database connection attempt ${attempt} failed:`, error.message);
      if (attempt === maxRetries) throw error;
      await new Promise(resolve => setTimeout(resolve, 1000 * attempt));
    }
  }
};
```

### Python/SQLAlchemy
```python
from sqlalchemy import create_engine, pool
from sqlalchemy.orm import sessionmaker
import os

def create_db_engine():
    database_url = os.getenv('DATABASE_URL')
    
    return create_engine(
        database_url,
        # Pool configuration
        poolclass=pool.QueuePool,
        pool_size=int(os.getenv('DB_POOL_MIN', '5')),
        max_overflow=int(os.getenv('DB_POOL_MAX_OVERFLOW', '10')),
        pool_pre_ping=True,
        pool_recycle=3600,
        
        # Performance settings
        echo=os.getenv('DB_ECHO', 'false').lower() == 'true',
        future=True
    )

# Session management
engine = create_db_engine()
SessionLocal = sessionmaker(bind=engine, expire_on_commit=False)

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
```

## Health Check Implementation

```typescript
class DatabaseHealthCheck {
  constructor(private pool: Pool) {}
  
  async check(): Promise<{ healthy: boolean; details: any }> {
    const start = Date.now();
    
    try {
      // Test basic connectivity
      const client = await this.pool.connect();
      
      try {
        // Test query execution
        await client.query('SELECT 1');
        
        // Get pool stats
        const poolStats = {
          totalConnections: this.pool.totalCount,
          idleConnections: this.pool.idleCount,
          waitingClients: this.pool.waitingCount
        };
        
        const responseTime = Date.now() - start;
        
        return {
          healthy: true,
          details: {
            responseTime,
            pool: poolStats,
            timestamp: new Date().toISOString()
          }
        };
      } finally {
        client.release();
      }
    } catch (error) {
      return {
        healthy: false,
        details: {
          error: error.message,
          responseTime: Date.now() - start,
          timestamp: new Date().toISOString()
        }
      };
    }
  }
}
```

## Pool Monitoring

```typescript
class PoolMonitor {
  private metrics = {
    activeConnections: 0,
    waitingClients: 0,
    totalQueries: 0,
    slowQueries: 0,
    errors: 0
  };
  
  constructor(private pool: Pool) {
    this.setupMonitoring();
  }
  
  private setupMonitoring() {
    // Monitor pool events
    this.pool.on('connect', () => {
      console.log('New client connected');
    });
    
    this.pool.on('remove', () => {
      console.log('Client removed from pool');
    });
    
    this.pool.on('error', (error) => {
      this.metrics.errors++;
      console.error('Pool error:', error);
    });
    
    // Periodic metrics logging
    setInterval(() => {
      this.logMetrics();
    }, 30000); // Every 30 seconds
  }
  
  private logMetrics() {
    const poolStats = {
      total: this.pool.totalCount,
      idle: this.pool.idleCount,
      waiting: this.pool.waitingCount,
      ...this.metrics
    };
    
    console.log('Pool metrics:', poolStats);
  }
  
  async executeQuery(text: string, params?: any[]) {
    const start = Date.now();
    
    try {
      const result = await this.pool.query(text, params);
      const duration = Date.now() - start;
      
      this.metrics.totalQueries++;
      
      if (duration > 1000) { // Slow query threshold
        this.metrics.slowQueries++;
        console.warn('Slow query detected:', { text, duration });
      }
      
      return result;
    } catch (error) {
      this.metrics.errors++;
      throw error;
    }
  }
}
```

## Environment Configuration

```bash
# Database Connection
DATABASE_URL=postgresql://user:pass@localhost:5432/dbname
DB_HOST=localhost
DB_PORT=5432
DB_NAME=myapp
DB_USER=dbuser
DB_PASS=dbpass
DB_SSL=require

# Connection Pool Settings
DB_POOL_MIN=2
DB_POOL_MAX=10
DB_POOL_TIMEOUT=30000
DB_POOL_IDLE_TIMEOUT=10000

# Performance Settings
DB_QUERY_TIMEOUT=30000
DB_STATEMENT_TIMEOUT=60000
DB_SLOW_QUERY_THRESHOLD=1000
DB_LOG_QUERIES=false

# Migration Settings
DB_MIGRATE_ON_START=false
DB_MIGRATION_TABLE=migrations
DB_MIGRATION_LOCK_TABLE=migration_lock
```