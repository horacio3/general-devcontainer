# Platform API Design Patterns

Complete implementation guide for platform APIs with RESTful and GraphQL patterns.

## RESTful Platform APIs

### Core Resource Management Interface

```typescript
// Complete PlatformResourceAPI implementation
interface PlatformResourceAPI {
  // Standard CRUD operations
  create<T>(resource: CreateResource<T>): Promise<T>;
  get<T>(id: string): Promise<T>;
  list<T>(filters?: ResourceFilters): Promise<PaginatedResponse<T>>;
  update<T>(id: string, updates: Partial<T>): Promise<T>;
  delete(id: string): Promise<void>;
  
  // Platform-specific operations
  provision(id: string): Promise<ProvisioningResult>;
  deprovision(id: string): Promise<void>;
  scale(id: string, scaling: ScalingConfig): Promise<void>;
  health(id: string): Promise<HealthStatus>;
}

// Example: Environment API Implementation
class EnvironmentAPI implements PlatformResourceAPI {
  async create(env: CreateEnvironment): Promise<Environment> {
    // Validate request
    const validation = await this.validateEnvironmentRequest(env);
    if (!validation.valid) {
      throw new ValidationError(validation.errors);
    }
    
    // Apply golden path defaults
    const config = await this.applyGoldenPathDefaults(env);
    
    // Provision infrastructure
    const provisioningJob = await this.startProvisioning(config);
    
    // Return immediately with job reference
    return {
      id: config.id,
      status: 'provisioning',
      jobId: provisioningJob.id,
      estimatedCompletion: provisioningJob.estimatedCompletion
    };
  }
  
  async provision(id: string): Promise<ProvisioningResult> {
    const template = await this.getGoldenPathTemplate(id);
    const result = await this.infrastructureOrchestrator.provision(template);
    
    // Configure monitoring and observability
    await this.setupMonitoring(id, result.resources);
    await this.setupLogging(id, result.resources);
    await this.setupAlerting(id, result.resources);
    
    return result;
  }
  
  private async validateEnvironmentRequest(env: CreateEnvironment): Promise<ValidationResult> {
    const errors: string[] = [];
    
    // Name validation
    if (!env.name?.match(/^[a-z][a-z0-9-]*[a-z0-9]$/)) {
      errors.push('Name must be lowercase alphanumeric with hyphens');
    }
    
    // Stage validation
    if (!['development', 'staging', 'production'].includes(env.stage)) {
      errors.push('Stage must be development, staging, or production');
    }
    
    // Resource validation
    if (env.compute?.instanceType && !this.isValidInstanceType(env.compute.instanceType)) {
      errors.push('Invalid instance type');
    }
    
    // Policy validation
    const policyResult = await this.policyEngine.validate(env);
    if (!policyResult.valid) {
      errors.push(...policyResult.violations);
    }
    
    return {
      valid: errors.length === 0,
      errors
    };
  }
  
  private async applyGoldenPathDefaults(env: CreateEnvironment): Promise<EnvironmentConfig> {
    const goldenPath = await this.getGoldenPathConfig(env.stage);
    
    return {
      ...env,
      // Apply defaults
      compute: {
        instanceType: env.compute?.instanceType || goldenPath.defaultInstanceType,
        minCapacity: env.compute?.minCapacity || goldenPath.minCapacity,
        maxCapacity: env.compute?.maxCapacity || goldenPath.maxCapacity,
        autoScaling: true
      },
      networking: {
        vpcCidr: env.networking?.vpcCidr || goldenPath.vpcCidr,
        enableNatGateway: env.stage === 'production',
        enableVpnAccess: env.stage !== 'production'
      },
      monitoring: {
        enabled: true,
        retentionDays: goldenPath.logRetentionDays,
        alerting: env.stage === 'production'
      },
      security: {
        encryptionAtRest: true,
        encryptionInTransit: true,
        enableWaf: env.stage === 'production',
        requireMfa: env.stage === 'production'
      },
      backup: {
        enabled: true,
        retentionDays: goldenPath.backupRetentionDays,
        crossRegionReplication: env.stage === 'production'
      }
    };
  }
}
```

