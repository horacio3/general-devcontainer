# Backend API Development Patterns

Complete implementation guide for universal API patterns across all backend technologies.

## Universal REST Implementation

### Complete Endpoint Structure

```typescript
// Node.js/Express implementation
import express from 'express';
import { validationResult, body, param, query } from 'express-validator';

class UserController {
  // GET /api/v1/users - List users with pagination
  async listUsers(req: express.Request, res: express.Response) {
    try {
      const { page = 1, limit = 20, filter, sort } = req.query;
      
      const filters = this.parseFilters(filter as string);
      const sorting = this.parseSorting(sort as string);
      
      const result = await this.userService.findMany({
        pagination: {
          page: parseInt(page as string),
          limit: Math.min(parseInt(limit as string), 100) // Max 100 per page
        },
        filters,
        sorting
      });

      res.json({
        success: true,
        data: result.items,
        meta: {
          page: result.page,
          limit: result.limit,
          total: result.total,
          totalPages: Math.ceil(result.total / result.limit),
          hasMore: result.page * result.limit < result.total,
          timestamp: new Date().toISOString()
        }
      });
    } catch (error) {
      this.handleError(res, error);
    }
  }

  // GET /api/v1/users/:id - Get single user
  async getUser(req: express.Request, res: express.Response) {
    try {
      const { id } = req.params;
      const user = await this.userService.findById(id);
      
      if (!user) {
        return res.status(404).json({
          success: false,
          errors: [{
            code: 'USER_NOT_FOUND',
            message: 'User not found',
            field: 'id'
          }]
        });
      }

      // Check permissions
      if (!await this.canAccessUser(req.user, user)) {
        return res.status(403).json({
          success: false,
          errors: [{
            code: 'INSUFFICIENT_PERMISSIONS',
            message: 'Insufficient permissions to access this user'
          }]
        });
      }

      res.json({
        success: true,
        data: {
          id: user.id,
          type: 'user',
          attributes: {
            email: user.email,
            name: user.name,
            role: user.role,
            createdAt: user.createdAt,
            updatedAt: user.updatedAt
          },
          relationships: {
            posts: `/api/v1/users/${user.id}/posts`,
            profile: `/api/v1/users/${user.id}/profile`
          }
        },
        meta: {
          timestamp: new Date().toISOString()
        }
      });
    } catch (error) {
      this.handleError(res, error);
    }
  }

  // POST /api/v1/users - Create user
  async createUser(req: express.Request, res: express.Response) {
    try {
      // Validation middleware already applied
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({
          success: false,
          errors: errors.array().map(error => ({
            code: 'VALIDATION_ERROR',
            message: error.msg,
            field: error.param
          }))
        });
      }

      const { data } = req.body;
      
      // Check for duplicate email
      const existingUser = await this.userService.findByEmail(data.attributes.email);
      if (existingUser) {
        return res.status(409).json({
          success: false,
          errors: [{
            code: 'EMAIL_ALREADY_EXISTS',
            message: 'Email already exists',
            field: 'email'
          }]
        });
      }

      // Create user
      const user = await this.userService.create({
        email: data.attributes.email,
        name: data.attributes.name,
        role: data.attributes.role || 'user',
        createdBy: req.user.id
      });

      // Send welcome email (async)
      this.emailService.sendWelcomeEmail(user.email).catch(console.error);

      res.status(201).json({
        success: true,
        data: {
          id: user.id,
          type: 'user',
          attributes: {
            email: user.email,
            name: user.name,
            role: user.role,
            createdAt: user.createdAt
          }
        },
        meta: {
          timestamp: new Date().toISOString()
        }
      });
    } catch (error) {
      this.handleError(res, error);
    }
  }

  // PATCH /api/v1/users/:id - Update user
  async updateUser(req: express.Request, res: express.Response) {
    try {
      const { id } = req.params;
      const { data } = req.body;

      const user = await this.userService.findById(id);
      if (!user) {
        return res.status(404).json({
          success: false,
          errors: [{
            code: 'USER_NOT_FOUND',
            message: 'User not found'
          }]
        });
      }

      // Check permissions
      if (!await this.canModifyUser(req.user, user)) {
        return res.status(403).json({
          success: false,
          errors: [{
            code: 'INSUFFICIENT_PERMISSIONS',
            message: 'Insufficient permissions to modify this user'
          }]
        });
      }

      // Update only provided fields
      const updates = {};
      const allowedFields = ['name', 'email', 'role'];
      
      for (const field of allowedFields) {
        if (data.attributes[field] !== undefined) {
          updates[field] = data.attributes[field];
        }
      }

      const updatedUser = await this.userService.update(id, updates);

      res.json({
        success: true,
        data: {
          id: updatedUser.id,
          type: 'user',
          attributes: {
            email: updatedUser.email,
            name: updatedUser.name,
            role: updatedUser.role,
            updatedAt: updatedUser.updatedAt
          }
        },
        meta: {
          timestamp: new Date().toISOString()
        }
      });
    } catch (error) {
      this.handleError(res, error);
    }
  }

  private handleError(res: express.Response, error: any) {
    console.error('API Error:', error);
    
    if (error.name === 'ValidationError') {
      return res.status(400).json({
        success: false,
        errors: [{
          code: 'VALIDATION_ERROR',
          message: error.message
        }]
      });
    }

    if (error.name === 'UnauthorizedError') {
      return res.status(401).json({
        success: false,
        errors: [{
          code: 'UNAUTHORIZED',
          message: 'Authentication required'
        }]
      });
    }

    // Generic server error
    res.status(500).json({
      success: false,
      errors: [{
        code: 'INTERNAL_SERVER_ERROR',
        message: 'Internal server error'
      }]
    });
  }
}
```

