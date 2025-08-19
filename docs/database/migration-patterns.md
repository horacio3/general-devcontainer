# Database Migration Patterns

Comprehensive guide for database migrations, schema evolution, and data transformation strategies.

## Migration Templates

### Node.js/Knex Migration
```typescript
export async function up(knex: Knex): Promise<void> {
  // Forward migration
  await knex.schema.createTable('users', (table) => {
    table.uuid('id').primary().defaultTo(knex.raw('gen_random_uuid()'));
    table.string('email', 255).unique().notNullable();
    table.string('name', 255).notNullable();
    table.jsonb('metadata').defaultTo('{}');
    table.timestamptz('created_at').defaultTo(knex.fn.now());
    table.timestamptz('updated_at').defaultTo(knex.fn.now());
    table.timestamptz('deleted_at').nullable();
    
    // Indexes
    table.index(['email']);
    table.index(['created_at']);
    table.index(['deleted_at']);
  });
  
  // Create trigger for updated_at
  await knex.raw(`
    CREATE OR REPLACE FUNCTION update_updated_at_column()
    RETURNS TRIGGER AS $$
    BEGIN
        NEW.updated_at = NOW();
        RETURN NEW;
    END;
    $$ language 'plpgsql';
    
    CREATE TRIGGER update_users_updated_at
        BEFORE UPDATE ON users
        FOR EACH ROW
        EXECUTE FUNCTION update_updated_at_column();
  `);
}

export async function down(knex: Knex): Promise<void> {
  // Rollback migration
  await knex.raw('DROP TRIGGER IF EXISTS update_users_updated_at ON users');
  await knex.raw('DROP FUNCTION IF EXISTS update_updated_at_column()');
  await knex.schema.dropTableIfExists('users');
}
```

### Python/Alembic Migration
```python
"""Add users table

Revision ID: 001_create_users
Revises: 
Create Date: 2024-08-17 10:30:00.000000
"""
from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

# revision identifiers
revision = '001_create_users'
down_revision = None
branch_labels = None
depends_on = None

def upgrade() -> None:
    # Create users table
    op.create_table('users',
        sa.Column('id', postgresql.UUID(as_uuid=True), primary_key=True, server_default=sa.text('gen_random_uuid()')),
        sa.Column('email', sa.String(255), nullable=False),
        sa.Column('name', sa.String(255), nullable=False),
        sa.Column('metadata', postgresql.JSONB, server_default='{}'),
        sa.Column('created_at', sa.TIMESTAMPTZ, server_default=sa.text('NOW()')),
        sa.Column('updated_at', sa.TIMESTAMPTZ, server_default=sa.text('NOW()')),
        sa.Column('deleted_at', sa.TIMESTAMPTZ, nullable=True)
    )
    
    # Create indexes
    op.create_index('idx_users_email', 'users', ['email'], unique=True)
    op.create_index('idx_users_created_at', 'users', ['created_at'])
    op.create_index('idx_users_deleted_at', 'users', ['deleted_at'])
    
    # Create updated_at trigger
    op.execute("""
        CREATE OR REPLACE FUNCTION update_updated_at_column()
        RETURNS TRIGGER AS $$
        BEGIN
            NEW.updated_at = NOW();
            RETURN NEW;
        END;
        $$ language 'plpgsql';
        
        CREATE TRIGGER update_users_updated_at
            BEFORE UPDATE ON users
            FOR EACH ROW
            EXECUTE FUNCTION update_updated_at_column();
    """)

def downgrade() -> None:
    op.execute('DROP TRIGGER IF EXISTS update_users_updated_at ON users')
    op.execute('DROP FUNCTION IF EXISTS update_updated_at_column()')
    op.drop_table('users')
```

## Safe Migration Patterns

### Adding Columns Safely
```sql
-- 1. Add nullable column first
ALTER TABLE users ADD COLUMN phone VARCHAR(20);

-- 2. Populate data (in batches if large table)
UPDATE users SET phone = 'unknown' WHERE phone IS NULL;

-- 3. Add constraint in separate migration
ALTER TABLE users ALTER COLUMN phone SET NOT NULL;
ALTER TABLE users ALTER COLUMN phone SET DEFAULT 'unknown';
```

### Renaming Columns Safely
```sql
-- 1. Add new column
ALTER TABLE users ADD COLUMN full_name VARCHAR(255);

-- 2. Copy data
UPDATE users SET full_name = name;

-- 3. Update application to use both columns
-- 4. Update application to use only new column
-- 5. Drop old column in later migration
ALTER TABLE users DROP COLUMN name;
```

### Changing Data Types
```sql
-- 1. Add new column with target type
ALTER TABLE users ADD COLUMN new_age INTEGER;

-- 2. Migrate data with validation
UPDATE users 
SET new_age = CASE 
    WHEN age::text ~ '^[0-9]+$' THEN age::integer
    ELSE NULL 
END;

-- 3. Drop old column and rename new one
ALTER TABLE users DROP COLUMN age;
ALTER TABLE users RENAME COLUMN new_age TO age;
```

## Zero-Downtime Migrations

### Adding Indexes Concurrently (PostgreSQL)
```sql
-- Create index without blocking writes
CREATE INDEX CONCURRENTLY idx_users_email_concurrent ON users(email);

-- Check if index was created successfully
SELECT schemaname, tablename, indexname, indexdef 
FROM pg_indexes 
WHERE indexname = 'idx_users_email_concurrent';

-- If successful, drop old index
DROP INDEX IF EXISTS idx_users_email_old;
```