### Async Operations with Status Tracking

```typescript
// Complete AsyncOperation implementation
interface AsyncOperation {
  id: string;
  type: string;
  status: 'pending' | 'running' | 'completed' | 'failed';
  progress?: number;
  message?: string;
  result?: any;
  error?: string;
  createdAt: Date;
  updatedAt: Date;
  estimatedCompletion?: Date;
  steps?: OperationStep[];
}

interface OperationStep {
  id: string;
  name: string;
  status: 'pending' | 'running' | 'completed' | 'failed';
  startedAt?: Date;
  completedAt?: Date;
  message?: string;
  error?: string;
}

class PlatformJobManager {
  async trackOperation<T>(
    operation: () => Promise<T>,
    metadata: OperationMetadata
  ): Promise<AsyncOperation> {
    const job = await this.createJob(metadata);
    
    // Execute operation asynchronously
    this.executeAsync(job.id, operation);
    
    return job;
  }
  
  async getJobStatus(jobId: string): Promise<AsyncOperation> {
    return await this.jobStore.get(jobId);
  }
  
  async streamJobUpdates(jobId: string): AsyncGenerator<AsyncOperation> {
    const subscription = this.jobUpdates.subscribe(jobId);
    
    try {
      for await (const update of subscription) {
        yield update;
      }
    } finally {
      subscription.close();
    }
  }
  
  private async executeAsync<T>(
    jobId: string,
    operation: () => Promise<T>
  ): Promise<void> {
    try {
      await this.updateJobStatus(jobId, 'running');
      
      // Execute with progress tracking
      const result = await this.executeWithProgress(jobId, operation);
      
      await this.updateJobStatus(jobId, 'completed', { result });
      await this.notifyCompletion(jobId, result);
      
    } catch (error) {
      await this.updateJobStatus(jobId, 'failed', { error: error.message });
      await this.notifyFailure(jobId, error);
    }
  }
  
  private async executeWithProgress<T>(
    jobId: string,
    operation: () => Promise<T>
  ): Promise<T> {
    // Create progress tracker
    const progressTracker = new ProgressTracker(jobId, this.updateJobProgress.bind(this));
    
    // Inject progress tracker into operation context
    const contextualOperation = () => {
      return operation.call({ progress: progressTracker });
    };
    
    return await contextualOperation();
  }
  
  private async updateJobProgress(jobId: string, progress: number, message?: string): Promise<void> {
    await this.jobStore.update(jobId, {
      progress,
      message,
      updatedAt: new Date()
    });
    
    // Emit update event
    this.jobUpdates.emit(jobId, await this.jobStore.get(jobId));
  }
}

// Example usage in environment provisioning
class EnvironmentProvisioner {
  async provisionEnvironment(config: EnvironmentConfig): Promise<Environment> {
    const steps = [
      { name: 'Validate Configuration', weight: 5 },
      { name: 'Create VPC', weight: 15 },
      { name: 'Setup Security Groups', weight: 10 },
      { name: 'Provision Compute Resources', weight: 30 },
      { name: 'Configure Database', weight: 20 },
      { name: 'Setup Monitoring', weight: 10 },
      { name: 'Finalize Environment', weight: 10 }
    ];
    
    const progress = this.context.progress;
    let currentProgress = 0;
    
    for (const step of steps) {
      progress.update(currentProgress, `Starting: ${step.name}`);
      
      await this.executeStep(step.name, config);
      
      currentProgress += step.weight;
      progress.update(currentProgress, `Completed: ${step.name}`);
    }
    
    progress.update(100, 'Environment provisioning completed');
    
    return await this.getEnvironment(config.id);
  }
}
```

## GraphQL Platform API

### Unified Schema Design

