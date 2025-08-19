# Compliance Frameworks Quick Reference

Essential compliance patterns for AI tools to automatically apply during code generation and infrastructure provisioning.

## Quick Compliance Checklists

### SOC 2 Type II Essentials
- **Access Controls**: MFA for privileged users, quarterly access reviews, documented justifications
- **Change Management**: Approval workflows, automated rollback plans, audit trails
- **System Monitoring**: 99.9% uptime targets, automated alerting, compliance reporting
- **Risk Management**: Asset-based risk assessments, mitigation controls, regular reviews

### GDPR Core Requirements  
- **Data Processing**: Legal basis verification, data minimization, pseudonymization
- **Subject Rights**: Automated erasure (30-day SLA), data portability (JSON format), consent withdrawal
- **Consent Management**: Granular consent tracking, withdrawal mechanisms, audit logs
- **Breach Response**: 72-hour notification timelines, risk assessment protocols

### ISO 27001 Key Controls
- **Information Security Policies** (A.5): Document security policies, annual reviews
- **Access Control** (A.9): User provisioning/deprovisioning, privileged access management
- **Asset Management** (A.8): Asset inventory, ownership assignment, acceptable use
- **Risk Treatment**: Risk assessment methodology, treatment plans, residual risk acceptance

### HIPAA Critical Safeguards
- **PHI Protection**: Minimum necessary standard, encryption at rest/transit, audit logging  
- **Breach Management**: Risk assessment, notification workflows (60-day deadline)
- **Access Controls**: Role-based access, authentication logs, authorization tracking
- **Administrative Safeguards**: Security officer, workforce training, incident procedures

### PCI DSS Requirements
- **Cardholder Data**: Strong encryption, no CVV/PIN storage, secure transmission (TLS 1.2+)
- **Access Control**: Business need-to-know restrictions, unique user IDs, regular reviews
- **Network Security**: Firewall configurations, network segmentation, vulnerability scanning
- **Monitoring**: Real-time CHD access logging, security event monitoring, quarterly assessments

## Automated Compliance Patterns

### Framework Auto-Detection
```javascript
function detectComplianceRequirements(context) {
  const requirements = [];
  if (context.handlesPaymentData) requirements.push('PCIDSS');
  if (context.handlesHealthData) requirements.push('HIPAA');
  if (context.handlesEUPersonalData) requirements.push('GDPR');
  if (context.isEnterpriseApplication) requirements.push('SOC2', 'ISO27001');
  return requirements;
}
```

### Essential Compliance Controls
```javascript
// Auto-apply compliance controls during code generation
const complianceControls = {
  auditLogging: true,         // All sensitive operations
  dataProtection: true,       // PII/PHI handling  
  accessControls: true,       // Authorization checks
  encryptionAtRest: true,     // Sensitive data storage
  encryptionInTransit: true,  // Data transmission
  retentionPolicies: true,    // Automated data cleanup
  consentManagement: true,    // GDPR compliance
  breachDetection: true,      // Security monitoring
  changeApproval: true,       // SOC2 change management
  backupValidation: true      // Business continuity
};
```

### Compliance Monitoring Dashboard
```javascript
class ComplianceMonitor {
  async checkCompliance() {
    return {
      soc2: await this.checkSOC2Compliance(),
      gdpr: await this.checkGDPRCompliance(), 
      iso27001: await this.checkISO27001Compliance(),
      hipaa: await this.checkHIPAACompliance(),
      pcidss: await this.checkPCIDSSCompliance()
    };
  }
}
```

## AI Tool Integration Rules

**Automatic Application During Code Generation:**
1. **Detect compliance scope** from data types and business context
2. **Apply security controls** based on framework requirements  
3. **Generate audit trails** for all sensitive operations
4. **Implement data protection** patterns for PII/PHI
5. **Add monitoring/alerting** for compliance violations
6. **Include documentation** for auditor evidence
7. **Configure retention policies** and automated cleanup
8. **Enable consent mechanisms** for GDPR compliance

**Quick Validation Checks:**
- Payment data handling → PCI DSS controls required
- Health information → HIPAA safeguards required  
- EU personal data → GDPR rights implementation required
- Enterprise application → SOC2/ISO27001 controls required
- High-risk operations → Additional approval workflows required

## Cross-References

**For detailed compliance implementation guides:**
- SOC 2 Type II procedures: `/docs/compliance/soc2-implementation-guide.md`
- GDPR privacy by design: `/docs/compliance/gdpr-privacy-by-design.md`  
- ISO 27001 ISMS setup: `/docs/compliance/iso27001-isms-guide.md`
- HIPAA safeguards: `/docs/compliance/hipaa-safeguards-guide.md`
- PCI DSS requirements: `/docs/compliance/pcidss-requirements-guide.md`
- Risk management: `/docs/compliance/risk-management-framework.md`
- Audit evidence: `/docs/compliance/audit-evidence-collection.md`
- Compliance monitoring: `/docs/compliance/continuous-monitoring-setup.md`

**Integration with other security patterns:**
- Use with `security-essentials.md` for comprehensive security
- Apply with `vulnerability-prevention.md` for secure coding
- Combine with `access-control-patterns.md` for authorization