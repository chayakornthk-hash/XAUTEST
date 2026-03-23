# XAU Gold Trading Analysis - Security Audit Checklist v0.1

> รายการตรวจสอบความปลอดภัยสำหรับโปรเจกต์ XAU
> 
> จัดทำโดย: QA/QC + DevSecOps Team
> วันที่: 2026-03-24

---

## 1. Data Security

### 1.1 API Key Management

#### SEC-001: API Key Storage
- [ ] API Key ไม่ hard-coded ใน source code
- [ ] API Key เก็บใน Environment Variables
- [ ] API Key เก็บใน Secrets Manager (AWS/Azure/GCP)
- [ ] API Key ถูก encrypt ขณะเก็บ (at rest)
- [ ] ไม่มี API Key ใน Git history (ใช้ git-secrets/TruffleHog ตรวจสอบ)

#### SEC-002: API Key Rotation
- [ ] มีนโยบาย rotation (เช่น ทุก 90 วัน)
- [ ] มีระบบ rotation อัตโนมัติหรือ manual
- [ ] API Key เก่าหยุดทำงานหลัง rotate
- [ ] ไม่มี downtime ในการ rotate

#### SEC-003: API Key Access Control
- [ ] จำกัดการเข้าถึง API Key (เฉพาะ service ที่ต้องใช้)
- [ ] มี audit log การใช้งาน API Key
- [ ] มี alerting เมื่อมีการใช้งานผิดปกติ

### 1.2 Data Encryption

#### SEC-004: Encryption at Rest
- [ ] Database encrypted (AES-256)
- [ ] Backups encrypted
- [ ] Log files ไม่มี sensitive data หรือถูก encrypt

#### SEC-005: Encryption in Transit
- [ ] HTTPS ทุก endpoint
- [ ] TLS 1.2 หรือสูงกว่า
- [ ] HSTS enabled
- [ ] Certificate ไม่หมดอายุ (valid > 30 days)
- [ ] Certificate จาก trusted CA

### 1.3 Data Privacy

#### SEC-006: PII Handling
- [ ] ไม่เก็บ PII ที่ไม่จำเป็น
- [ ] PII ถูก pseudonymize/anonymize
- [ ] มี data retention policy
- [ ] มี data deletion procedure (GDPR/CCPA compliance)

---

## 2. Application Security

### 2.1 Authentication

#### SEC-007: Password Policy
- [ ] ความยาวขั้นต่ำ 8 ตัวอักษร
- [ ] ต้องมีตัวพิมพ์ใหญ่, พิมพ์เล็ก, ตัวเลข, อักขระพิเศษ
- [ ] ไม่ให้ใช้ password ที่พบบ่อย (common password check)
- [ ] Password history (ไม่ให้ใช้ password เก่า 5 ครั้งล่าสุด)

#### SEC-008: Login Security
- [ ] ล็อค account หลังผิดพลาด 5 ครั้ง (lockout 15 นาที)
- [ ] CAPTCHA หลังผิดพลาด 3 ครั้ง
- [ ] Login notification email
- [ ] 2FA option (TOTP/SMS)

#### SEC-009: Session Management
- [ ] Session timeout 30 นาที (ไม่มี activity)
- [ ] Secure cookie (HttpOnly, Secure, SameSite)
- [ ] Session invalidation หลัง logout
- [ ] Session invalidation หลังเปลี่ยน password
- [ ] ไม่เก็บ session ID ใน URL

### 2.2 Authorization

#### SEC-010: Access Control
- [ ] Role-based access control (RBAC) ถูกต้อง
- [ ] ตรวจสอบสิทธิ์ทุก API endpoint
- [ ] ไม่สามารถ bypass authorization ได้
- [ ] User ไม่สามารถเข้าถึงข้อมูลของ user อื่นได้ (IDOR check)

### 2.3 Input Validation

#### SEC-011: SQL Injection Prevention
- [ ] ใช้ parameterized queries ทุก query
- [ ] ใช้ ORM ที่ปลอดภัย (Prisma/TypeORM)
- [ ] ไม่มี dynamic SQL concatenation
- [ ] ทดสอบ SQL injection payloads

#### SEC-012: XSS Prevention
- [ ] Output encoding/escaping
- [ ] Content Security Policy (CSP) กำหนดไว้
- [ ] X-XSS-Protection header
- [ ] ทดสอบ XSS payloads

#### SEC-013: Command Injection Prevention
- [ ] ไม่มี user input ใน system commands
- [ ] ใช้ library ที่ปลอดภัยแทน shell commands

#### SEC-014: Path Traversal Prevention
- [ ] ไม่มี user input ใน file path โดยตรง
- [ ] Validate file paths
- [ ] ใช้ allowlist สำหรับ file access

### 2.4 Output Security

#### SEC-015: Error Handling
- [ ] Error messages ไม่ expose stack trace ให้ user
- [ ] Error messages ไม่ expose database schema
- [ ] Error messages ไม่ expose system info
- [ ] Log errors อย่างละเอียด (server-side only)

#### SEC-016: Security Headers
```
✓ Strict-Transport-Security: max-age=31536000; includeSubDomains
✓ Content-Security-Policy: frame-ancestors 'none'; default-src 'self'
✓ X-Content-Type-Options: nosniff
✓ X-Frame-Options: DENY
✓ X-XSS-Protection: 1; mode=block
✓ Referrer-Policy: strict-origin-when-cross-origin
✓ Permissions-Policy: geolocation=(), microphone=(), camera=()
```

---

## 3. API Security

### 3.1 Rate Limiting