### Python/FastAPI Implementation

```python
from fastapi import FastAPI, HTTPException, Depends, Query, Path
from pydantic import BaseModel, EmailStr, validator
from typing import Optional, List
import asyncio
from datetime import datetime

app = FastAPI(title="Universal API", version="1.0.0")

class UserBase(BaseModel):
    email: EmailStr
    name: str
    role: Optional[str] = "user"

class UserCreate(BaseModel):
    data: dict
    
    @validator('data')
    def validate_data_structure(cls, v):
        if 'type' not in v or v['type'] != 'user':
            raise ValueError('Invalid data type')
        if 'attributes' not in v:
            raise ValueError('Missing attributes')
        return v

class UserResponse(BaseModel):
    success: bool
    data: dict
    meta: dict

@app.get("/api/v1/users", response_model=UserResponse)
async def list_users(
    page: int = Query(1, ge=1),
    limit: int = Query(20, ge=1, le=100),
    filter: Optional[str] = None,
    sort: Optional[str] = None,
    current_user = Depends(get_current_user)
):
    try:
        # Parse filters and sorting
        filters = parse_filters(filter) if filter else {}
        sorting = parse_sorting(sort) if sort else {}
        
        # Apply user permissions to filters
        filters = apply_user_permissions(current_user, filters)
        
        result = await user_service.find_many(
            pagination={'page': page, 'limit': limit},
            filters=filters,
            sorting=sorting
        )
        
        return UserResponse(
            success=True,
            data=result['items'],
            meta={
                'page': result['page'],
                'limit': result['limit'],
                'total': result['total'],
                'totalPages': (result['total'] + result['limit'] - 1) // result['limit'],
                'hasMore': result['page'] * result['limit'] < result['total'],
                'timestamp': datetime.utcnow().isoformat()
            }
        )
    except Exception as error:
        return handle_error(error)

@app.get("/api/v1/users/{user_id}", response_model=UserResponse)
async def get_user(
    user_id: str = Path(..., description="User ID"),
    current_user = Depends(get_current_user)
):
    try:
        user = await user_service.find_by_id(user_id)
        if not user:
            raise HTTPException(
                status_code=404,
                detail={
                    'success': False,
                    'errors': [{
                        'code': 'USER_NOT_FOUND',
                        'message': 'User not found',
                        'field': 'id'
                    }]
                }
            )
        
        # Check permissions
        if not await can_access_user(current_user, user):
            raise HTTPException(
                status_code=403,
                detail={
                    'success': False,
                    'errors': [{
                        'code': 'INSUFFICIENT_PERMISSIONS',
                        'message': 'Insufficient permissions to access this user'
                    }]
                }
            )
        
        return UserResponse(
            success=True,
            data={
                'id': user['id'],
                'type': 'user',
                'attributes': {
                    'email': user['email'],
                    'name': user['name'],
                    'role': user['role'],
                    'createdAt': user['created_at'].isoformat(),
                    'updatedAt': user['updated_at'].isoformat()
                },
                'relationships': {
                    'posts': f"/api/v1/users/{user['id']}/posts",
                    'profile': f"/api/v1/users/{user['id']}/profile"
                }
            },
            meta={'timestamp': datetime.utcnow().isoformat()}
        )
    except HTTPException:
        raise
    except Exception as error:
        return handle_error(error)

@app.post("/api/v1/users", response_model=UserResponse, status_code=201)
async def create_user(
    user_data: UserCreate,
    current_user = Depends(get_current_user)
):
    try:
        attributes = user_data.data['attributes']
        
        # Check for duplicate email
        existing_user = await user_service.find_by_email(attributes['email'])
        if existing_user:
            raise HTTPException(
                status_code=409,
                detail={
                    'success': False,
                    'errors': [{
                        'code': 'EMAIL_ALREADY_EXISTS',
                        'message': 'Email already exists',
                        'field': 'email'
                    }]
                }
            )
        
        # Create user
        user = await user_service.create({
            'email': attributes['email'],
            'name': attributes['name'],
            'role': attributes.get('role', 'user'),
            'created_by': current_user['id']
        })
        
        # Send welcome email (async)
        asyncio.create_task(email_service.send_welcome_email(user['email']))
        
        return UserResponse(
            success=True,
            data={
                'id': user['id'],
                'type': 'user',
                'attributes': {
                    'email': user['email'],
                    'name': user['name'],
                    'role': user['role'],
                    'createdAt': user['created_at'].isoformat()
                }
            },
            meta={'timestamp': datetime.utcnow().isoformat()}
        )
    except HTTPException:
        raise
    except Exception as error:
        return handle_error(error)

def handle_error(error: Exception):
    if isinstance(error, ValidationError):
        raise HTTPException(
            status_code=400,
            detail={
                'success': False,
                'errors': [{
                    'code': 'VALIDATION_ERROR',
                    'message': str(error)
                }]
            }
        )
    
    # Generic server error
    raise HTTPException(
        status_code=500,
        detail={
            'success': False,
            'errors': [{
                'code': 'INTERNAL_SERVER_ERROR',
                'message': 'Internal server error'
            }]
        }
    )
```

