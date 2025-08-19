# GDPR Privacy by Design Implementation Guide

## Overview

Comprehensive GDPR compliance implementation focusing on privacy by design principles, data subject rights, and automated compliance workflows.

## Privacy by Design Principles

### Principle 1: Data Protection by Design and by Default

**Privacy Service Implementation:**

```javascript
// GDPR Article 25 - Data Protection by Design
class PrivacyService {
  async processPersonalData(dataSubject, purpose, legalBasis) {
    // Verify legal basis exists
    await this.verifyLegalBasis(dataSubject.id, purpose, legalBasis);
    
    const processing = {
      dataSubjectId: dataSubject.id,
      purpose: purpose,
      legalBasis: legalBasis,
      dataMinimized: true, // Only collect necessary data
      processingStart: new Date().toISOString(),
      retentionPeriod: this.calculateRetention(purpose),
      dataCategories: this.identifyDataCategories(dataSubject.data),
      processors: [], // Third party processors
      transfers: [] // International transfers
    };
    
    // Apply data minimization
    const minimizedData = this.minimizeData(dataSubject.data, purpose);
    
    // Pseudonymization for sensitive processing
    if (this.requiresPseudonymization(purpose)) {
      processing.pseudonymized = true;
      processing.pseudonymKey = await this.generatePseudonymKey();
      minimizedData = this.pseudonymize(minimizedData, processing.pseudonymKey);
    }
    
    await this.logDataProcessing(processing);
    return minimizedData;
  }
  
  // Data minimization implementation
  minimizeData(personalData, purpose) {
    const purposeMapping = {
      'USER_AUTHENTICATION': ['email', 'hashedPassword'],
      'ORDER_PROCESSING': ['name', 'address', 'paymentMethod'],
      'MARKETING': ['email', 'preferences'],
      'ANALYTICS': ['userId', 'sessionData']
    };
    
    const allowedFields = purposeMapping[purpose] || [];
    const minimizedData = {};
    
    for (const field of allowedFields) {
      if (personalData[field]) {
        minimizedData[field] = personalData[field];
      }
    }
    
    return minimizedData;
  }
  
  // Pseudonymization implementation
  async pseudonymize(data, pseudonymKey) {
    const pseudonymizedData = { ...data };
    
    if (data.email) {
      pseudonymizedData.email = await this.pseudonymizeEmail(data.email, pseudonymKey);
    }
    
    if (data.name) {
      pseudonymizedData.name = await this.pseudonymizeName(data.name, pseudonymKey);
    }
    
    return pseudonymizedData;
  }
}
```

### Data Subject Rights Implementation

#### Right to Erasure (Article 17)

```javascript
// GDPR Article 17 - Right to Erasure Implementation
class DataErasureService {
  async handleErasureRequest(dataSubjectId, requestReason) {
    const erasureRequest = {
      dataSubjectId: dataSubjectId,
      requestDate: new Date().toISOString(),
      reason: requestReason,
      status: 'RECEIVED',
      processingDeadline: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000) // 30 days
    };
    
    // Verify if erasure is applicable
    const legalObligations = await this.checkLegalObligations(dataSubjectId);
    const legitimateInterests = await this.checkLegitimateInterests(dataSubjectId);
    
    if (legalObligations.length > 0 || legitimateInterests.length > 0) {
      erasureRequest.status = 'REJECTED';
      erasureRequest.rejectionReason = 'Legal obligations or legitimate interests exist';
    } else {
      // Proceed with erasure
      await this.executeDataErasure(dataSubjectId);
      erasureRequest.status = 'COMPLETED';
      erasureRequest.completedAt = new Date().toISOString();
    }
    
    await this.storeErasureRequest(erasureRequest);
    await this.notifyDataSubject(dataSubjectId, erasureRequest);
    
    return erasureRequest;
  }
  
  async executeDataErasure(dataSubjectId) {
    const erasureTasks = [
      this.eraseFromUserDatabase(dataSubjectId),
      this.eraseFromAnalyticsData(dataSubjectId),
      this.eraseFromBackupSystems(dataSubjectId),
      this.eraseFromThirdPartyProcessors(dataSubjectId),
      this.eraseFromLogFiles(dataSubjectId)
    ];
    
    const results = await Promise.allSettled(erasureTasks);
    
    // Log any failures for manual remediation
    const failures = results.filter(r => r.status === 'rejected');
    if (failures.length > 0) {
      await this.logErasureFailures(dataSubjectId, failures);
    }
    
    return results;
  }
}
```