#### SEC-017: Rate Limit Implementation
- [ ] Rate limit ทำงาน (เช่น 100 req/minute ต่อ IP)
- [ ] Rate limit headers ส่งกลับ (X-RateLimit-Limit, X-RateLimit-Remaining)
- [ ] ส่ง 429 Too Many Requests เมื่อเกิน limit
- [ ] Rate limit แยกตาม endpoint sensitivity

### 3.2 API Authentication

#### SEC-018: API Authentication
- [ ] API ใช้ JWT หรือ API Key
- [ ] JWT มี expiration (ไม่เกิน 1 ชั่วโมง)
- [ ] JWT signature ตรวจสอบ
- [ ] Refresh token rotation

### 3.3 CORS

#### SEC-019: CORS Configuration
- [ ] CORS origin ไม่เป็น *
- [ ] CORS origin ระบุชัดเจน (allowlist)
- [ ] Credentials ไม่ส่งถ้า origin เป็น *

---

## 4. Infrastructure Security

### 4.1 Network Security

#### SEC-020: Network Configuration
- [ ] Firewall เปิดเฉพาะ ports ที่จำเป็น
- [ ] Database ไม่ expose สู่ public internet
- [ ] Internal services ไม่เข้าถึงได้จากภายนอก
- [ ] DDoS protection (CloudFlare/AWS Shield)

### 4.2 Container Security

#### SEC-021: Docker Security
- [ ] ไม่ run container เป็น root
- [ ] Base image ไม่มี known vulnerabilities
- [ ] Image size ไม่ใหญ่เกินไป (multi-stage build)
- [ ] Secrets ไม่อยู่ใน image layers

### 4.3 Cloud Security

#### SEC-022: Cloud Configuration
- [ ] S3/Buckets ไม่ public (ถ้าไม่จำเป็น)
- [ ] IAM roles มีสิทธิ์น้อยที่สุด (least privilege)
- [ ] MFA enabled สำหรับ root/admin accounts
- [ ] CloudTrail/Activity logs enabled

---

## 5. Dependency Security

### 5.1 Vulnerability Scanning

#### SEC-023: Dependency Check
```bash
# รันคำสั่งเหล่านี้:
npm audit
pnpm audit
snyk test
yarn audit
```

- [ ] ไม่มี CRITICAL vulnerabilities
- [ ] ไม่มี HIGH vulnerabilities (หรือมีแผนแก้ไข)
- [ ] Dependency อัพเดทเป็นเวอร์ชันล่าสุด (minor/patch)

### 5.2 Supply Chain Security

#### SEC-024: Supply Chain
- [ ] ใช้ lock files (package-lock.json, pnpm-lock.yaml)
- [ ] ตรวจสอบ checksum ของ packages
- [ ] ไม่ใช้ packages ที่ไม่ค่อยมีคนใช้ (low download count)
- [ ] Pin dependency versions

---

## 6. Logging & Monitoring

### 6.1 Security Logging

#### SEC-025: Security Events Logging
- [ ] Login attempts (success and failure)
- [ ] Password changes
- [ ] Permission changes
- [ ] API key usage
- [ ] Rate limit violations
- [ ] Suspicious activities

#### SEC-026: Log Protection
- [ ] Logs ไม่มี sensitive data (passwords, API keys)
- [ ] Logs มี integrity protection
- [ ] Logs เก็บนานตาม policy (เช่น 1 ปี)

---

## 7. Automated Security Testing

### 7.1 SAST (Static Application Security Testing)

```yaml
# GitHub Actions Example
name: Security Scan
on: [push, pull_request]

jobs:
  sast:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Run npm audit
        run: npm audit --audit-level=moderate
      
      - name: Run Snyk
        uses: snyk/actions/node@master
        env:
          SNYK_TOKEN: ${{ secrets.SNYK_TOKEN }}
      
      - name: Run CodeQL
        uses: github/codeql-action/init@v3
        with:
          languages: javascript
      - uses: github/codeql-action/analyze@v3
```

### 7.2 DAST (Dynamic Application Security Testing)

```yaml
  dast:
    runs-on: ubuntu-latest
    steps:
      - name: OWASP ZAP Scan
        uses: zaproxy/action-full-scan@v0.9.0
        with:
          target: 'https://staging.xau.local'
```

---

## 8. Security Test Results Template

```markdown
## Security Audit Report - XAU Project

### วันที่ตรวจสอบ: YYYY-MM-DD
### ผู้ตรวจสอบ: [Name]
### สภาพแวดล้อม: Staging/Production

### Summary
| Severity | Count |
|----------|-------|
| CRITICAL | 0 |
| HIGH | 0 |
| MEDIUM | 2 |
| LOW | 5 |
| INFO | 10 |

### Findings

#### CRITICAL-001: [Title]
- **Risk:** [Description]
- **Impact:** [Impact]
- **Remediation:** [Fix]
- **Status:** [Open/Fixed/Accepted]

### Compliance Status
- [ ] OWASP Top 10
- [ ] PCI DSS (ถ้าเกี่ยวข้อง)
- [ ] GDPR
- [ ] SOC 2

### Sign-off
- [ ] QA/QC Lead
- [ ] DevSecOps Lead
- [ ] CTO/Security Officer
```

---

## 9. Remediation Priority

| Severity | Response Time | Fix Time |
|----------|--------------|----------|
| CRITICAL | 24 ชั่วโมง | 48 ชั่วโมง |
| HIGH | 48 ชั่วโมง | 1 สัปดาห์ |
| MEDIUM | 1 สัปดาห์ | 1 เดือน |
| LOW | 1 เดือน | Next release |

---

**เอกสารจัดทำโดย:** QA/QC + DevSecOps Team  
**วันที่จัดทำ:** 2026-03-24  
**เวอร์ชัน:** v0.1