```graphql
# Complete GraphQL schema for platform resources
scalar DateTime
scalar JSON

type Platform {
  environments(
    stage: Stage
    owner: String
    limit: Int = 20
    offset: Int = 0
  ): EnvironmentConnection!
  
  services(
    environmentId: ID
    status: ServiceStatus
    limit: Int = 20
    offset: Int = 0
  ): ServiceConnection!
  
  databases(
    environmentId: ID
    type: DatabaseType
    limit: Int = 20
    offset: Int = 0
  ): DatabaseConnection!
  
  jobs(
    type: JobType
    status: JobStatus
    limit: Int = 20
    offset: Int = 0
  ): JobConnection!
  
  monitoring: MonitoringDashboard
  metrics(query: String!, timeRange: TimeRange!): MetricsResult!
}

type Environment {
  id: ID!
  name: String!
  stage: Stage!
  status: EnvironmentStatus!
  owner: User!
  resources: [Resource!]!
  services: [Service!]!
  databases: [Database!]!
  createdAt: DateTime!
  updatedAt: DateTime!
  
  # Cost and usage metrics
  costMetrics(timeRange: TimeRange!): CostMetrics!
  usageMetrics(timeRange: TimeRange!): UsageMetrics!
  
  # Resource management
  provision: ProvisioningJob
  deprovision: DeprovisioningJob
  scale(replicas: Int!): ScalingJob
  
  # Policy compliance
  complianceStatus: ComplianceStatus!
  securityScan: SecurityScanResult
}

type Service {
  id: ID!
  name: String!
  version: String!
  environment: Environment!
  template: ServiceTemplate!
  status: ServiceStatus!
  health: HealthStatus!
  
  # Configuration
  configuration: ServiceConfiguration!
  secrets: [Secret!]!
  
  # Deployment management
  deploy(version: String!, rolloutStrategy: RolloutStrategy): DeploymentJob!
  rollback(version: String!): DeploymentJob!
  scale(replicas: Int!): ScalingJob!
  
  # Observability
  metrics(timeRange: TimeRange!): ServiceMetrics!
  logs(
    level: LogLevel
    limit: Int = 100
    since: DateTime
    query: String
  ): [LogEntry!]!
  traces(
    limit: Int = 100
    since: DateTime
    operation: String
  ): [TraceEntry!]!
  
  # Dependencies
  dependencies: [ServiceDependency!]!
  dependents: [Service!]!
}

type Database {
  id: ID!
  name: String!
  type: DatabaseType!
  version: String!
  environment: Environment!
  status: DatabaseStatus!
  
  # Configuration
  configuration: DatabaseConfiguration!
  connectionInfo: DatabaseConnectionInfo!
  
  # Backup and restore
  backups: [Backup!]!
  backup: BackupJob!
  restore(backupId: ID!): RestoreJob!
  
  # Monitoring
  metrics(timeRange: TimeRange!): DatabaseMetrics!
  slowQueries(limit: Int = 10): [SlowQuery!]!
}

# Job types for async operations
union Job = ProvisioningJob | DeploymentJob | ScalingJob | BackupJob | RestoreJob

type ProvisioningJob implements AsyncJob {
  id: ID!
  type: JobType!
  status: JobStatus!
  progress: Int!
  message: String
  createdAt: DateTime!
  updatedAt: DateTime!
  estimatedCompletion: DateTime
  
  # Provisioning-specific fields
  resourceType: ResourceType!
  resourceId: ID!
  infraConfiguration: JSON!
  steps: [ProvisioningStep!]!
}

type DeploymentJob implements AsyncJob {
  id: ID!
  type: JobType!
  status: JobStatus!
  progress: Int!
  message: String
  createdAt: DateTime!
  updatedAt: DateTime!
  estimatedCompletion: DateTime
  
  # Deployment-specific fields
  serviceId: ID!
  fromVersion: String
  toVersion: String!
  rolloutStrategy: RolloutStrategy!
  deploymentSteps: [DeploymentStep!]!
}

# Self-service mutations
type Mutation {
  # Environment management
  createEnvironment(input: CreateEnvironmentInput!): EnvironmentMutationResult!
  updateEnvironment(id: ID!, input: UpdateEnvironmentInput!): EnvironmentMutationResult!
  deleteEnvironment(id: ID!): DeleteMutationResult!
  
  # Service management
  createService(input: CreateServiceInput!): ServiceMutationResult!
  updateService(id: ID!, input: UpdateServiceInput!): ServiceMutationResult!
  deployService(id: ID!, input: DeployServiceInput!): DeploymentJob!
  scaleService(id: ID!, replicas: Int!): ScalingJob!
  deleteService(id: ID!): DeleteMutationResult!
  
  # Database management
  createDatabase(input: CreateDatabaseInput!): DatabaseMutationResult!
  updateDatabase(id: ID!, input: UpdateDatabaseInput!): DatabaseMutationResult!
  backupDatabase(id: ID!): BackupJob!
  restoreDatabase(id: ID!, backupId: ID!): RestoreJob!
  deleteDatabase(id: ID!): DeleteMutationResult!
  
  # Secret management
  createSecret(input: CreateSecretInput!): SecretMutationResult!
  updateSecret(id: ID!, input: UpdateSecretInput!): SecretMutationResult!
  deleteSecret(id: ID!): DeleteMutationResult!
  
  # Job management
  cancelJob(id: ID!): Job!
  retryJob(id: ID!): Job!
}

# Subscriptions for real-time updates
type Subscription {
  jobUpdates(jobId: ID!): Job!
  environmentUpdates(environmentId: ID!): Environment!
  serviceUpdates(serviceId: ID!): Service!
  metricsUpdates(query: String!, interval: Int!): MetricsResult!
  alerts(severity: AlertSeverity): Alert!
}

# Input types
input CreateEnvironmentInput {
  name: String!
  stage: Stage!
  region: String!
  compute: ComputeConfigurationInput
  database: DatabaseConfigurationInput
  networking: NetworkingConfigurationInput
  monitoring: MonitoringConfigurationInput
  tags: [TagInput!]
}

input CreateServiceInput {
  name: String!
  environmentId: ID!
  templateId: ID!
  configuration: ServiceConfigurationInput!
  secrets: [SecretReferenceInput!]
  tags: [TagInput!]
}

# Enums
enum Stage {
  DEVELOPMENT
  STAGING
  PRODUCTION
}

enum EnvironmentStatus {
  PROVISIONING
  ACTIVE
  DEPROVISIONING
  FAILED
  SUSPENDED
}

enum ServiceStatus {
  DEPLOYING
  RUNNING
  STOPPED
  FAILED
  SCALING
}

enum JobStatus {
  PENDING
  RUNNING
  COMPLETED
  FAILED
  CANCELLED
}

enum JobType {
  ENVIRONMENT_PROVISIONING
  SERVICE_DEPLOYMENT
  SERVICE_SCALING
  DATABASE_BACKUP
  DATABASE_RESTORE
}
```