### Large Table Modifications
```sql
-- For large tables, use batched updates
DO $$
DECLARE
    batch_size INTEGER := 10000;
    total_updated INTEGER := 0;
    rows_updated INTEGER;
BEGIN
    LOOP
        UPDATE users 
        SET status = 'active' 
        WHERE id IN (
            SELECT id FROM users 
            WHERE status IS NULL 
            ORDER BY id 
            LIMIT batch_size
        );
        
        GET DIAGNOSTICS rows_updated = ROW_COUNT;
        total_updated := total_updated + rows_updated;
        
        RAISE NOTICE 'Updated % rows, total: %', rows_updated, total_updated;
        
        EXIT WHEN rows_updated = 0;
        
        -- Small delay to reduce load
        PERFORM pg_sleep(0.1);
    END LOOP;
END $$;
```

## Data Migration Patterns

### Complex Data Transformation
```sql
-- Migration with data transformation
WITH transformed_data AS (
    SELECT 
        id,
        CASE 
            WHEN old_status = 'A' THEN 'active'
            WHEN old_status = 'I' THEN 'inactive'
            WHEN old_status = 'P' THEN 'pending'
            ELSE 'unknown'
        END as new_status,
        -- Extract JSON data
        (metadata->>'settings')::jsonb as settings,
        -- Clean phone numbers
        regexp_replace(phone, '[^0-9+]', '', 'g') as clean_phone
    FROM users_old
    WHERE migrated_at IS NULL
)
INSERT INTO users (id, status, settings, phone)
SELECT id, new_status, settings, clean_phone
FROM transformed_data;
```

### Cross-Database Migration
```python
# Python script for cross-database migration
import psycopg2
from sqlalchemy import create_engine
import pandas as pd

def migrate_users_batch(source_engine, target_engine, batch_size=1000, offset=0):
    # Read from source
    query = f"""
    SELECT id, name, email, created_at, metadata
    FROM users_legacy 
    ORDER BY id 
    LIMIT {batch_size} OFFSET {offset}
    """
    
    df = pd.read_sql(query, source_engine)
    
    if df.empty:
        return False
    
    # Transform data
    df['full_name'] = df['name']  # Rename column
    df['settings'] = df['metadata'].apply(transform_metadata)
    df = df.drop(['name', 'metadata'], axis=1)
    
    # Insert to target
    df.to_sql('users', target_engine, if_exists='append', index=False)
    
    return len(df) == batch_size

def transform_metadata(metadata_json):
    # Custom transformation logic
    if pd.isna(metadata_json):
        return '{}'
    
    # Convert old format to new format
    old_data = json.loads(metadata_json)
    new_data = {
        'preferences': old_data.get('prefs', {}),
        'settings': old_data.get('config', {})
    }
    return json.dumps(new_data)
```

## Migration Testing

### Validation Queries
```sql
-- Validate data integrity after migration
-- 1. Check row counts
SELECT 
    (SELECT COUNT(*) FROM users_old) as old_count,
    (SELECT COUNT(*) FROM users_new) as new_count;

-- 2. Check for missing data
SELECT old.id 
FROM users_old old
LEFT JOIN users_new new ON old.id = new.id
WHERE new.id IS NULL;

-- 3. Validate transformed data
SELECT 
    old.id,
    old.status as old_status,
    new.status as new_status
FROM users_old old
JOIN users_new new ON old.id = new.id
WHERE old.status != new.status;

-- 4. Check constraints
SELECT table_name, constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE table_name = 'users_new';
```

### Rollback Strategies
```sql
-- Create backup before migration
CREATE TABLE users_backup AS SELECT * FROM users;

-- Rollback procedure
BEGIN;

-- Restore from backup
TRUNCATE users;
INSERT INTO users SELECT * FROM users_backup;

-- Reset sequences if needed
SELECT setval('users_id_seq', (SELECT MAX(id) FROM users));

COMMIT;

-- Clean up backup (after verification)
DROP TABLE users_backup;
```

## Performance Considerations

### Large Table Migration Strategies
```sql
-- 1. Create new table with desired structure
CREATE TABLE users_new (LIKE users INCLUDING ALL);
ALTER TABLE users_new ADD COLUMN new_field VARCHAR(255);

-- 2. Copy data in batches (outside transaction)
INSERT INTO users_new 
SELECT *, 'default_value' as new_field
FROM users 
WHERE id BETWEEN 1 AND 100000;

-- 3. Swap tables atomically
BEGIN;
ALTER TABLE users RENAME TO users_old;
ALTER TABLE users_new RENAME TO users;
COMMIT;

-- 4. Verify and cleanup
-- ... validation queries ...
DROP TABLE users_old;
```

### Monitoring Migration Progress
```sql
-- Create progress tracking table
CREATE TABLE migration_progress (
    migration_id VARCHAR(255) PRIMARY KEY,
    total_rows INTEGER,
    processed_rows INTEGER DEFAULT 0,
    started_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    status VARCHAR(20) DEFAULT 'running'
);

-- Update progress during migration
UPDATE migration_progress 
SET processed_rows = processed_rows + 1000,
    updated_at = NOW()
WHERE migration_id = 'user_transformation_001';
```