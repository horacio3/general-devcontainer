# Database Migration Management - Quick Hits

Essential migration patterns for safe, version-controlled database schema changes. **For detailed procedures and complex examples, see [Migration Procedures Documentation](/docs/database/migration-procedures.md).**

## Core Safety Rules

### Migration Principles
- **Idempotent**: Safe to run multiple times
- **Atomic**: Single logical change per migration
- **Backward Compatible**: Don't break running applications
- **Rollback Ready**: Always have tested rollback scripts

### Critical Safety Checks
- Always backup before migrations
- Test on production copy first
- Never drop columns directly (use multi-step approach)
- Use `IF EXISTS` and `IF NOT EXISTS` for safety

## File Structure & Naming

```
migrations/
├── sql/
│   ├── V001__create_users_table.sql
│   ├── V002__add_email_index.sql
│   └── R__refresh_user_stats_view.sql
├── rollback/
│   ├── V001__create_users_table.rollback.sql
│   └── V002__add_email_index.rollback.sql
└── nosql/
    ├── M001_create_user_collection.js
    └── M002_add_user_indexes.js
```

### Naming Conventions
- **V001__description.sql**: Versioned schema migrations
- **R__description.sql**: Repeatable migrations (views, functions)
- **V001__description.rollback.sql**: Rollback scripts
- **Use underscores**: Separate words in descriptions

## Safe SQL Patterns

### Always Safe Operations
```sql
-- Creating new tables
CREATE TABLE IF NOT EXISTS users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_users_email (email)
);

-- Adding nullable columns with defaults
ALTER TABLE users 
ADD COLUMN status ENUM('active', 'inactive') DEFAULT 'active';

-- Creating indexes (use CONCURRENTLY for large tables)
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_users_status 
ON users (status, created_at);
```

### Risky Operations (Multi-Step Required)
```sql
-- NEVER: Direct column rename/drop
-- ALTER TABLE users CHANGE COLUMN name full_name VARCHAR(255);

-- SAFE: Multi-step approach
-- Step 1: Add new column
ALTER TABLE users ADD COLUMN full_name VARCHAR(255);
-- Step 2: Update in application/data migration
-- Step 3: Drop old column in later migration (after app deployment)
```

## NoSQL Migration Patterns

### MongoDB Safe Patterns
```javascript
// Create collection with validation
db.createCollection('users', {
  validator: {
    $jsonSchema: {
      required: ['email', 'name'],
      properties: {
        email: { bsonType: 'string', pattern: '^.+@.+\\..+$' },
        name: { bsonType: 'string', minLength: 1 }
      }
    }
  }
});

// Add indexes
db.users.createIndex({ email: 1 }, { unique: true });

// Schema evolution (add fields to existing documents)
db.users.updateMany(
  { version: { $exists: false } },
  { $set: { version: '2.0', preferences: {} } }
);
```

## Zero-Downtime Deployment

### Safe Deployment Steps
1. **Deploy compatible code** (handles both old/new schema)
2. **Run migrations** (schema changes)
3. **Deploy new code** (uses new schema)
4. **Cleanup** (remove old schema in later migration)

### Production Checklist
- [ ] Database backup completed
- [ ] Migration tested on staging/copy
- [ ] Rollback script tested
- [ ] Monitoring alerts configured
- [ ] Maintenance window scheduled
- [ ] Performance impact assessed

## Common Tools & Commands

### Framework Commands
```bash
# Flyway
flyway migrate
flyway info
flyway undo

# Prisma
npx prisma migrate dev --name "add_user_status"
npx prisma migrate deploy

# Sequelize
npx sequelize migration:generate --name add-user-status
npx sequelize db:migrate
```

### Migration Metadata Table
```sql
CREATE TABLE schema_migrations (
    version VARCHAR(50) PRIMARY KEY,
    description TEXT NOT NULL,
    checksum VARCHAR(64) NOT NULL,
    applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    applied_by VARCHAR(255) NOT NULL,
    INDEX idx_migrations_applied_at (applied_at)
);
```

## Quick Templates

### Basic Migration Template
```sql
-- V001__create_table_name.sql
-- Description: Brief description
-- Author: developer@company.com

CREATE TABLE IF NOT EXISTS table_name (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_table_name_name (name)
);
```

### Rollback Template
```sql
-- V001__create_table_name.rollback.sql
-- Rollback: Remove table_name table

DROP TABLE IF EXISTS table_name;
```

---

**Essential Rules:**
- Test migrations on copies first
- Always have rollback scripts
- Use multi-step approach for breaking changes
- Monitor performance during migrations

**For comprehensive examples:** [Migration Procedures](/docs/database/migration-procedures.md)

**Next Review:** 2025-11-17 | **Lines:** 140/200