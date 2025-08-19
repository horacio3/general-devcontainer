# Database Migration Procedures

Comprehensive migration implementation guides and detailed procedures for complex database schema changes.

## Advanced Migration Patterns

### Complex Schema Changes

#### Multi-Step Column Renaming
```sql
-- Step 1: V010__add_full_name_column.sql
ALTER TABLE users ADD COLUMN full_name VARCHAR(255);

-- Step 2: Data migration script
UPDATE users SET full_name = name WHERE full_name IS NULL;

-- Step 3: V011__make_full_name_not_null.sql
ALTER TABLE users MODIFY COLUMN full_name VARCHAR(255) NOT NULL;

-- Step 4: V012__drop_name_column.sql (after app deployment)
ALTER TABLE users DROP COLUMN name;
```

#### Table Partitioning Migration
```sql
-- V050__partition_orders_table.sql
-- Convert existing table to partitioned table

-- 1. Create new partitioned table
CREATE TABLE orders_partitioned (
    id BIGINT AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    order_date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    status ENUM('pending', 'completed', 'cancelled') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    PRIMARY KEY (id, order_date),
    INDEX idx_orders_user_id (user_id),
    INDEX idx_orders_status (status)
) PARTITION BY RANGE (YEAR(order_date)) (
    PARTITION p2022 VALUES LESS THAN (2023),
    PARTITION p2023 VALUES LESS THAN (2024),
    PARTITION p2024 VALUES LESS THAN (2025),
    PARTITION p_future VALUES LESS THAN MAXVALUE
);

-- 2. Copy data
INSERT INTO orders_partitioned SELECT * FROM orders;

-- 3. Rename tables (in maintenance window)
RENAME TABLE orders TO orders_backup, orders_partitioned TO orders;
```

### Zero-Downtime Migration Strategies

#### Online Schema Change Pattern
```sql
-- Phase 1: Add new column (backward compatible)
ALTER TABLE users ADD COLUMN email_verified BOOLEAN DEFAULT FALSE;

-- Phase 2: Deploy application code that writes to both old and new format
-- Application handles both NULL and boolean values

-- Phase 3: Backfill data
UPDATE users 
SET email_verified = TRUE 
WHERE email_confirmation_token IS NULL 
  AND email_verified IS NULL;

-- Phase 4: Deploy new application code that only uses new column

-- Phase 5: Remove old column (separate migration)
ALTER TABLE users DROP COLUMN email_confirmation_token;
```

#### Blue-Green Database Migration
```bash
# 1. Create database copy
mysqldump production_db | mysql blue_db

# 2. Run migrations on blue database
flyway -url=jdbc:mysql://localhost/blue_db migrate

# 3. Switch application to blue database
# 4. Verify everything works
# 5. Drop green database or keep as backup
```

### Data Migration Patterns

#### Large Table Data Transformation
```sql
-- V100__migrate_user_preferences.sql
-- Transform JSON column to normalized tables

-- Create new preferences table
CREATE TABLE user_preferences (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    preference_key VARCHAR(100) NOT NULL,
    preference_value TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE KEY uk_user_pref (user_id, preference_key),
    FOREIGN KEY fk_user_pref_user (user_id) REFERENCES users(id)
);

-- Migrate data in batches
SET @batch_size = 1000;
SET @offset = 0;

WHILE (SELECT COUNT(*) FROM users WHERE id > @offset AND preferences IS NOT NULL) > 0 DO
    INSERT INTO user_preferences (user_id, preference_key, preference_value)
    SELECT 
        u.id,
        'notifications',
        JSON_EXTRACT(u.preferences, '$.notifications')
    FROM users u
    WHERE u.id > @offset 
      AND u.id <= @offset + @batch_size
      AND u.preferences IS NOT NULL;
      
    SET @offset = @offset + @batch_size;
END WHILE;
```

#### Cross-Database Migration
```python
# migration_script.py
import pymongo
import psycopg2
import json

def migrate_users_to_postgres():
    # Connect to MongoDB
    mongo_client = pymongo.MongoClient('mongodb://localhost:27017/')
    mongo_db = mongo_client['legacy_app']
    users_collection = mongo_db['users']
    
    # Connect to PostgreSQL
    pg_conn = psycopg2.connect(
        host='localhost',
        database='new_app',
        user='postgres',
        password='password'
    )
    pg_cursor = pg_conn.cursor()
    
    # Migrate users in batches
    batch_size = 1000
    skip = 0
    
    while True:
        users = list(users_collection.find().skip(skip).limit(batch_size))
        if not users:
            break
            
        for user in users:
            pg_cursor.execute(
                """
                INSERT INTO users (id, email, name, preferences_json, created_at)
                VALUES (%s, %s, %s, %s, %s)
                ON CONFLICT (id) DO UPDATE SET
                    email = EXCLUDED.email,
                    name = EXCLUDED.name,
                    preferences_json = EXCLUDED.preferences_json
                """,
                (
                    str(user['_id']),
                    user['email'],
                    user['name'],
                    json.dumps(user.get('preferences', {})),
                    user['createdAt']
                )
            )
        
        pg_conn.commit()
        skip += batch_size
        print(f"Migrated {skip} users")
    
    pg_cursor.close()
    pg_conn.close()
    mongo_client.close()
```

