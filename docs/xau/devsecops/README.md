# DevSecOps Documentation - XAU Project

> เอกสารประกอบสำหรับทีม DevSecOps โปรเจกต์ XAU

---

## 📁 รายการไฟล์

| ไฟล์ | คำอธิบาย |
|------|---------|
| `DEVSECOPS_DELIVERABLE.md` | สรุปผลงาน DevSecOps ทั้งหมด |
| `XAU_SECURITY_IMPLEMENTATION_v0.1.md` | คู่มือการ implement ระบบรักษาความปลอดภัย |
| `README.md` | เอกสารฉบับนี้ |

---

## 🚀 Quick Start

### 1. ติดตั้ง Pre-commit Hooks

```bash
# Install pre-commit
pip install pre-commit

# Install hooks
pre-commit install
pre-commit install --hook-type commit-msg

# Run manually
pre-commit run --all-files
```

### 2. รัน Security Scan Locally

```bash
# Container security scan
./scripts/container-security-scan.sh xau-app latest

# Dependency audit
pnpm audit --audit-level high

# Secret scan
trufflehog git file://. --only-verified
gitleaks detect --verbose
```

### 3. Build Docker Image (Security Hardened)

```bash
# Build with security options
docker build -t xau-app:latest .

# Run with security options
docker run -d \
  --name xau-app \
  --read-only \
  --user 1001:1001 \
  --security-opt no-new-privileges:true \
  --cap-drop ALL \
  --cap-add NET_BIND_SERVICE \
  --tmpfs /tmp:noexec,nosuid,size=100m \
  -p 3000:3000 \
  xau-app:latest
```

### 4. Run with Docker Compose (Security Profile)

```bash
# Prepare secrets directory
mkdir -p secrets
echo "your-api-key" > secrets/yahoo_api_key.txt

# Run with security configuration
docker-compose -f docker-compose.yml -f docker-compose.security.yml up -d
```

---

## 🔒 Security Checklist

### Pre-commit
- [ ] Pre-commit hooks ติดตั้งและทำงาน
- [ ] No secrets in code (trufflehog, gitleaks)
- [ ] ESLint security rules ผ่าน
- [ ] No large files (>1MB)

### CI/CD
- [ ] SAST scan ผ่าน (CodeQL, Snyk)
- [ ] Dependency audit ผ่าน
- [ ] Container scan ผ่าน (Trivy)
- [ ] Secret detection ผ่าน

### Deployment
- [ ] AWS Secrets Manager configured
- [ ] WAF rules active
- [ ] Encryption at rest enabled
- [ ] TLS 1.2+ enforced
- [ ] Security groups restricted

---

## 📞 Contact

**DevSecOps Team:** วอลต์ / ไพพ์  
**Slack:** #xau-security  
**Email:** security@xau-project.local