#### Right to Data Portability (Article 20)

```javascript
// GDPR Article 20 - Data Portability Implementation
class DataPortabilityService {
  async generateDataExport(dataSubjectId) {
    const exportRequest = {
      dataSubjectId: dataSubjectId,
      requestDate: new Date().toISOString(),
      format: 'JSON', // Structured, commonly used format
      scope: 'ALL_PERSONAL_DATA'
    };
    
    const personalData = await this.collectPersonalData(dataSubjectId);
    
    const exportData = {
      metadata: {
        dataSubject: dataSubjectId,
        exportDate: new Date().toISOString(),
        dataController: process.env.COMPANY_NAME,
        format: exportRequest.format,
        version: '1.0'
      },
      personalData: this.formatForPortability(personalData),
      processingHistory: await this.getProcessingHistory(dataSubjectId),
      consents: await this.getConsentHistory(dataSubjectId)
    };
    
    await this.auditLog('DATA_EXPORT_GENERATED', { dataSubjectId });
    return exportData;
  }
  
  async collectPersonalData(dataSubjectId) {
    const dataSources = [
      this.getUserProfileData(dataSubjectId),
      this.getOrderHistory(dataSubjectId),
      this.getPreferencesData(dataSubjectId),
      this.getCommunicationHistory(dataSubjectId),
      this.getAnalyticsData(dataSubjectId)
    ];
    
    const collectedData = await Promise.allSettled(dataSources);
    
    return collectedData
      .filter(result => result.status === 'fulfilled')
      .map(result => result.value)
      .reduce((acc, data) => ({ ...acc, ...data }), {});
  }
  
  formatForPortability(data) {
    // Format data in structured, machine-readable format
    return {
      profile: data.profile || {},
      orders: data.orders || [],
      preferences: data.preferences || {},
      communications: data.communications || [],
      analytics: this.anonymizeAnalytics(data.analytics) || {}
    };
  }
}
```

### Consent Management System

#### GDPR Article 7 - Consent Management

```javascript
// Comprehensive Consent Management Implementation
class ConsentManagementService {
  async recordConsent(dataSubjectId, purposes, consentData) {
    const consent = {
      dataSubjectId: dataSubjectId,
      consentId: generateUUID(),
      purposes: purposes,
      timestamp: new Date().toISOString(),
      method: consentData.method, // 'EXPLICIT', 'OPT_IN'
      evidence: consentData.evidence, // How consent was captured
      version: consentData.policyVersion,
      granular: true, // Purpose-specific consent
      withdrawable: true,
      status: 'ACTIVE'
    };
    
    // Verify consent meets GDPR requirements
    this.validateConsentRequirements(consent);
    
    await this.storeConsent(consent);
    await this.auditLog('CONSENT_RECORDED', consent);
    
    return consent;
  }
  
  validateConsentRequirements(consent) {
    // GDPR consent validation requirements
    if (!consent.purposes || consent.purposes.length === 0) {
      throw new Error('Consent must specify specific purposes');
    }
    
    if (consent.method === 'IMPLICIT') {
      throw new Error('GDPR requires explicit consent');
    }
    
    if (!consent.evidence || !consent.evidence.captureMethod) {
      throw new Error('Consent evidence must be recorded');
    }
    
    // Validate consent is freely given
    if (consent.evidence.bundled || consent.evidence.forced) {
      throw new Error('Consent must be freely given');
    }
    
    return true;
  }
  
  async withdrawConsent(dataSubjectId, consentId, withdrawalReason) {
    const consent = await this.getConsent(consentId);
    
    if (consent.dataSubjectId !== dataSubjectId) {
      throw new Error('Consent not found for data subject');
    }
    
    const withdrawal = {
      consentId: consentId,
      dataSubjectId: dataSubjectId,
      withdrawalDate: new Date().toISOString(),
      reason: withdrawalReason,
      method: 'EXPLICIT_REQUEST'
    };
    
    // Update consent status
    consent.status = 'WITHDRAWN';
    consent.withdrawnAt = withdrawal.withdrawalDate;
    
    // Stop processing based on withdrawn consent
    await this.stopConsentBasedProcessing(dataSubjectId, consent.purposes);
    
    await this.updateConsent(consent);
    await this.auditLog('CONSENT_WITHDRAWN', withdrawal);
    
    return withdrawal;
  }
  
  async getConsentStatus(dataSubjectId, purpose) {
    const consents = await this.getActiveConsents(dataSubjectId);
    const relevantConsents = consents.filter(c => c.purposes.includes(purpose));
    
    if (relevantConsents.length === 0) {
      return { hasConsent: false, reason: 'NO_CONSENT_FOUND' };
    }
    
    const validConsents = relevantConsents.filter(c => 
      c.status === 'ACTIVE' && 
      new Date(c.expiresAt) > new Date()
    );
    
    return {
      hasConsent: validConsents.length > 0,
      consents: validConsents,
      reason: validConsents.length === 0 ? 'CONSENT_EXPIRED_OR_WITHDRAWN' : 'VALID_CONSENT'
    };
  }
}
```

