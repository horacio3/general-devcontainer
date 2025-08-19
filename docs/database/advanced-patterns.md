# Advanced Database Patterns - Comprehensive Guide

## Performance Optimization

### Complex Query Examples

#### Efficient Pagination with Window Functions
```sql
-- Advanced cursor pagination with total counts
WITH paginated_data AS (
    SELECT *, 
           ROW_NUMBER() OVER (ORDER BY created_at DESC) as row_num,
           COUNT(*) OVER() as total_count
    FROM orders 
    WHERE customer_id = ? AND status IN ('pending', 'processing')
)
SELECT * FROM paginated_data 
WHERE row_num BETWEEN ? AND ?;
```

#### Recursive CTEs for Hierarchical Data
```sql
-- Organization hierarchy traversal
WITH RECURSIVE org_hierarchy AS (
    -- Base case: top-level managers
    SELECT id, name, manager_id, 0 as level
    FROM employees 
    WHERE manager_id IS NULL
    
    UNION ALL
    
    -- Recursive case: subordinates
    SELECT e.id, e.name, e.manager_id, oh.level + 1
    FROM employees e
    JOIN org_hierarchy oh ON e.manager_id = oh.id
)
SELECT * FROM org_hierarchy ORDER BY level, name;
```

#### Advanced Aggregations
```sql
-- Moving averages and running totals
SELECT 
    order_date,
    daily_revenue,
    AVG(daily_revenue) OVER (
        ORDER BY order_date 
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) as seven_day_avg,
    SUM(daily_revenue) OVER (
        ORDER BY order_date 
        ROWS UNBOUNDED PRECEDING
    ) as running_total
FROM daily_revenue_summary
ORDER BY order_date;
```

### Bulk Operations

#### Advanced Upsert Patterns
```sql
-- PostgreSQL: UPSERT with conflict resolution
INSERT INTO user_preferences (user_id, preference_key, preference_value, updated_at) 
VALUES 
    (1, 'theme', 'dark', NOW()),
    (1, 'language', 'en', NOW()),
    (2, 'theme', 'light', NOW())
ON CONFLICT (user_id, preference_key) 
DO UPDATE SET 
    preference_value = EXCLUDED.preference_value,
    updated_at = EXCLUDED.updated_at
WHERE user_preferences.updated_at < EXCLUDED.updated_at;

-- MySQL: INSERT ... ON DUPLICATE KEY UPDATE
INSERT INTO inventory (product_id, quantity, last_updated) 
VALUES (1, 100, NOW()), (2, 50, NOW()), (3, 75, NOW())
ON DUPLICATE KEY UPDATE 
    quantity = quantity + VALUES(quantity),
    last_updated = VALUES(last_updated);
```

#### Batch Processing with Error Handling
```sql
-- Process orders in batches with rollback capability
START TRANSACTION;

CREATE TEMPORARY TABLE batch_results (
    order_id BIGINT,
    status ENUM('success', 'failed'),
    error_message TEXT
);

-- Process each order with error capture
CALL process_order_batch(
    @batch_start_id := 1000,
    @batch_end_id := 1100
);

-- Check for failures
SELECT COUNT(*) INTO @failed_count 
FROM batch_results WHERE status = 'failed';

IF @failed_count > 0 THEN
    ROLLBACK;
    SELECT 'Batch failed' as result, @failed_count as failed_orders;
ELSE
    COMMIT;
    SELECT 'Batch succeeded' as result;
END IF;
```

## Advanced Security Implementation

### Field-Level Encryption
```sql
-- Application-level encryption with key rotation
CREATE TABLE secure_documents (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    document_name VARCHAR(255) NOT NULL,
    encrypted_content LONGBLOB NOT NULL,
    encryption_key_version INT NOT NULL DEFAULT 1,
    content_hash CHAR(64) NOT NULL, -- SHA-256 for integrity
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_key_version (encryption_key_version)
);

-- Stored procedure for secure insert
DELIMITER //
CREATE PROCEDURE insert_secure_document(
    IN p_name VARCHAR(255),
    IN p_content TEXT,
    IN p_key_version INT
)
BEGIN
    DECLARE content_encrypted LONGBLOB;
    DECLARE content_hash CHAR(64);
    
    -- Encrypt content (application handles this)
    SET content_encrypted = AES_ENCRYPT(p_content, get_encryption_key(p_key_version));
    SET content_hash = SHA2(p_content, 256);
    
    INSERT INTO secure_documents (document_name, encrypted_content, encryption_key_version, content_hash)
    VALUES (p_name, content_encrypted, p_key_version, content_hash);
END//
DELIMITER ;
```