### GraphQL Resolvers Implementation

```typescript
// Complete GraphQL resolvers implementation
import { Resolver, Query, Mutation, Subscription, Args, Context } from 'type-graphql';

@Resolver(Platform)
export class PlatformResolver {
  constructor(
    private environmentService: EnvironmentService,
    private serviceService: ServiceService,
    private databaseService: DatabaseService,
    private jobService: JobService,
    private metricsService: MetricsService
  ) {}

  @Query(() => [Environment])
  async environments(
    @Args() args: EnvironmentFilters,
    @Context() context: PlatformContext
  ): Promise<Environment[]> {
    // Apply user permissions
    const userPermissions = await this.getUserPermissions(context.user);
    const filters = this.applyPermissionFilters(args, userPermissions);
    
    return await this.environmentService.findMany(filters);
  }

  @Query(() => [Service])
  async services(
    @Args() args: ServiceFilters,
    @Context() context: PlatformContext
  ): Promise<Service[]> {
    const userPermissions = await this.getUserPermissions(context.user);
    const filters = this.applyPermissionFilters(args, userPermissions);
    
    return await this.serviceService.findMany(filters);
  }

  @Mutation(() => EnvironmentMutationResult)
  async createEnvironment(
    @Args('input') input: CreateEnvironmentInput,
    @Context() context: PlatformContext
  ): Promise<EnvironmentMutationResult> {
    try {
      // Validate permissions
      await this.validateCreateEnvironmentPermissions(context.user, input);
      
      // Apply golden path policies
      const enrichedInput = await this.applyGoldenPathPolicies(input);
      
      // Create environment
      const environment = await this.environmentService.create(enrichedInput, context.user);
      
      return {
        success: true,
        environment,
        errors: []
      };
    } catch (error) {
      return {
        success: false,
        environment: null,
        errors: [{ message: error.message, code: 'CREATION_FAILED' }]
      };
    }
  }

  @Mutation(() => DeploymentJob)
  async deployService(
    @Args('id') serviceId: string,
    @Args('input') input: DeployServiceInput,
    @Context() context: PlatformContext
  ): Promise<DeploymentJob> {
    // Validate permissions
    await this.validateDeploymentPermissions(context.user, serviceId);
    
    // Validate deployment input
    await this.validateDeploymentInput(serviceId, input);
    
    // Start deployment
    return await this.serviceService.deploy(serviceId, input, context.user);
  }

  @Subscription(() => Job, {
    topics: ({ args }) => `job.${args.jobId}`,
    filter: ({ payload, args }) => payload.jobId === args.jobId
  })
  jobUpdates(@Args('jobId') jobId: string): Job {
    return this.jobService.getJobUpdates(jobId);
  }

  private async validateCreateEnvironmentPermissions(
    user: User,
    input: CreateEnvironmentInput
  ): Promise<void> {
    const userRole = await this.getUserRole(user);
    
    // Production environments require admin role
    if (input.stage === Stage.PRODUCTION && !userRole.canCreateProduction) {
      throw new ForbiddenError('Insufficient permissions to create production environment');
    }
    
    // Check resource quotas
    const currentUsage = await this.getResourceUsage(user);
    const quotas = await this.getResourceQuotas(user);
    
    if (currentUsage.environments >= quotas.maxEnvironments) {
      throw new QuotaExceededError('Maximum environment limit reached');
    }
  }

  private async applyGoldenPathPolicies(
    input: CreateEnvironmentInput
  ): Promise<EnrichedEnvironmentInput> {
    const goldenPath = await this.getGoldenPathConfig(input.stage);
    
    return {
      ...input,
      compute: this.applyComputeDefaults(input.compute, goldenPath),
      networking: this.applyNetworkingDefaults(input.networking, goldenPath),
      security: this.applySecurityDefaults(goldenPath),
      monitoring: this.applyMonitoringDefaults(input.monitoring, goldenPath),
      compliance: this.applyComplianceDefaults(goldenPath)
    };
  }
}

@Resolver(Environment)
export class EnvironmentResolver {
  @FieldResolver(() => [Service])
  async services(@Root() environment: Environment): Promise<Service[]> {
    return await this.serviceService.findByEnvironmentId(environment.id);
  }

  @FieldResolver(() => CostMetrics)
  async costMetrics(
    @Root() environment: Environment,
    @Args('timeRange') timeRange: TimeRange
  ): Promise<CostMetrics> {
    return await this.metricsService.getCostMetrics(environment.id, timeRange);
  }

  @FieldResolver(() => ComplianceStatus)
  async complianceStatus(@Root() environment: Environment): Promise<ComplianceStatus> {
    return await this.complianceService.getEnvironmentCompliance(environment.id);
  }
}

@Resolver(Service)
export class ServiceResolver {
  @FieldResolver(() => ServiceMetrics)
  async metrics(
    @Root() service: Service,
    @Args('timeRange') timeRange: TimeRange
  ): Promise<ServiceMetrics> {
    return await this.metricsService.getServiceMetrics(service.id, timeRange);
  }

  @FieldResolver(() => [LogEntry])
  async logs(
    @Root() service: Service,
    @Args() args: LogFilters
  ): Promise<LogEntry[]> {
    return await this.loggingService.getServiceLogs(service.id, args);
  }

  @FieldResolver(() => HealthStatus)
  async health(@Root() service: Service): Promise<HealthStatus> {
    return await this.healthService.getServiceHealth(service.id);
  }
}
```