## Breach Response Procedures

### GDPR Article 33-34 - Data Breach Notification

```javascript
class BreachResponseService {
  async handleDataBreach(incident) {
    const breach = {
      incidentId: incident.id,
      detectedAt: new Date().toISOString(),
      reportedBy: incident.reportedBy,
      affectedDataSubjects: incident.affectedDataSubjects,
      dataCategories: incident.dataCategories,
      circumstances: incident.circumstances,
      likelyConsequences: await this.assessConsequences(incident),
      technicalMeasures: incident.technicalMeasures,
      organisationalMeasures: incident.organisationalMeasures
    };
    
    // Assess if notification to supervisory authority is required
    breach.supervisoryNotificationRequired = this.assessSuperviosryNotification(breach);
    
    // Assess if notification to data subjects is required
    breach.dataSubjectNotificationRequired = this.assessDataSubjectNotification(breach);
    
    // Schedule notifications if required
    if (breach.supervisoryNotificationRequired) {
      await this.scheduleSupervosoryNotification(breach);
    }
    
    if (breach.dataSubjectNotificationRequired) {
      await this.scheduleDataSubjectNotifications(breach);
    }
    
    await this.storeBreachRecord(breach);
    return breach;
  }
  
  assessSuperviosryNotification(breach) {
    // GDPR Article 33 - 72-hour notification requirement
    const riskThreshold = 'LIKELY_TO_RESULT_IN_RISK';
    return breach.likelyConsequences.riskLevel >= riskThreshold;
  }
  
  assessDataSubjectNotification(breach) {
    // GDPR Article 34 - High risk to rights and freedoms
    const highRiskThreshold = 'HIGH_RISK_TO_RIGHTS_AND_FREEDOMS';
    return breach.likelyConsequences.riskLevel >= highRiskThreshold;
  }
  
  async scheduleSupervosoryNotification(breach) {
    const notification = {
      type: 'SUPERVISORY_AUTHORITY',
      deadline: new Date(breach.detectedAt + 72 * 60 * 60 * 1000), // 72 hours
      content: await this.prepareSupervisoryNotification(breach),
      status: 'SCHEDULED'
    };
    
    await this.scheduleNotification(notification);
  }
}
```

## Data Protection Impact Assessment (DPIA)

### GDPR Article 35 - DPIA Implementation