### Advanced Row-Level Security
```sql
-- PostgreSQL: Multi-tenant RLS with role-based access
-- Create roles
CREATE ROLE tenant_user;
CREATE ROLE tenant_admin;
CREATE ROLE system_admin;

-- Enable RLS on tables
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE customers ENABLE ROW LEVEL SECURITY;

-- Policies for different access levels
CREATE POLICY tenant_isolation ON orders
FOR ALL TO tenant_user
USING (tenant_id = current_setting('app.current_tenant_id')::UUID);

CREATE POLICY admin_access ON orders
FOR ALL TO tenant_admin
USING (tenant_id = current_setting('app.current_tenant_id')::UUID OR 
       current_setting('app.user_role') = 'system_admin');

-- Function to set session context
CREATE OR REPLACE FUNCTION set_tenant_context(p_tenant_id UUID, p_user_role TEXT)
RETURNS void AS $$
BEGIN
    PERFORM set_config('app.current_tenant_id', p_tenant_id::text, true);
    PERFORM set_config('app.user_role', p_user_role, true);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
```

## Schema Evolution Patterns

### Zero-Downtime Column Migrations
```sql
-- Step 1: Add nullable column with default
ALTER TABLE users ADD COLUMN phone_number VARCHAR(20) DEFAULT NULL;

-- Step 2: Backfill data in batches (separate process)
-- Batch update script:
DELIMITER //
CREATE PROCEDURE backfill_phone_numbers()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE batch_size INT DEFAULT 1000;
    DECLARE processed INT DEFAULT 0;
    
    REPEAT
        UPDATE users 
        SET phone_number = CONCAT('+1', legacy_phone_field)
        WHERE phone_number IS NULL 
        AND legacy_phone_field IS NOT NULL
        LIMIT batch_size;
        
        SET processed = ROW_COUNT();
        
        -- Small delay to avoid overwhelming the database
        SELECT SLEEP(0.1);
        
    UNTIL processed < batch_size END REPEAT;
END//
DELIMITER ;

-- Step 3: Add NOT NULL constraint after backfill
ALTER TABLE users MODIFY COLUMN phone_number VARCHAR(20) NOT NULL;

-- Step 4: Add index
CREATE INDEX idx_users_phone ON users (phone_number);

-- Step 5: Drop legacy column in next deployment
ALTER TABLE users DROP COLUMN legacy_phone_field;
```

### Table Partitioning Implementation
```sql
-- PostgreSQL: Range partitioning by date
CREATE TABLE orders_partitioned (
    id BIGINT,
    customer_id BIGINT NOT NULL,
    order_date DATE NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id, order_date)
) PARTITION BY RANGE (order_date);

-- Create partitions for each month
CREATE TABLE orders_2024_01 PARTITION OF orders_partitioned
FOR VALUES FROM ('2024-01-01') TO ('2024-02-01');

CREATE TABLE orders_2024_02 PARTITION OF orders_partitioned
FOR VALUES FROM ('2024-02-01') TO ('2024-03-01');

-- Automated partition management
CREATE OR REPLACE FUNCTION create_monthly_partition(table_name text, start_date date)
RETURNS void AS $$
DECLARE
    partition_name text;
    end_date date;
BEGIN
    partition_name := table_name || '_' || to_char(start_date, 'YYYY_MM');
    end_date := start_date + interval '1 month';
    
    EXECUTE format('CREATE TABLE %I PARTITION OF %I FOR VALUES FROM (%L) TO (%L)',
                   partition_name, table_name, start_date, end_date);
    
    -- Create indexes on partition
    EXECUTE format('CREATE INDEX %I ON %I (customer_id, status)',
                   'idx_' || partition_name || '_customer_status', partition_name);
END;
$$ LANGUAGE plpgsql;
```

## NoSQL Advanced Patterns