### NoSQL Migration Procedures

#### MongoDB Schema Evolution
```javascript
// Complex document restructuring
db.users.find({ version: { $ne: '2.0' } }).forEach(function(doc) {
    // Migrate address from string to object
    if (typeof doc.address === 'string') {
        var addressParts = doc.address.split(', ');
        doc.address = {
            street: addressParts[0] || '',
            city: addressParts[1] || '',
            state: addressParts[2] || '',
            zipCode: addressParts[3] || ''
        };
    }
    
    // Migrate preferences array to object
    if (Array.isArray(doc.preferences)) {
        var prefObj = {};
        doc.preferences.forEach(function(pref) {
            prefObj[pref.key] = pref.value;
        });
        doc.preferences = prefObj;
    }
    
    // Update version
    doc.version = '2.0';
    doc.migratedAt = new Date();
    
    // Save updated document
    db.users.save(doc);
});

// Create new indexes for updated schema
db.users.createIndex({ 'address.city': 1, 'address.state': 1 });
db.users.createIndex({ version: 1 });
```

#### Redis Migration Patterns
```python
# Redis key migration script
import redis
import json

def migrate_user_sessions():
    r = redis.Redis(host='localhost', port=6379, db=0)
    
    # Find all old session keys
    old_pattern = 'session:*'
    old_keys = r.keys(old_pattern)
    
    for old_key in old_keys:
        # Get old session data
        old_data = r.get(old_key)
        if not old_data:
            continue
            
        # Parse and transform data
        session_data = json.loads(old_data)
        user_id = session_data.get('user_id')
        
        if user_id:
            # Create new key format
            new_key = f'user:{user_id}:session'
            
            # Transform data structure
            new_data = {
                'user_id': user_id,
                'created_at': session_data.get('created_at'),
                'last_activity': session_data.get('last_seen'),
                'preferences': session_data.get('user_preferences', {}),
                'metadata': {
                    'ip_address': session_data.get('ip'),
                    'user_agent': session_data.get('user_agent')
                }
            }
            
            # Set with TTL
            r.setex(new_key, 86400, json.dumps(new_data))  # 24 hour TTL
            
            # Delete old key
            r.delete(old_key)
            
        print(f"Migrated {old_key} to {new_key}")
```

### Performance Optimization During Migrations

#### Large Table Index Creation
```sql
-- Create indexes online to avoid blocking
CREATE INDEX CONCURRENTLY idx_orders_user_date ON orders (user_id, order_date);

-- For very large tables, create in parts
-- Step 1: Create partial index for recent data
CREATE INDEX CONCURRENTLY idx_orders_recent 
ON orders (user_id, order_date) 
WHERE order_date >= '2024-01-01';

-- Step 2: Create full index during maintenance window
DROP INDEX IF EXISTS idx_orders_recent;
CREATE INDEX CONCURRENTLY idx_orders_user_date ON orders (user_id, order_date);
```

#### Batch Processing for Large Updates
```sql
-- Update large table in batches
DELIMITER //
CREATE PROCEDURE UpdateUserStatusBatch()
BEGIN
    DECLARE batch_size INT DEFAULT 10000;
    DECLARE rows_affected INT DEFAULT 1;
    
    WHILE rows_affected > 0 DO
        UPDATE users 
        SET status = 'active',
            updated_at = NOW()
        WHERE status IS NULL 
        LIMIT batch_size;
        
        SET rows_affected = ROW_COUNT();
        
        -- Small delay to avoid overwhelming the database
        SELECT SLEEP(0.1);
    END WHILE;
END//
DELIMITER ;

CALL UpdateUserStatusBatch();
DROP PROCEDURE UpdateUserStatusBatch;
```

### Rollback Procedures

#### Complex Rollback Scripts
```sql
-- V050__add_user_roles_table.rollback.sql
-- Rollback for adding user roles feature

-- 1. Remove foreign key constraints
ALTER TABLE user_roles DROP FOREIGN KEY fk_user_roles_user_id;
ALTER TABLE user_roles DROP FOREIGN KEY fk_user_roles_role_id;

-- 2. Drop junction table
DROP TABLE IF EXISTS user_roles;

-- 3. Drop roles table
DROP TABLE IF EXISTS roles;

-- 4. Remove role_id column from users table
ALTER TABLE users DROP COLUMN IF EXISTS primary_role_id;

-- 5. Remove any indexes that were added
DROP INDEX IF EXISTS idx_users_primary_role ON users;
```

#### Data Rollback with Backup
```sql
-- Before running migration, create backup
CREATE TABLE users_backup_v049 AS SELECT * FROM users;

-- If rollback needed:
-- 1. Truncate current table
TRUNCATE TABLE users;

-- 2. Restore from backup
INSERT INTO users SELECT * FROM users_backup_v049;

-- 3. Drop backup table
DROP TABLE users_backup_v049;
```

### Testing Migration Procedures

