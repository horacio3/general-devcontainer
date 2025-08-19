# Database Schema Design & Indexing

Comprehensive guide for database schema design, indexing strategies, and query optimization patterns.

## Schema Design Patterns

### Standard Table Structure
```sql
-- Primary key and basic fields
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ NULL  -- Soft delete support
);

-- Foreign key relationships
CREATE TABLE posts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    title VARCHAR(255) NOT NULL,
    content TEXT,
    status VARCHAR(20) DEFAULT 'draft',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

## Indexing Strategy

### Basic Indexes
```sql
-- 1. Unique constraints and indexes
CREATE UNIQUE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_created_at ON users(created_at);
CREATE INDEX idx_users_name_email ON users(name, email); -- Composite index

-- 2. Partial indexes for filtered queries
CREATE INDEX idx_users_active ON users(id) WHERE deleted_at IS NULL;

-- 3. Full-text search indexes
CREATE INDEX idx_users_search ON users USING gin(to_tsvector('english', name || ' ' || email));

-- 4. Foreign key indexes
CREATE INDEX idx_posts_user_id ON posts(user_id);
CREATE INDEX idx_posts_status_created ON posts(status, created_at);
```

### Advanced Indexing Patterns

```sql
-- Functional indexes
CREATE INDEX idx_users_lower_email ON users(LOWER(email));

-- Expression indexes for JSON data
CREATE INDEX idx_users_metadata_settings ON users USING gin((metadata->'settings'));

-- Covering indexes (PostgreSQL)
CREATE INDEX idx_posts_user_covering ON posts(user_id) INCLUDE (title, status, created_at);

-- Hash indexes for equality comparisons
CREATE INDEX idx_sessions_token ON sessions USING hash(token);

-- BRIN indexes for time-series data
CREATE INDEX idx_events_timestamp_brin ON events USING brin(created_at);
```

## Query Optimization Patterns

### Efficient Queries
```sql
-- Use LIMIT with ORDER BY for pagination
SELECT id, name, email 
FROM users 
WHERE deleted_at IS NULL 
ORDER BY created_at DESC 
LIMIT 20 OFFSET 0;

-- Use EXISTS instead of IN for better performance
SELECT u.* FROM users u 
WHERE EXISTS (
    SELECT 1 FROM posts p 
    WHERE p.user_id = u.id AND p.status = 'published'
);

-- Use proper JOIN conditions
SELECT u.name, COUNT(p.id) as post_count
FROM users u
LEFT JOIN posts p ON u.id = p.user_id
WHERE u.deleted_at IS NULL
GROUP BY u.id, u.name;

-- Use window functions for ranking
SELECT 
    name, 
    created_at,
    ROW_NUMBER() OVER (ORDER BY created_at DESC) as rank
FROM users 
WHERE deleted_at IS NULL;
```

### Performance Anti-patterns to Avoid
```sql
-- DON'T: Use LIKE with leading wildcards
SELECT * FROM users WHERE name LIKE '%john%';  -- Can't use index

-- DO: Use full-text search instead
SELECT * FROM users WHERE to_tsvector(name) @@ to_tsquery('john');

-- DON'T: Use functions in WHERE clause
SELECT * FROM users WHERE DATE(created_at) = '2024-01-01';

-- DO: Use range queries
SELECT * FROM users 
WHERE created_at >= '2024-01-01' 
AND created_at < '2024-01-02';

-- DON'T: Use OR conditions across different columns
SELECT * FROM users WHERE name = 'John' OR email = 'john@example.com';

-- DO: Use UNION if indexes exist on both columns
SELECT * FROM users WHERE name = 'John'
UNION
SELECT * FROM users WHERE email = 'john@example.com';
```

## Data Types and Constraints

### Optimal Data Type Selection
```sql
-- Use appropriate sizes for VARCHAR
email VARCHAR(255),              -- Standard email length
name VARCHAR(255),               -- Most names fit
slug VARCHAR(100),               -- URL-friendly identifiers
description TEXT,                -- Variable length content

-- Use specific numeric types
price DECIMAL(10,2),             -- Money with 2 decimal places
quantity INTEGER,                -- Whole numbers
percentage DECIMAL(5,2),         -- 0.00 to 999.99
rating DECIMAL(3,1),             -- 0.0 to 99.9

-- Use appropriate date/time types
created_at TIMESTAMPTZ,          -- With timezone
birth_date DATE,                 -- Date only
duration INTERVAL,               -- Time periods

-- Use JSON/JSONB for flexible data
metadata JSONB DEFAULT '{}',     -- PostgreSQL
settings JSON,                   -- MySQL/others
```

### Constraints and Validation
```sql
-- Check constraints
ALTER TABLE users ADD CONSTRAINT check_email_format 
CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');

ALTER TABLE posts ADD CONSTRAINT check_status 
CHECK (status IN ('draft', 'published', 'archived'));

-- Foreign key constraints with proper actions
ALTER TABLE posts ADD CONSTRAINT fk_posts_user 
FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

-- Exclusion constraints for overlapping data
ALTER TABLE bookings ADD CONSTRAINT no_overlap_bookings 
EXCLUDE USING gist (room_id WITH =, during WITH &&);
```

## Partitioning Strategies

### Range Partitioning (PostgreSQL)
```sql
-- Parent table
CREATE TABLE events (
    id UUID DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    event_type VARCHAR(50) NOT NULL,
    data JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW()
) PARTITION BY RANGE (created_at);

-- Partitions by month
CREATE TABLE events_2024_01 PARTITION OF events
FOR VALUES FROM ('2024-01-01') TO ('2024-02-01');

CREATE TABLE events_2024_02 PARTITION OF events
FOR VALUES FROM ('2024-02-01') TO ('2024-03-01');

-- Indexes on partitions
CREATE INDEX idx_events_2024_01_user_id ON events_2024_01(user_id);
CREATE INDEX idx_events_2024_02_user_id ON events_2024_02(user_id);
```

### Hash Partitioning
```sql
-- Hash partition by user_id
CREATE TABLE user_sessions (
    id UUID DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    token VARCHAR(255) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
) PARTITION BY HASH (user_id);

-- Create hash partitions
CREATE TABLE user_sessions_0 PARTITION OF user_sessions
FOR VALUES WITH (modulus 4, remainder 0);

CREATE TABLE user_sessions_1 PARTITION OF user_sessions
FOR VALUES WITH (modulus 4, remainder 1);
```

## Normalization vs Denormalization

### When to Normalize
```sql
-- Separate address information
CREATE TABLE addresses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    street VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(50),
    postal_code VARCHAR(20),
    country VARCHAR(50) NOT NULL
);

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    billing_address_id UUID REFERENCES addresses(id),
    shipping_address_id UUID REFERENCES addresses(id)
);
```

### When to Denormalize
```sql
-- Denormalize for read performance
CREATE TABLE order_summary (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    user_name VARCHAR(255),        -- Denormalized from users
    user_email VARCHAR(255),       -- Denormalized from users
    total_amount DECIMAL(10,2),
    item_count INTEGER,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Keep data in sync with triggers or application logic
CREATE OR REPLACE FUNCTION update_order_summary()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        UPDATE order_summary 
        SET user_name = NEW.name, user_email = NEW.email
        WHERE user_id = NEW.id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_order_summary
AFTER UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION update_order_summary();
```