## Authentication & Authorization Patterns

### JWT Implementation with Refresh Tokens

```typescript
// Complete JWT service implementation
import jwt from 'jsonwebtoken';
import crypto from 'crypto';
import { promisify } from 'util';

interface TokenPayload {
  userId: string;
  email: string;
  roles: string[];
  permissions: string[];
  sessionId: string;
  tokenType: 'access' | 'refresh';
}

class JWTService {
  private readonly accessTokenSecret: string;
  private readonly refreshTokenSecret: string;
  private readonly accessTokenExpiry: string = '15m';
  private readonly refreshTokenExpiry: string = '7d';
  
  constructor() {
    this.accessTokenSecret = process.env.JWT_ACCESS_SECRET!;
    this.refreshTokenSecret = process.env.JWT_REFRESH_SECRET!;
  }
  
  generateTokenPair(payload: Omit<TokenPayload, 'tokenType'>): {
    accessToken: string;
    refreshToken: string;
    expiresIn: number;
  } {
    // Generate access token
    const accessToken = jwt.sign(
      { ...payload, tokenType: 'access' },
      this.accessTokenSecret,
      {
        expiresIn: this.accessTokenExpiry,
        issuer: process.env.APP_NAME,
        audience: 'api',
        subject: payload.userId
      }
    );
    
    // Generate refresh token (less payload for security)
    const refreshToken = jwt.sign(
      { 
        userId: payload.userId, 
        sessionId: payload.sessionId,
        tokenType: 'refresh'
      },
      this.refreshTokenSecret,
      {
        expiresIn: this.refreshTokenExpiry,
        issuer: process.env.APP_NAME,
        audience: 'refresh',
        subject: payload.userId
      }
    );
    
    return {
      accessToken,
      refreshToken,
      expiresIn: 15 * 60 // 15 minutes in seconds
    };
  }
  
  async verifyAccessToken(token: string): Promise<TokenPayload> {
    try {
      const decoded = jwt.verify(token, this.accessTokenSecret, {
        issuer: process.env.APP_NAME,
        audience: 'api'
      }) as TokenPayload;
      
      if (decoded.tokenType !== 'access') {
        throw new Error('Invalid token type');
      }
      
      // Verify session is still active
      const session = await this.sessionService.findById(decoded.sessionId);
      if (!session || session.isExpired()) {
        throw new Error('Session expired');
      }
      
      return decoded;
    } catch (error) {
      throw new UnauthorizedError('Invalid access token');
    }
  }
  
  async verifyRefreshToken(token: string): Promise<{ userId: string; sessionId: string }> {
    try {
      const decoded = jwt.verify(token, this.refreshTokenSecret, {
        issuer: process.env.APP_NAME,
        audience: 'refresh'
      }) as any;
      
      if (decoded.tokenType !== 'refresh') {
        throw new Error('Invalid token type');
      }
      
      // Verify session and user
      const session = await this.sessionService.findById(decoded.sessionId);
      if (!session || session.isExpired()) {
        throw new Error('Session expired');
      }
      
      const user = await this.userService.findById(decoded.userId);
      if (!user || !user.isActive) {
        throw new Error('User inactive');
      }
      
      return { userId: decoded.userId, sessionId: decoded.sessionId };
    } catch (error) {
      throw new UnauthorizedError('Invalid refresh token');
    }
  }
  
  async refreshTokens(refreshToken: string): Promise<{
    accessToken: string;
    refreshToken: string;
    expiresIn: number;
  }> {
    const { userId, sessionId } = await this.verifyRefreshToken(refreshToken);
    
    // Load fresh user data
    const user = await this.userService.findByIdWithRoles(userId);
    
    // Generate new token pair
    const tokens = this.generateTokenPair({
      userId: user.id,
      email: user.email,
      roles: user.roles.map(r => r.name),
      permissions: user.getAllPermissions(),
      sessionId
    });
    
    // Update session last used
    await this.sessionService.updateLastUsed(sessionId);
    
    return tokens;
  }
  
  async revokeSession(sessionId: string): Promise<void> {
    await this.sessionService.revoke(sessionId);
  }
  
  async revokeAllUserSessions(userId: string): Promise<void> {
    await this.sessionService.revokeAllForUser(userId);
  }
}

// Authentication middleware
class AuthenticationMiddleware {
  constructor(private jwtService: JWTService) {}
  
  authenticate() {
    return async (req: any, res: any, next: any) => {
      try {
        const authHeader = req.headers.authorization;
        if (!authHeader?.startsWith('Bearer ')) {
          throw new UnauthorizedError('Missing or invalid authorization header');
        }
        
        const token = authHeader.slice(7);
        const payload = await this.jwtService.verifyAccessToken(token);
        
        // Attach user to request
        req.user = {
          id: payload.userId,
          email: payload.email,
          roles: payload.roles,
          permissions: payload.permissions,
          sessionId: payload.sessionId
        };
        
        next();
      } catch (error) {
        if (error instanceof UnauthorizedError) {
          return res.status(401).json({
            success: false,
            errors: [{
              code: 'UNAUTHORIZED',
              message: error.message
            }]
          });
        }
        
        return res.status(500).json({
          success: false,
          errors: [{
            code: 'INTERNAL_SERVER_ERROR',
            message: 'Authentication error'
          }]
        });
      }
    };
  }
  
  requirePermission(permission: string) {
    return (req: any, res: any, next: any) => {
      if (!req.user) {
        return res.status(401).json({
          success: false,
          errors: [{ code: 'UNAUTHORIZED', message: 'Authentication required' }]
        });
      }
      
      if (!req.user.permissions.includes(permission)) {
        return res.status(403).json({
          success: false,
          errors: [{
            code: 'INSUFFICIENT_PERMISSIONS',
            message: `Permission required: ${permission}`
          }]
        });
      }
      
      next();
    };
  }
  
  requireRole(role: string) {
    return (req: any, res: any, next: any) => {
      if (!req.user) {
        return res.status(401).json({
          success: false,
          errors: [{ code: 'UNAUTHORIZED', message: 'Authentication required' }]
        });
      }
      
      if (!req.user.roles.includes(role)) {
        return res.status(403).json({
          success: false,
          errors: [{
            code: 'INSUFFICIENT_PERMISSIONS',
            message: `Role required: ${role}`
          }]
        });
      }
      
      next();
    };
  }
}
```