#### Automated Migration Testing
```python
# test_migrations.py
import unittest
import subprocess
import psycopg2

class TestMigrations(unittest.TestCase):
    def setUp(self):
        # Create test database
        self.conn = psycopg2.connect(
            host='localhost',
            database='test_migrations',
            user='postgres',
            password='password'
        )
        
    def test_migration_050_user_roles(self):
        # Run migration
        result = subprocess.run(
            ['flyway', 'migrate', '-url=jdbc:postgresql://localhost/test_migrations'],
            capture_output=True,
            text=True
        )
        
        self.assertEqual(result.returncode, 0)
        
        # Verify schema changes
        cursor = self.conn.cursor()
        cursor.execute("""
            SELECT table_name FROM information_schema.tables 
            WHERE table_schema = 'public' AND table_name IN ('roles', 'user_roles')
        """)
        
        tables = [row[0] for row in cursor.fetchall()]
        self.assertIn('roles', tables)
        self.assertIn('user_roles', tables)
        
        # Test rollback
        result = subprocess.run(
            ['flyway', 'undo', '-url=jdbc:postgresql://localhost/test_migrations'],
            capture_output=True,
            text=True
        )
        
        self.assertEqual(result.returncode, 0)
        
    def tearDown(self):
        self.conn.close()
```

### Production Deployment Procedures

#### Pre-Migration Checklist
```bash
#!/bin/bash
# pre_migration_checklist.sh

echo "=== Pre-Migration Checklist ==="

# 1. Database backup
echo "Creating database backup..."
mysqldump -u root -p production_db > backup_$(date +%Y%m%d_%H%M%S).sql

# 2. Check disk space
echo "Checking disk space..."
df -h | grep -E '(Filesystem|/var/lib/mysql)'

# 3. Check active connections
echo "Checking active connections..."
mysql -u root -p -e "SHOW PROCESSLIST;"

# 4. Verify migration files
echo "Verifying migration files..."
flyway info

# 5. Test on staging
echo "Running migration on staging..."
flyway -url=jdbc:mysql://staging-db/myapp migrate

echo "Pre-migration checks complete!"
```

#### Post-Migration Verification
```bash
#!/bin/bash
# post_migration_verification.sh

echo "=== Post-Migration Verification ==="

# 1. Check migration status
echo "Checking migration status..."
flyway info

# 2. Verify schema integrity
echo "Verifying schema integrity..."
mysql -u root -p myapp -e "CHECK TABLE users, orders, products;"

# 3. Run application health checks
echo "Running application health checks..."
curl -f http://localhost:3000/health || echo "Health check failed!"

# 4. Check application logs
echo "Checking application logs..."
tail -n 100 /var/log/myapp/application.log | grep -i error

# 5. Monitor key metrics
echo "Monitoring key metrics for 5 minutes..."
for i in {1..10}; do
    echo "Check $i/10 - $(date)"
    mysql -u root -p myapp -e "SELECT COUNT(*) as user_count FROM users;"
    sleep 30
done

echo "Post-migration verification complete!"
```

### Emergency Procedures

#### Fast Rollback Process
```bash
#!/bin/bash
# emergency_rollback.sh

echo "EMERGENCY ROLLBACK INITIATED"
echo "Time: $(date)"

# 1. Stop application traffic
echo "Stopping application..."
sudo systemctl stop myapp

# 2. Restore from backup
echo "Restoring database from backup..."
mysql -u root -p myapp < latest_backup.sql

# 3. Restart application
echo "Starting application..."
sudo systemctl start myapp

# 4. Verify restoration
echo "Verifying application health..."
curl -f http://localhost:3000/health

echo "Emergency rollback complete - Time: $(date)"
```

## Migration Framework Configurations

### Flyway Configuration
```properties
# flyway.conf
flyway.url=jdbc:mysql://localhost:3306/myapp
flyway.user=flyway_user
flyway.password=${FLYWAY_PASSWORD}
flyway.locations=filesystem:./migrations/sql
flyway.baselineOnMigrate=true
flyway.validateOnMigrate=true
flyway.outOfOrder=false
flyway.table=schema_version
flyway.sqlMigrationPrefix=V
flyway.sqlMigrationSeparator=__
flyway.sqlMigrationSuffixes=.sql
```

### Liquibase Configuration
```xml
<!-- liquibase.properties -->
<databaseChangeLog
    xmlns="http://www.liquibase.org/xml/ns/dbchangelog"
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog
    http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-3.8.xsd">

    <changeSet id="1" author="developer">
        <createTable tableName="users">
            <column name="id" type="BIGINT" autoIncrement="true">
                <constraints primaryKey="true"/>
            </column>
            <column name="email" type="VARCHAR(255)">
                <constraints nullable="false" unique="true"/>
            </column>
            <column name="name" type="VARCHAR(255)">
                <constraints nullable="false"/>
            </column>
        </createTable>
        
        <rollback>
            <dropTable tableName="users"/>
        </rollback>
    </changeSet>
</databaseChangeLog>
```

For quick reference patterns, see [Migration Management Rules](/agents/rules/database/migration-management.md).