### MongoDB Aggregation Pipelines
```javascript
// Complex analytics pipeline
db.orders.aggregate([
    // Stage 1: Match recent orders
    {
        $match: {
            orderDate: { $gte: new Date("2024-01-01") },
            status: { $in: ["completed", "shipped"] }
        }
    },
    
    // Stage 2: Lookup customer data
    {
        $lookup: {
            from: "customers",
            localField: "customerId",
            foreignField: "_id",
            as: "customer",
            pipeline: [
                { $project: { name: 1, segment: 1, region: 1 } }
            ]
        }
    },
    
    // Stage 3: Unwind customer array
    { $unwind: "$customer" },
    
    // Stage 4: Group by customer segment and region
    {
        $group: {
            _id: {
                segment: "$customer.segment",
                region: "$customer.region"
            },
            totalRevenue: { $sum: "$totalAmount" },
            orderCount: { $sum: 1 },
            avgOrderValue: { $avg: "$totalAmount" },
            customers: { $addToSet: "$customerId" }
        }
    },
    
    // Stage 5: Add calculated fields
    {
        $addFields: {
            customerCount: { $size: "$customers" },
            revenuePerCustomer: { $divide: ["$totalRevenue", { $size: "$customers" }] }
        }
    },
    
    // Stage 6: Sort by revenue
    { $sort: { totalRevenue: -1 } },
    
    // Stage 7: Shape final output
    {
        $project: {
            _id: 0,
            segment: "$_id.segment",
            region: "$_id.region",
            metrics: {
                totalRevenue: "$totalRevenue",
                orderCount: "$orderCount",
                customerCount: "$customerCount",
                avgOrderValue: "$avgOrderValue",
                revenuePerCustomer: "$revenuePerCustomer"
            }
        }
    }
]);
```

### DynamoDB Single-Table Design
```javascript
// Advanced single-table design with GSIs
const TableSchema = {
    TableName: "AppData",
    KeySchema: [
        { AttributeName: "PK", KeyType: "HASH" },
        { AttributeName: "SK", KeyType: "RANGE" }
    ],
    AttributeDefinitions: [
        { AttributeName: "PK", AttributeType: "S" },
        { AttributeName: "SK", AttributeType: "S" },
        { AttributeName: "GSI1PK", AttributeType: "S" },
        { AttributeName: "GSI1SK", AttributeType: "S" },
        { AttributeName: "GSI2PK", AttributeType: "S" },
        { AttributeName: "GSI2SK", AttributeType: "S" }
    ],
    GlobalSecondaryIndexes: [
        {
            IndexName: "GSI1",
            KeySchema: [
                { AttributeName: "GSI1PK", KeyType: "HASH" },
                { AttributeName: "GSI1SK", KeyType: "RANGE" }
            ],
            Projection: { ProjectionType: "ALL" }
        },
        {
            IndexName: "GSI2",
            KeySchema: [
                { AttributeName: "GSI2PK", KeyType: "HASH" },
                { AttributeName: "GSI2SK", KeyType: "RANGE" }
            ],
            Projection: { ProjectionType: "ALL" }
        }
    ]
};

// Access patterns implementation
class DynamoRepository {
    // Pattern 1: Get user profile
    async getUserProfile(userId) {
        return await this.dynamodb.get({
            TableName: "AppData",
            Key: {
                PK: `USER#${userId}`,
                SK: "PROFILE"
            }
        }).promise();
    }
    
    // Pattern 2: Get user's orders
    async getUserOrders(userId, limit = 20, lastKey = null) {
        const params = {
            TableName: "AppData",
            KeyConditionExpression: "PK = :pk AND begins_with(SK, :sk)",
            ExpressionAttributeValues: {
                ":pk": `USER#${userId}`,
                ":sk": "ORDER#"
            },
            ScanIndexForward: false,
            Limit: limit
        };
        
        if (lastKey) {
            params.ExclusiveStartKey = lastKey;
        }
        
        return await this.dynamodb.query(params).promise();
    }
    
    // Pattern 3: Get orders by status (using GSI1)
    async getOrdersByStatus(status, limit = 50) {
        return await this.dynamodb.query({
            TableName: "AppData",
            IndexName: "GSI1",
            KeyConditionExpression: "GSI1PK = :gsi1pk",
            ExpressionAttributeValues: {
                ":gsi1pk": `STATUS#${status}`
            },
            Limit: limit
        }).promise();
    }
    
    // Pattern 4: Create order with multiple items
    async createOrderWithItems(userId, orderId, orderData, items) {
        const transactItems = [
            // Create order
            {
                Put: {
                    TableName: "AppData",
                    Item: {
                        PK: `USER#${userId}`,
                        SK: `ORDER#${orderId}`,
                        GSI1PK: `STATUS#${orderData.status}`,
                        GSI1SK: `CREATED#${orderData.createdAt}`,
                        ...orderData
                    }
                }
            }
        ];
        
        // Add order items
        items.forEach((item, index) => {
            transactItems.push({
                Put: {
                    TableName: "AppData",
                    Item: {
                        PK: `ORDER#${orderId}`,
                        SK: `ITEM#${index.toString().padStart(3, '0')}`,
                        GSI2PK: `PRODUCT#${item.productId}`,
                        GSI2SK: `ORDER#${orderId}`,
                        ...item
                    }
                }
            });
        });
        
        return await this.dynamodb.transactWrite({
            TransactItems: transactItems
        }).promise();
    }
}
```

## Monitoring and Observability

### Advanced Performance Monitoring
```sql
-- PostgreSQL: Custom monitoring views
CREATE VIEW query_performance_summary AS
SELECT 
    query,
    calls,
    total_time / 1000 as total_time_seconds,
    mean_time / 1000 as avg_time_seconds,
    rows / calls as avg_rows,
    100.0 * shared_blks_hit / nullif(shared_blks_hit + shared_blks_read, 0) AS hit_percent