## Database Integration Patterns

### Repository Pattern Implementation

```typescript
// Universal repository interface
interface BaseRepository<T, ID = string> {
  findById(id: ID): Promise<T | null>;
  findMany(options?: QueryOptions): Promise<PaginatedResult<T>>;
  create(entity: CreateEntity<T>): Promise<T>;
  update(id: ID, updates: UpdateEntity<T>): Promise<T>;
  delete(id: ID): Promise<void>;
  
  // Batch operations
  createMany(entities: CreateEntity<T>[]): Promise<T[]>;
  updateMany(filter: QueryFilter<T>, updates: UpdateEntity<T>): Promise<number>;
  deleteMany(filter: QueryFilter<T>): Promise<number>;
  
  // Query operations
  findBy(filter: QueryFilter<T>, options?: QueryOptions): Promise<PaginatedResult<T>>;
  count(filter?: QueryFilter<T>): Promise<number>;
  exists(filter: QueryFilter<T>): Promise<boolean>;
}

// PostgreSQL implementation with Prisma
class PostgreSQLUserRepository implements BaseRepository<User> {
  constructor(private prisma: PrismaClient) {}
  
  async findById(id: string): Promise<User | null> {
    return await this.prisma.user.findUnique({
      where: { id },
      include: {
        roles: true,
        profile: true
      }
    });
  }
  
  async findMany(options: QueryOptions = {}): Promise<PaginatedResult<User>> {
    const {
      pagination = { page: 1, limit: 20 },
      filters = {},
      sorting = [{ field: 'createdAt', direction: 'DESC' }],
      include = []
    } = options;
    
    const skip = (pagination.page - 1) * pagination.limit;
    
    const [items, total] = await Promise.all([
      this.prisma.user.findMany({
        where: this.buildWhereClause(filters),
        orderBy: this.buildOrderByClause(sorting),
        skip,
        take: pagination.limit,
        include: this.buildIncludeClause(include)
      }),
      this.prisma.user.count({
        where: this.buildWhereClause(filters)
      })
    ]);
    
    return {
      items,
      total,
      page: pagination.page,
      limit: pagination.limit,
      hasMore: skip + items.length < total
    };
  }
  
  async create(userData: CreateUser): Promise<User> {
    return await this.prisma.user.create({
      data: {
        ...userData,
        id: generateId(),
        createdAt: new Date(),
        updatedAt: new Date()
      },
      include: {
        roles: true,
        profile: true
      }
    });
  }
  
  async update(id: string, updates: Partial<User>): Promise<User> {
    return await this.prisma.user.update({
      where: { id },
      data: {
        ...updates,
        updatedAt: new Date()
      },
      include: {
        roles: true,
        profile: true
      }
    });
  }
  
  async delete(id: string): Promise<void> {
    await this.prisma.user.delete({
      where: { id }
    });
  }
  
  private buildWhereClause(filters: QueryFilter<User>): any {
    const where: any = {};
    
    for (const [field, value] of Object.entries(filters)) {
      if (typeof value === 'object' && value !== null) {
        // Handle query operators
        if ('$eq' in value) where[field] = value.$eq;
        if ('$ne' in value) where[field] = { not: value.$ne };
        if ('$in' in value) where[field] = { in: value.$in };
        if ('$nin' in value) where[field] = { notIn: value.$nin };
        if ('$gt' in value) where[field] = { gt: value.$gt };
        if ('$gte' in value) where[field] = { gte: value.$gte };
        if ('$lt' in value) where[field] = { lt: value.$lt };
        if ('$lte' in value) where[field] = { lte: value.$lte };
        if ('$contains' in value) where[field] = { contains: value.$contains, mode: 'insensitive' };
      } else {
        where[field] = value;
      }
    }
    
    return where;
  }
  
  private buildOrderByClause(sorting: SortOption[]): any[] {
    return sorting.map(sort => ({
      [sort.field]: sort.direction.toLowerCase()
    }));
  }
  
  private buildIncludeClause(include: string[]): any {
    const includeClause: any = {};
    
    for (const relation of include) {
      includeClause[relation] = true;
    }
    
    return includeClause;
  }
}

// MongoDB implementation with Mongoose
class MongoUserRepository implements BaseRepository<User> {
  constructor(private userModel: Model<User>) {}
  
  async findById(id: string): Promise<User | null> {
    return await this.userModel
      .findById(id)
      .populate('roles')
      .populate('profile')
      .exec();
  }
  
  async findMany(options: QueryOptions = {}): Promise<PaginatedResult<User>> {
    const {
      pagination = { page: 1, limit: 20 },
      filters = {},
      sorting = [{ field: 'createdAt', direction: 'DESC' }],
      include = []
    } = options;
    
    const skip = (pagination.page - 1) * pagination.limit;
    
    let query = this.userModel.find(this.buildQuery(filters));
    
    // Apply sorting
    const sortObj: any = {};
    sorting.forEach(sort => {
      sortObj[sort.field] = sort.direction === 'DESC' ? -1 : 1;
    });
    query = query.sort(sortObj);
    
    // Apply pagination
    query = query.skip(skip).limit(pagination.limit);
    
    // Apply population
    include.forEach(relation => {
      query = query.populate(relation);
    });
    
    const [items, total] = await Promise.all([
      query.exec(),
      this.userModel.countDocuments(this.buildQuery(filters))
    ]);
    
    return {
      items,
      total,
      page: pagination.page,
      limit: pagination.limit,
      hasMore: skip + items.length < total
    };
  }
  
  private buildQuery(filters: QueryFilter<User>): any {
    const query: any = {};
    
    for (const [field, value] of Object.entries(filters)) {
      if (typeof value === 'object' && value !== null) {
        // Handle query operators
        if ('$eq' in value) query[field] = value.$eq;
        if ('$ne' in value) query[field] = { $ne: value.$ne };
        if ('$in' in value) query[field] = { $in: value.$in };
        if ('$nin' in value) query[field] = { $nin: value.$nin };
        if ('$gt' in value) query[field] = { $gt: value.$gt };
        if ('$gte' in value) query[field] = { $gte: value.$gte };
        if ('$lt' in value) query[field] = { $lt: value.$lt };
        if ('$lte' in value) query[field] = { $lte: value.$lte };
        if ('$contains' in value) query[field] = { $regex: value.$contains, $options: 'i' };
      } else {
        query[field] = value;
      }
    }
    
    return query;
  }
}
```

