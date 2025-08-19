# Database Essentials - Quick Reference for AI Tools

## 🎯 Core Principles
1. **Design for Scale** - Schema decisions impact performance
2. **Security by Default** - Encrypt, audit, restrict access
3. **Zero-Downtime Operations** - Support live production
4. **Performance First** - Optimize for read patterns
5. **Recovery Ready** - Automated backups with tested restore

---

## 📊 Schema Standards

### Naming Conventions
```sql
-- Tables: lowercase, plural
users, orders, payment_methods

-- Columns: lowercase_underscores
user_id, created_at, email_address

-- Indexes: descriptive prefix
idx_users_email, idx_orders_customer_created

-- Foreign Keys: explicit
fk_orders_customer_id, fk_payments_order_id
```

### Primary Keys
```sql
-- SQL: BIGINT auto-increment or UUID
id BIGINT PRIMARY KEY AUTO_INCREMENT,
uuid CHAR(36) NOT NULL UNIQUE DEFAULT (UUID())

-- NoSQL: Compound keys for query patterns
PK: "CUSTOMER#123", SK: "ORDER#2024-01-15#001"  -- DynamoDB
{ _id: ObjectId, customerId: String, timestamp: Date }  -- MongoDB
```

### Indexing Strategy
```sql
-- Cover query patterns
CREATE INDEX idx_orders_customer_status_created 
ON orders (customer_id, status, created_at DESC);

-- Include selected columns for coverage
CREATE INDEX idx_users_email_status_active 
ON users (email, status) WHERE status = 'active';

-- Limit: Max 5-7 indexes per table
```

---

## ⚡ Performance Patterns

### Pagination
```sql
-- ✅ Cursor-based (scalable)
SELECT * FROM orders 
WHERE created_at > ?last_cursor
ORDER BY created_at ASC LIMIT 20;

-- ❌ OFFSET (slow at scale)
SELECT * FROM orders ORDER BY created_at LIMIT 20 OFFSET 10000;
```

### Bulk Operations
```sql
-- Batch inserts with upsert
INSERT INTO table VALUES (...), (...) ON DUPLICATE KEY UPDATE ...

-- Batch updates with CASE
UPDATE table SET col = CASE WHEN id IN (...) THEN 'val' END WHERE ...
```

### Complex Queries
```sql
-- Use CTEs for readability
WITH subquery AS (SELECT ...) SELECT * FROM table JOIN subquery ...
```

---

## 🔒 Security Standards

### Encryption & Security
```sql
-- Encrypt PII: email_encrypted VARBINARY(255), phone_hash CHAR(64)
-- Least privilege: CREATE USER 'app_read'; GRANT SELECT ON db.* TO 'app_read'
-- Row-level: ALTER TABLE t ENABLE ROW LEVEL SECURITY; CREATE POLICY ...
-- Audit: audit_log table with operation, old_values, new_values JSON
```

---

## 🚀 Migration Standards

### Version Control
```
migrations/
├── V001__create_users_table.sql
├── V002__add_email_index.sql
└── R__refresh_stats_view.sql  # Repeatable
```

### Safe Patterns
```sql
-- Add columns: ALTER TABLE t ADD COLUMN c TYPE DEFAULT NULL;
-- Rename: Multi-step (add, copy, update app, drop)
-- Rollback: Always include .rollback.sql files
```

---

## 💾 Backup & Recovery

### Backup Commands
```bash
# PostgreSQL: pg_basebackup -D /backups/date -Ft -z
# MySQL: mysqldump --single-transaction --all-databases | gzip
# MongoDB: mongodump --gzip --archive=/backups/file.gz
```

### RTO/RPO Requirements
- **RTO**: < 1 hour (critical systems)
- **RPO**: < 5 minutes data loss max
- **Retention**: 30 days online, 1 year archive
- **Replication**: Cross-region for production

---

## 📋 Database-Specific Essentials

### Database-Specific Patterns

**PostgreSQL**: pg_stat_statements, partitioning, JSONB indexes
**MySQL**: InnoDB buffer pool 70% RAM, log settings
**MongoDB**: Compound indexes, aggregation pipelines, sharding
**DynamoDB**: PK/SK design, GSI access patterns, single-table design

---

## ✅ AI Integration Checklist

When generating database code:

- [ ] Names follow conventions (lowercase_underscore)
- [ ] Primary keys properly defined (BIGINT/UUID)
- [ ] Indexes cover query patterns
- [ ] PII data encrypted/hashed
- [ ] Migrations include rollback scripts
- [ ] Bulk operations use batch patterns
- [ ] Queries optimized (CTEs, no N+1)
- [ ] Connection pooling configured
- [ ] Audit logging for data changes
- [ ] Backup strategy meets RTO/RPO

---

## 🔗 Extended Documentation

**Comprehensive Guides**: See `/docs/database/` for:
- Advanced query optimization techniques
- Complex migration examples  
- Database-specific performance tuning
- Disaster recovery playbooks
- Security implementation details

**Related Standards**:
- Security: `/agents/rules/security/data-protection.md`
- Backend: `/agents/rules/backend/api-essentials.md`
- Infrastructure: `/infrastructure/standards/core/database.md`