FROM pg_stat_statements
WHERE calls > 100
ORDER BY total_time DESC;

-- Lock monitoring query
SELECT 
    blocked_locks.pid AS blocked_pid,
    blocked_activity.usename AS blocked_user,
    blocking_locks.pid AS blocking_pid,
    blocking_activity.usename AS blocking_user,
    blocked_activity.query AS blocked_statement,
    blocking_activity.query AS current_statement_in_blocking_process,
    blocked_activity.application_name AS blocked_application,
    blocking_activity.application_name AS blocking_application
FROM pg_catalog.pg_locks blocked_locks
JOIN pg_catalog.pg_stat_activity blocked_activity ON blocked_activity.pid = blocked_locks.pid
JOIN pg_catalog.pg_locks blocking_locks 
    ON blocking_locks.locktype = blocked_locks.locktype
    AND blocking_locks.database IS NOT DISTINCT FROM blocked_locks.database
    AND blocking_locks.relation IS NOT DISTINCT FROM blocked_locks.relation
    AND blocking_locks.page IS NOT DISTINCT FROM blocked_locks.page
    AND blocking_locks.tuple IS NOT DISTINCT FROM blocked_locks.tuple
    AND blocking_locks.virtualxid IS NOT DISTINCT FROM blocked_locks.virtualxid
    AND blocking_locks.transactionid IS NOT DISTINCT FROM blocked_locks.transactionid
    AND blocking_locks.classid IS NOT DISTINCT FROM blocked_locks.classid
    AND blocking_locks.objid IS NOT DISTINCT FROM blocked_locks.objid
    AND blocking_locks.objsubid IS NOT DISTINCT FROM blocked_locks.objsubid
    AND blocking_locks.pid != blocked_locks.pid
JOIN pg_catalog.pg_stat_activity blocking_activity ON blocking_activity.pid = blocking_locks.pid
WHERE NOT blocked_locks.granted;
```

### Automated Health Checks
```sql
-- Stored procedure for database health assessment
DELIMITER //
CREATE PROCEDURE database_health_check()
BEGIN
    DECLARE health_score INT DEFAULT 100;
    DECLARE warning_count INT DEFAULT 0;
    
    -- Check table sizes
    SELECT COUNT(*) INTO @large_tables
    FROM information_schema.tables t
    JOIN information_schema.schemata s ON t.table_schema = s.schema_name
    WHERE s.schema_name NOT IN ('information_schema', 'performance_schema', 'mysql', 'sys')
    AND t.data_length > 1073741824; -- 1GB
    
    -- Check slow queries
    SELECT COUNT(*) INTO @slow_queries
    FROM mysql.slow_log
    WHERE start_time > DATE_SUB(NOW(), INTERVAL 1 HOUR);
    
    -- Check replication lag
    SELECT SECONDS_BEHIND_MASTER INTO @replication_lag
    FROM information_schema.replica_host_status
    LIMIT 1;
    
    -- Calculate health score
    SET health_score = health_score - (@large_tables * 5);
    SET health_score = health_score - (@slow_queries * 2);
    SET health_score = health_score - LEAST(@replication_lag, 50);
    
    -- Generate report
    SELECT 
        health_score as overall_health,
        @large_tables as large_tables_count,
        @slow_queries as slow_queries_last_hour,
        @replication_lag as replication_lag_seconds,
        CASE 
            WHEN health_score >= 90 THEN 'Excellent'
            WHEN health_score >= 70 THEN 'Good'
            WHEN health_score >= 50 THEN 'Warning'
            ELSE 'Critical'
        END as status_description;
END//
DELIMITER ;
```