## API Security Patterns

### Authentication & Authorization

```typescript
// JWT-based authentication middleware
class PlatformAuthenticationMiddleware {
  async authenticate(req: Request): Promise<AuthenticatedUser> {
    const token = this.extractToken(req);
    if (!token) {
      throw new UnauthorizedError('Missing authentication token');
    }

    // Verify JWT token
    const payload = await this.jwtService.verify(token);
    
    // Load user from database
    const user = await this.userService.findById(payload.userId);
    if (!user || !user.isActive) {
      throw new UnauthorizedError('Invalid or inactive user');
    }

    // Check session validity
    const session = await this.sessionService.findById(payload.sessionId);
    if (!session || session.isExpired()) {
      throw new UnauthorizedError('Session expired');
    }

    return {
      id: user.id,
      email: user.email,
      roles: user.roles,
      permissions: user.permissions,
      sessionId: session.id
    };
  }

  private extractToken(req: Request): string | null {
    const authHeader = req.headers.authorization;
    if (!authHeader?.startsWith('Bearer ')) {
      return null;
    }
    return authHeader.slice(7);
  }
}

// Role-based access control
class PlatformAuthorizationService {
  async checkPermission(
    user: AuthenticatedUser,
    resource: string,
    action: string
  ): Promise<boolean> {
    // Check direct permissions
    const directPermission = user.permissions.find(p => 
      p.resource === resource && p.actions.includes(action)
    );
    if (directPermission) return true;

    // Check role-based permissions
    for (const role of user.roles) {
      const rolePermissions = await this.getRolePermissions(role);
      const rolePermission = rolePermissions.find(p => 
        p.resource === resource && p.actions.includes(action)
      );
      if (rolePermission) return true;
    }

    return false;
  }

  async checkResourceOwnership(
    user: AuthenticatedUser,
    resourceType: string,
    resourceId: string
  ): Promise<boolean> {
    const resource = await this.resourceService.findById(resourceType, resourceId);
    if (!resource) return false;

    return resource.owner === user.id || 
           resource.team && user.teams.includes(resource.team);
  }
}
```

