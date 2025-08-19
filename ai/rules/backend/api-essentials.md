# API Development Essentials - Quick Hits

Universal API design patterns for consistent, secure backend development across all technologies. **For complete implementation guides and examples, see [/docs/backend/api-patterns.md](/docs/backend/api-patterns.md).**

## Universal REST Convention

### Endpoint Structure
```
GET    /api/v1/resources           # List resources
GET    /api/v1/resources/{id}      # Get single resource  
POST   /api/v1/resources           # Create resource
PUT    /api/v1/resources/{id}      # Update resource (full)
PATCH  /api/v1/resources/{id}      # Update resource (partial)
DELETE /api/v1/resources/{id}      # Delete resource

# Nested Resources
GET    /api/v1/users/{userId}/posts        # User's posts
POST   /api/v1/users/{userId}/posts        # Create post for user
```

### Standard Response Format
```json
// Success Response
{
  "success": true,
  "data": { "id": "123", "type": "user", "attributes": {...} },
  "meta": { "timestamp": "2024-08-17T10:30:00Z" }
}

// Error Response  
{
  "success": false,
  "errors": [
    { "code": "VALIDATION_ERROR", "message": "Invalid email format", "field": "email" }
  ]
}
```

## Essential Patterns

### Request Validation
- **Input Validation**: Validate all inputs server-side
- **Schema Validation**: Use JSON Schema or framework validators
- **Sanitization**: Sanitize inputs to prevent injection attacks
- **Rate Limiting**: Implement per-user and per-endpoint limits

### Error Handling  
- **Consistent Format**: Use standard error response structure
- **Error Codes**: Meaningful error codes for client handling
- **Logging**: Log all errors with context and stack traces
- **User-Friendly Messages**: Never expose internal details

### Authentication & Authorization
- **JWT Tokens**: Use short-lived access tokens with refresh tokens
- **Role-Based Access**: Implement RBAC with granular permissions  
- **API Keys**: For service-to-service communication
- **Rate Limiting**: Different limits based on authentication level

### Database Integration
- **Repository Pattern**: Abstract database operations
- **Connection Pooling**: Efficient database connection management
- **Transactions**: Use transactions for data consistency
- **Query Optimization**: Index optimization and query analysis

## Security Requirements

### Input Security
- **SQL Injection Prevention**: Use parameterized queries/ORM
- **XSS Prevention**: Sanitize and encode all outputs
- **CSRF Protection**: Implement CSRF tokens for state-changing operations
- **Input Size Limits**: Prevent DoS attacks with size limits

### API Security
- **HTTPS Only**: All APIs must use HTTPS in production
- **CORS Configuration**: Properly configure CORS headers
- **Security Headers**: Implement security headers (HSTS, CSP, etc.)
- **API Versioning**: Version APIs to manage breaking changes

### Data Security
- **Encryption at Rest**: Encrypt sensitive data in database
- **Encryption in Transit**: Use TLS for all communications
- **Secret Management**: Never hardcode secrets, use secret managers
- **Data Masking**: Mask sensitive data in logs and responses

## Performance Patterns

### Caching Strategy
- **Response Caching**: Cache frequently accessed data
- **CDN Integration**: Use CDN for static assets
- **Database Caching**: Implement query result caching
- **Cache Invalidation**: Proper cache invalidation strategies

### API Optimization
- **Pagination**: Always paginate list endpoints
- **Field Selection**: Allow clients to specify needed fields
- **Batch Operations**: Support batch create/update operations
- **Async Operations**: Use async patterns for long-running tasks

### Monitoring & Observability
- **Request Logging**: Log all API requests with timing
- **Error Tracking**: Centralized error tracking and alerting
- **Performance Metrics**: Track response times and throughput
- **Health Checks**: Implement health check endpoints

## Implementation Checklist

### Basic API Setup
- [ ] RESTful endpoint structure implemented
- [ ] Standard request/response format
- [ ] Input validation and sanitization
- [ ] Error handling with consistent format
- [ ] Authentication and authorization

### Security Implementation
- [ ] HTTPS enforcement
- [ ] SQL injection prevention
- [ ] XSS protection
- [ ] CSRF protection
- [ ] Rate limiting

### Performance & Reliability
- [ ] Database connection pooling
- [ ] Response caching strategy
- [ ] Pagination on list endpoints
- [ ] Health check endpoints
- [ ] Monitoring and logging

### Production Readiness
- [ ] API documentation (OpenAPI/Swagger)
- [ ] Automated testing (unit, integration, e2e)
- [ ] CI/CD pipeline setup
- [ ] Environment configuration
- [ ] Secret management

## Quick Reference Commands

**Generate API skeleton:**
```bash
# Node.js/Express
npx create-api-app --template express-typescript

# Python/FastAPI  
pip install fastapi uvicorn && fastapi new project

# Go/Gin
go mod init api && go get github.com/gin-gonic/gin

# Java/Spring Boot
spring init --dependencies=web,data-jpa,security api
```

**Common middleware patterns:**
- Authentication middleware for JWT validation
- Request logging middleware for observability
- Error handling middleware for consistent responses
- Rate limiting middleware for API protection
- CORS middleware for cross-origin requests

**For complete implementation details and code examples, see [Backend API Documentation](/docs/backend/api-patterns.md).**

---

**Next Review:** 2025-11-17 | **Keep Under:** 200 lines