## Performance & Caching Patterns

### Redis Caching Implementation

```typescript
// Complete caching service
class CachingService {
  constructor(
    private redisClient: Redis,
    private defaultTTL: number = 3600 // 1 hour
  ) {}
  
  async get<T>(key: string): Promise<T | null> {
    try {
      const cached = await this.redisClient.get(key);
      if (!cached) return null;
      
      return JSON.parse(cached);
    } catch (error) {
      console.error('Cache get error:', error);
      return null;
    }
  }
  
  async set<T>(key: string, value: T, ttl: number = this.defaultTTL): Promise<void> {
    try {
      await this.redisClient.setex(key, ttl, JSON.stringify(value));
    } catch (error) {
      console.error('Cache set error:', error);
    }
  }
  
  async del(key: string): Promise<void> {
    try {
      await this.redisClient.del(key);
    } catch (error) {
      console.error('Cache delete error:', error);
    }
  }
  
  async invalidatePattern(pattern: string): Promise<void> {
    try {
      const keys = await this.redisClient.keys(pattern);
      if (keys.length > 0) {
        await this.redisClient.del(...keys);
      }
    } catch (error) {
      console.error('Cache pattern invalidation error:', error);
    }
  }
  
  // Cache-aside pattern
  async getOrSet<T>(
    key: string,
    fetcher: () => Promise<T>,
    ttl: number = this.defaultTTL
  ): Promise<T> {
    // Try to get from cache first
    let cached = await this.get<T>(key);
    if (cached) return cached;
    
    // If not in cache, fetch from source
    const value = await fetcher();
    
    // Set in cache for future requests
    await this.set(key, value, ttl);
    
    return value;
  }
  
  // Write-through pattern
  async setAndCache<T>(
    key: string,
    value: T,
    persister: (value: T) => Promise<T>,
    ttl: number = this.defaultTTL
  ): Promise<T> {
    // Persist to database first
    const persistedValue = await persister(value);
    
    // Then cache the result
    await this.set(key, persistedValue, ttl);
    
    return persistedValue;
  }
}

// Cached repository decorator
class CachedUserRepository implements BaseRepository<User> {
  constructor(
    private baseRepository: BaseRepository<User>,
    private cache: CachingService
  ) {}
  
  async findById(id: string): Promise<User | null> {
    const cacheKey = `user:${id}`;
    
    return await this.cache.getOrSet(
      cacheKey,
      () => this.baseRepository.findById(id),
      3600 // 1 hour TTL
    );
  }
  
  async findMany(options: QueryOptions = {}): Promise<PaginatedResult<User>> {
    // Create cache key from query options
    const cacheKey = `users:${this.hashQueryOptions(options)}`;
    
    return await this.cache.getOrSet(
      cacheKey,
      () => this.baseRepository.findMany(options),
      900 // 15 minutes TTL for list queries
    );
  }
  
  async create(userData: CreateUser): Promise<User> {
    const user = await this.baseRepository.create(userData);
    
    // Cache the created user
    await this.cache.set(`user:${user.id}`, user, 3600);
    
    // Invalidate list caches
    await this.cache.invalidatePattern('users:*');
    
    return user;
  }
  
  async update(id: string, updates: Partial<User>): Promise<User> {
    const user = await this.baseRepository.update(id, updates);
    
    // Update cache with new data
    await this.cache.set(`user:${id}`, user, 3600);
    
    // Invalidate list caches
    await this.cache.invalidatePattern('users:*');
    
    return user;
  }
  
  async delete(id: string): Promise<void> {
    await this.baseRepository.delete(id);
    
    // Remove from cache
    await this.cache.del(`user:${id}`);
    
    // Invalidate list caches
    await this.cache.invalidatePattern('users:*');
  }
  
  private hashQueryOptions(options: QueryOptions): string {
    return crypto
      .createHash('md5')
      .update(JSON.stringify(options))
      .digest('hex');
  }
}
```

---

*This document provides complete implementation patterns. For framework-specific examples and additional patterns, see the [Backend Examples](../examples/backend/) directory.*