### Rate Limiting & API Protection

```typescript
// Rate limiting middleware
class RateLimitingMiddleware {
  constructor(private redisClient: Redis) {}

  async checkRateLimit(
    identifier: string,
    endpoint: string,
    limits: RateLimit
  ): Promise<RateLimitResult> {
    const key = `rate_limit:${identifier}:${endpoint}`;
    const current = await this.redisClient.incr(key);
    
    if (current === 1) {
      await this.redisClient.expire(key, limits.windowSeconds);
    }
    
    const remaining = Math.max(0, limits.maxRequests - current);
    
    return {
      allowed: current <= limits.maxRequests,
      limit: limits.maxRequests,
      remaining,
      resetTime: Date.now() + (limits.windowSeconds * 1000)
    };
  }

  getRateLimits(user: AuthenticatedUser, endpoint: string): RateLimit {
    // Different limits based on user tier
    const baseLimits = this.getBaseLimits(endpoint);
    const userTier = this.getUserTier(user);
    
    return {
      maxRequests: baseLimits.maxRequests * userTier.multiplier,
      windowSeconds: baseLimits.windowSeconds
    };
  }
}

// API versioning and deprecation
class APIVersioningMiddleware {
  async handleVersioning(req: Request): Promise<APIVersion> {
    const version = this.extractVersion(req);
    const supportedVersions = await this.getSupportedVersions();
    
    if (!supportedVersions.includes(version)) {
      throw new UnsupportedVersionError(`API version ${version} is not supported`);
    }
    
    const versionInfo = await this.getVersionInfo(version);
    if (versionInfo.isDeprecated) {
      // Add deprecation warning header
      req.res?.setHeader('X-API-Deprecated', versionInfo.deprecationMessage);
      req.res?.setHeader('X-API-Sunset', versionInfo.sunsetDate);
    }
    
    return versionInfo;
  }
}
```

---

*For more implementation examples, see the [Platform Examples](../examples/) directory.*