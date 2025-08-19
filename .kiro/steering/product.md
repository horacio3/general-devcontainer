---
inclusion: always
---

# Product Overview

## Product Purpose

**Accelerate Upload** - Secure multi-tenant file upload SPA enabling Caylent customers to upload SQL files for database migration assessments through JWT magic links.

## Target Users

**Primary Users**
- **Caylent customers** receiving magic links for file uploads
- **Customer Success Associates (CSAs)** generating magic links
- **Caylent technical teams** processing uploaded files

**User Personas**
- **Database Administrator** - Uploads schema/data files for migration analysis
- **Developer** - Uploads application SQL files for compatibility assessment  
- **Project Manager** - Coordinates file upload process with team

## Key Features

**Core Functionality**
- **Magic Link Authentication** - JWT tokens with 1-hour expiry
- **Drag & Drop Upload** - Uppy dashboard with progress tracking
- **File Type Validation** - Server/client validation for `.sql`, `.cs`, `.java`, `.py`
- **Customer Isolation** - Files uploaded to `bucket/customerId/*`
- **Direct S3 Upload** - Pre-signed URLs bypass Lambda for performance

**Security Features**
- **Token-based Access** - No persistent user accounts needed
- **CORS Protection** - S3 buckets locked to SPA domain
- **Customer Scoping** - Each customer can only access their files
- **File Validation** - Prevent malicious file uploads

## Business Objectives

**Primary Goals**
- **Streamline Assessment Process** - Reduce friction in file collection
- **Ensure Security** - Customer data isolation and validation
- **Scale Operations** - Handle multiple concurrent customers
- **Minimize Support** - Self-service upload with clear instructions

**Success Metrics**
- Upload success rate > 95%
- Customer satisfaction with upload process
- Reduction in manual file collection effort
- Zero data leakage incidents

## Product Constraints

**Technical Constraints**
- **Serverless Architecture** - AWS Lambda + S3 only
- **No Database** - Stateless design with JWT tokens
- **File Size Limits** - Configurable per deployment
- **Browser Compatibility** - Modern browsers with File API support

**Security Constraints**
- **No Persistent Sessions** - Magic links only
- **Customer Data Isolation** - Strict S3 path separation
- **Token Expiry** - Maximum 1-hour validity
- **File Type Restrictions** - Whitelist approach only

**Business Constraints**
- **Cost Optimization** - Minimize AWS costs through efficient architecture
- **Compliance** - Support SOC2/security audit requirements
- **Scalability** - Support growth without major rearchitecture

## User Journey

1. **CSA generates magic link** for customer via backend API
2. **Customer receives link** (email/Slack/direct sharing)
3. **Customer visits SPA** - JWT validates automatically
4. **File selection** - Drag/drop or file browser with validation
5. **Upload progress** - Real-time feedback via Uppy dashboard
6. **Upload completion** - Success confirmation with file list
7. **Token expiry** - Graceful session timeout handling

## Integration Points

**Internal Systems**
- **Caylent CRM** - Customer identification for magic link generation
- **Assessment Pipeline** - Processing uploaded files
- **Notification System** - Upload completion alerts

**External Dependencies**
- **AWS S3** - File storage and retrieval
- **CloudFront** - Static site hosting and CDN
- **API Gateway** - Backend API routing