```javascript
class DPIAService {
  async conductDPIA(processingActivity) {
    const dpia = {
      activityId: processingActivity.id,
      assessmentDate: new Date().toISOString(),
      dataController: processingActivity.controller,
      dpoPut involved: processingActivity.dpoConsulted,
      systematicDescription: processingActivity.description,
      purposes: processingActivity.purposes,
      legitimateInterests: processingActivity.legitimateInterests,
      dataSubjectCategories: processingActivity.dataSubjectCategories,
      personalDataCategories: processingActivity.personalDataCategories,
      recipients: processingActivity.recipients,
      thirdCountryTransfers: processingActivity.thirdCountryTransfers,
      retentionPeriods: processingActivity.retentionPeriods
    };
    
    // Assess necessity and proportionality
    dpia.necessityAssessment = await this.assessNecessity(processingActivity);
    dpia.proportionalityAssessment = await this.assessProportionality(processingActivity);
    
    // Identify risks to data subjects
    dpia.risks = await this.identifyRisks(processingActivity);
    
    // Identify measures to address risks
    dpia.mitigationMeasures = await this.identifyMitigationMeasures(dpia.risks);
    
    // Calculate residual risk
    dpia.residualRisk = this.calculateResidualRisk(dpia.risks, dpia.mitigationMeasures);
    
    // Determine if processing can proceed
    dpia.canProceed = dpia.residualRisk.level <= 'ACCEPTABLE';
    
    if (!dpia.canProceed) {
      dpia.supervisoryConsultationRequired = true;
    }
    
    await this.storeDPIA(dpia);
    return dpia;
  }
}
```

## Records of Processing Activities

### GDPR Article 30 - Processing Records

```javascript
class ProcessingRecordsService {
  async maintainProcessingRecord(activity) {
    const record = {
      id: generateUUID(),
      name: activity.name,
      purposes: activity.purposes,
      dataSubjectCategories: activity.dataSubjectCategories,
      personalDataCategories: activity.personalDataCategories,
      recipients: activity.recipients,
      thirdCountryTransfers: activity.thirdCountryTransfers,
      erasureDeadlines: activity.erasureDeadlines,
      technicalOrganisationalMeasures: activity.safeguards,
      createdAt: new Date().toISOString(),
      lastUpdated: new Date().toISOString(),
      dataController: activity.controller,
      jointControllers: activity.jointControllers || [],
      dataProcessors: activity.processors || []
    };
    
    await this.storeProcessingRecord(record);
    await this.auditLog('PROCESSING_RECORD_CREATED', { recordId: record.id });
    
    return record;
  }
  
  async generateArticle30Report() {
    const allRecords = await this.getAllProcessingRecords();
    
    const report = {
      generatedAt: new Date().toISOString(),
      dataController: process.env.COMPANY_NAME,
      totalActivities: allRecords.length,
      activities: allRecords.map(record => ({
        name: record.name,
        purposes: record.purposes,
        lawfulBasis: record.lawfulBasis,
        dataCategories: record.personalDataCategories,
        retention: record.erasureDeadlines,
        safeguards: record.technicalOrganisationalMeasures
      }))
    };
    
    return report;
  }
}
```

## Implementation Checklist

### Legal Basis and Processing
- [ ] Identify all personal data processing activities
- [ ] Establish legal basis for each processing purpose
- [ ] Implement data minimization principles
- [ ] Set up automated retention and deletion policies
- [ ] Document processing records (Article 30)

### Data Subject Rights
- [ ] Implement transparent privacy notices
- [ ] Set up data subject request handling (30-day response time)
- [ ] Automate data portability exports (JSON format)
- [ ] Implement right to erasure workflows
- [ ] Enable consent withdrawal mechanisms

### Privacy by Design
- [ ] Default privacy settings to most protective option
- [ ] Implement pseudonymization where appropriate
- [ ] Conduct DPIAs for high-risk processing
- [ ] Regular privacy impact assessments
- [ ] Data protection training for all staff

### Breach Response
- [ ] 72-hour supervisory authority notification process
- [ ] Data subject notification procedures for high-risk breaches
- [ ] Breach detection and response automation
- [ ] Evidence collection and forensics procedures
- [ ] Communication templates and workflows

### International Transfers
- [ ] Adequacy decision verification for third countries
- [ ] Standard Contractual Clauses (SCCs) implementation
- [ ] Transfer impact assessments (TIAs)
- [ ] Binding Corporate Rules (BCRs) where applicable
- [ ] Regular review of transfer mechanisms

## Related Documentation

- [Consent Management Implementation](/docs/compliance/consent-management-implementation.md)
- [Data Subject Rights Automation](/docs/compliance/data-subject-rights-automation.md)
- [Breach Response Procedures](/docs/compliance/breach-response-procedures.md)
- [DPIA Templates and Processes](/docs/compliance/dpia-templates-processes.md)