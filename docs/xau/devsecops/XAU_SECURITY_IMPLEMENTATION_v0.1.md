# XAU Gold Trading Analysis - Security Implementation Guide v0.1

> คู่มือการ implement ระบบรักษาความปลอดภัยสำหรับโปรเจกต์ XAU
> 
> จัดทำโดย: DevSecOps Team (วอลต์/ไพพ์)
> วันที่: 2026-03-24
> สถานะ: Draft v0.1

---

## 1. Data Security & Compliance

### 1.1 API Key Management Strategy

#### Architecture: AWS Secrets Manager + Environment Variables

```yaml
# Secrets Hierarchy
/xau/
  ├─ /production/
  │   ├─ yahoo-finance-api-key
  │   ├─ alpha-vantage-api-key
  │   ├─ database-url
  │   ├─ jwt-secret
  │   └─ ai-model-api-key
  ├─ /staging/
  │   └─ [same structure]
  └─ /development/
      └─ [same structure]
```

#### Implementation: Node.js Backend

```typescript
// lib/secrets.ts
import { SecretsManagerClient, GetSecretValueCommand } from '@aws-sdk/client-secrets-manager';

const secretsClient = new SecretsManagerClient({ region: process.env.AWS_REGION });

const cache = new Map<string, { value: string; expiry: number }>();
const CACHE_TTL = 300000; // 5 minutes

export async function getSecret(secretName: string): Promise<string> {
  const cached = cache.get(secretName);
  if (cached && Date.now() < cached.expiry) {
    return cached.value;
  }

  const command = new GetSecretValueCommand({
    SecretId: `/xau/${process.env.NODE_ENV}/${secretName}`
  });

  const response = await secretsClient.send(command);
  const value = response.SecretString!;

  cache.set(secretName, { value, expiry: Date.now() + CACHE_TTL });
  return value;
}

// Usage
const apiKey = await getSecret('yahoo-finance-api-key');
```

#### Implementation: Environment Variables (Fallback for local dev)

```bash
# .env.local (NEVER commit this file)
YAHOO_FINANCE_API_KEY=your_key_here
ALPHA_VANTAGE_API_KEY=your_key_here
DATABASE_URL=postgresql://...
JWT_SECRET=your_jwt_secret_here
```

```javascript
// lib/config.ts
import { getSecret } from './secrets';

export async function getConfig() {
  if (process.env.NODE_ENV === 'production') {
    return {
      yahooFinanceKey: await getSecret('yahoo-finance-api-key'),
      alphaVantageKey: await getSecret('alpha-vantage-api-key'),
      databaseUrl: await getSecret('database-url'),
      jwtSecret: await getSecret('jwt-secret'),
    };
  }
  
  // Local development
  return {
    yahooFinanceKey: process.env.YAHOO_FINANCE_API_KEY!,
    alphaVantageKey: process.env.ALPHA_VANTAGE_API_KEY!,
    databaseUrl: process.env.DATABASE_URL!,
    jwtSecret: process.env.JWT_SECRET!,
  };
}
```

### 1.2 Data Encryption

#### Encryption at Rest (Database)

```yaml
# RDS PostgreSQL Encryption Configuration
RDS:
  StorageEncrypted: true
  KmsKeyId: alias/xau-rds-key
  Engine: postgres
  EngineVersion: "15.4"
  
# ElastiCache Redis Encryption
ElastiCache:
  AtRestEncryptionEnabled: true
  TransitEncryptionEnabled: true
  AuthToken: <from-secrets-manager>
```

#### Encryption in Transit

```typescript
// middleware/security.ts
import helmet from 'helmet';

export const securityMiddleware = [
  helmet({
    contentSecurityPolicy: {
      directives: {
        defaultSrc: ["'self'"],
        scriptSrc: ["'self'", "'unsafe-inline'"],
        styleSrc: ["'self'", "'unsafe-inline'"],
        imgSrc: ["'self'", "data:", "https:"],
        connectSrc: ["'self'", "wss:", "https:"],
        fontSrc: ["'self'"],
        objectSrc: ["'none'"],
        mediaSrc: ["'self'"],
        frameSrc: ["'none'"],
      },
    },
    hsts: {
      maxAge: 31536000,
      includeSubDomains: true,
      preload: true,
    },
    referrerPolicy: { policy: 'strict-origin-when-cross-origin' },
  }),
];

// Force HTTPS in production
app.use((req, res, next) => {
  if (process.env.NODE_ENV === 'production' && !req.secure) {
    return res.redirect(301, `https://${req.headers.host}${req.url}`);
  }
  next();
});
```

#### Real-time Price Data Encryption

```typescript
// lib/priceCrypto.ts
import crypto from 'crypto';

const ALGORITHM = 'aes-256-gcm';
const KEY = Buffer.from(process.env.PRICE_ENCRYPTION_KEY!, 'hex');

interface EncryptedPrice {
  ciphertext: string;
  iv: string;
  tag: string;
  timestamp: number;
}

export function encryptPriceData(price: number, symbol: string): EncryptedPrice {
  const iv = crypto.randomBytes(16);
  const cipher = crypto.createCipheriv(ALGORITHM, KEY, iv);
  
  const data = JSON.stringify({ price, symbol, ts: Date.now() });
  let ciphertext = cipher.update(data, 'utf8', 'hex');
  ciphertext += cipher.final('hex');
  
  return {
    ciphertext,
    iv: iv.toString('hex'),
    tag: cipher.getAuthTag().toString('hex'),
    timestamp: Date.now(),
  };
}

export function decryptPriceData(encrypted: EncryptedPrice): { price: number; symbol: string; ts: number } {
  const decipher = crypto.createDecipheriv(
    ALGORITHM,
    KEY,
    Buffer.from(encrypted.iv, 'hex')
  );
  decipher.setAuthTag(Buffer.from(encrypted.tag, 'hex'));
  
  let decrypted = decipher.update(encrypted.ciphertext, 'hex', 'utf8');
  decrypted += decipher.final('utf8');
  
  return JSON.parse(decrypted);
}
```

### 1.3 API Key Rotation Policy

```yaml
# Rotation Schedule
RotationPolicy:
  YahooFinanceAPI: 90 days
  AlphaVantageAPI: 90 days
  JWTSecret: 180 days
  DatabaseCredentials: 180 days
  
# Rotation Procedure
1. Generate new key in provider dashboard
2. Update in Secrets Manager (new version)
3. Verify application can read new version
4. Monitor for 24 hours
5. Delete old key from provider
6. Mark old version deprecated in Secrets Manager
```

```typescript
// scripts/rotate-secrets.ts
import { SecretsManagerClient, PutSecretValueCommand, ListSecretVersionIdsCommand } from '@aws-sdk/client-secrets-manager';

async function rotateSecret(secretName: string, newValue: string) {
  const client = new SecretsManagerClient({ region: process.env.AWS_REGION });
  
  // Add new version
  await client.send(new PutSecretValueCommand({
    SecretId: secretName,
    SecretString: newValue,
  }));
  
  console.log(`✅ Rotated secret: ${secretName}`);
}

// Rotation automation (run via CI/CD or Lambda)
if (require.main === module) {
  const secretName = process.argv[2];
  const newValue = process.argv[3];
  rotateSecret(secretName, newValue);
}
```

---

## 2. CI/CD Pipeline Security

### 2.1 GitHub Actions Security Workflow

```yaml
# .github/workflows/xau-security.yml
name: XAU Security Pipeline

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]
  schedule:
    - cron: '0 2 * * *' # Daily at 2 AM

jobs:
  # SAST - Static Application Security Testing
  sast:
    name: SAST Scan
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'pnpm'

      - name: Install dependencies
        run: pnpm install --frozen-lockfile

      - name: Run ESLint Security Plugin
        run: pnpm lint:security

      - name: Run npm audit
        run: npm audit --audit-level=moderate
        continue-on-error: false

      - name: Run Snyk Security Scan
        uses: snyk/actions/node@master
        env:
          SNYK_TOKEN: ${{ secrets.SNYK_TOKEN }}
        with:
          args: --severity-threshold=high

      - name: Initialize CodeQL
        uses: github/codeql-action/init@v3
        with:
          languages: javascript, typescript
          queries: security-extended,security-and-quality

      - name: Autobuild
        uses: github/codeql-action/autobuild@v3

      - name: Perform CodeQL Analysis
        uses: github/codeql-action/analyze@v3

  # Secret Detection
  secret-scan:
    name: Secret Detection
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: TruffleHog OSS
        uses: trufflesecurity/trufflehog@main
        with:
          path: ./
          base: main
          head: HEAD
          extra_args: --debug --only-verified

      - name: GitLeaks
        uses: gitleaks/gitleaks-action@v2
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}

  # Dependency Check
  dependency-check:
    name: Dependency Vulnerability Check
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Run OWASP Dependency-Check
        uses: dependency-check/Dependency-Check_Action@main
        with:
          project: 'xau-gold-trading'
          path: '.'
          format: 'ALL'
          args: >
            --enableRetired
            --enableExperimental

      - name: Upload Dependency Check Report
        uses: actions/upload-artifact@v4
        with:
          name: dependency-check-report
          path: reports/

  # Container Security
  container-scan:
    name: Container Image Scan
    runs-on: ubuntu-latest
    needs: [sast, secret-scan]
    if: github.event_name == 'pull_request'
    steps:
      - uses: actions/checkout@v4

      - name: Build Docker image
        run: docker build -t xau-app:${{ github.sha }} .

      - name: Run Trivy vulnerability scanner
        uses: aquasecurity/trivy-action@master
        with:
          image-ref: 'xau-app:${{ github.sha }}'
          format: 'sarif'
          output: 'trivy-results.sarif'
          severity: 'CRITICAL,HIGH'

      - name: Upload Trivy scan results
        uses: github/codeql-action/upload-sarif@v3
        with:
          sarif_file: 'trivy-results.sarif'

  # Security Gates
  security-gate:
    name: Security Quality Gate
    runs-on: ubuntu-latest
    needs: [sast, secret-scan, dependency-check]
    steps:
      - name: Check Security Results
        run: |
          echo "✅ All security checks passed"
          echo "Ready for deployment"
```

### 2.2 ESLint Security Configuration

```javascript
// eslint.security.config.mjs
import security from 'eslint-plugin-security';
import noSecrets from 'eslint-plugin-no-secrets';

export default [
  {
    files: ['**/*.ts', '**/*.tsx', '**/*.js', '**/*.jsx'],
    plugins: {
      security,
      'no-secrets': noSecrets,
    },
    rules: {
      // Security plugin rules
      'security/detect-object-injection': 'error',
      'security/detect-non-literal-regexp': 'error',
      'security/detect-unsafe-regex': 'error',
      'security/detect-buffer-noassert': 'error',
      'security/detect-eval-with-expression': 'error',
      'security/detect-no-csrf-before-method-override': 'error',
      'security/detect-non-literal-fs-filename': 'error',
      'security/detect-non-literal-require': 'error',
      'security/detect-possible-timing-attacks': 'error',
      'security/detect-pseudoRandomBytes': 'error',

      // No secrets rules
      'no-secrets/no-secrets': ['error', { tolerance: 4.5 }],

      // Additional security rules
      'no-eval': 'error',
      'no-implied-eval': 'error',
      'no-new-func': 'error',
    },
  },
];
```

---

## 3. Container Security

### 3.1 Hardened Dockerfile

```dockerfile
# Dockerfile
# Multi-stage build for security

# Stage 1: Dependencies
FROM node:20-alpine AS deps
RUN apk add --no-cache libc6-compat
WORKDIR /app

# Copy package files
COPY package.json pnpm-lock.yaml ./
RUN npm install -g pnpm && pnpm install --frozen-lockfile

# Stage 2: Builder
FROM node:20-alpine AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Build application
RUN npm install -g pnpm && pnpm build

# Stage 3: Production Runner
FROM node:20-alpine AS runner

# Security: Create non-root user
RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

WORKDIR /app

# Install only production dependencies
COPY package.json pnpm-lock.yaml ./
RUN npm install -g pnpm && pnpm install --prod --frozen-lockfile

# Copy built application
COPY --from=builder --chown=nextjs:nodejs /app/dist ./dist
COPY --from=builder --chown=nextjs:nodejs /app/public ./public

# Security: Remove unnecessary tools
RUN apk del curl wget 2>/dev/null || true

# Switch to non-root user
USER nextjs

# Expose port
EXPOSE 3000

ENV PORT=3000
ENV NODE_ENV=production

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node -e "require('http').get('http://localhost:3000/health', (r) => {process.exit(r.statusCode === 200 ? 0 : 1)})"

CMD ["node", "dist/server.js"]
```

### 3.2 Docker Compose Security

```yaml
# docker-compose.security.yml
version: '3.8'

services:
  app:
    build:
      context: .
      dockerfile: Dockerfile
    read_only: true  # Read-only root filesystem
    user: "1001:1001"  # Non-root user
    security_opt:
      - no-new-privileges:true
    cap_drop:
      - ALL  # Drop all capabilities
    cap_add:
      - NET_BIND_SERVICE  # Only add necessary capability
    tmpfs:
      - /tmp:noexec,nosuid,size=100m
    environment:
      - NODE_ENV=production
    secrets:
      - api_key_yahoo
      - api_key_alpha
      - db_password
      - jwt_secret
    healthcheck:
      test: ["CMD", "wget", "--quiet", "--tries=1", "--spider", "http://localhost:3000/health"]
      interval: 30s
      timeout: 10s
      retries: 3

secrets:
  api_key_yahoo:
    external: true
  api_key_alpha:
    external: true
  db_password:
    external: true
  jwt_secret:
    external: true
```

### 3.3 Container Scanning Script

```bash
#!/bin/bash
# scripts/container-security-scan.sh

IMAGE_NAME="xau-app"
IMAGE_TAG=${1:-"latest"}

echo "🔍 Scanning container image: ${IMAGE_NAME}:${IMAGE_TAG}"

# Trivy scan for vulnerabilities
echo "Running Trivy vulnerability scan..."
trivy image --severity HIGH,CRITICAL --exit-code 1 ${IMAGE_NAME}:${IMAGE_TAG}

if [ $? -ne 0 ]; then
    echo "❌ Container scan failed - vulnerabilities found"
    exit 1
fi

# Docker Bench for Security
echo "Running Docker Bench security checks..."
docker run --rm --net host --pid host --userns host --cap-add audit_control \
    -e DOCKER_CONTENT_TRUST=$DOCKER_CONTENT_TRUST \
    -v /etc:/etc:ro \
    -v /lib/systemd/system:/lib/systemd/system:ro \
    -v /usr/bin/containerd:/usr/bin/containerd:ro \
    -v /usr/bin/runc:/usr/bin/runc:ro \
    -v /usr/lib/systemd:/usr/lib/systemd:ro \
    -v /var/lib:/var/lib:ro \
    -v /var/run/docker.sock:/var/run/docker.sock:ro \
    --label docker_bench_security \
    docker/docker-bench-security

echo "✅ Container security scan completed"
```

---

## 4. Infrastructure Security (Integration with Operations)

### 4.1 AWS Security Resources

```hcl
# terraform/security.tf
# WAF Rules for API Protection
resource "aws_wafv2_web_acl" "xau_api" {
  name        = "xau-api-waf"
  description = "WAF rules for XAU API protection"
  scope       = "REGIONAL"

  default_action {
    allow {}
  }

  # Rate Limiting Rule
  rule {
    name     = "RateLimit"
    priority = 1

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = 100
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "RateLimitRule"
      sampled_requests_enabled   = true
    }
  }

  # SQL Injection Protection
  rule {
    name     = "SQLInjectionProtection"
    priority = 2

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesSQLiRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "SQLInjectionRule"
      sampled_requests_enabled   = true
    }
  }

  # XSS Protection
  rule {
    name     = "XSSProtection"
    priority = 3

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "XSSRule"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "xau-api-waf"
    sampled_requests_enabled   = true
  }
}

# Security Group for ECS Tasks
resource "aws_security_group" "xau_ecs" {
  name_prefix = "xau-ecs-"
  vpc_id      = aws_vpc.main.id

  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTPS outbound"
  }

  egress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [aws_subnet.private.cidr_block]
    description = "PostgreSQL to RDS"
  }

  egress {
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = [aws_subnet.private.cidr_block]
    description = "Redis to ElastiCache"
  }
}
```

### 4.2 IAM Roles and Policies

```hcl
# terraform/iam.tf
# ECS Task Role
resource "aws_iam_role" "ecs_task" {
  name = "xau-ecs-task-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })
}

# Policy for Secrets Manager access
resource "aws_iam_role_policy" "ecs_secrets" {
  name = "xau-ecs-secrets-policy"
  role = aws_iam_role.ecs_task.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue"
        ]
        Resource = [
          "arn:aws:secretsmanager:*:*:secret:/xau/production/*",
          "arn:aws:secretsmanager:*:*:secret:/xau/staging/*"
        ]
      }
    ]
  })
}

# CloudWatch Logs policy
resource "aws_iam_role_policy" "ecs_logs" {
  name = "xau-ecs-logs-policy"
  role = aws_iam_role.ecs_task.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:log-group:/xau/*"
      }
    ]
  })
}
```

---

## 5. Security Monitoring & Alerting

### 5.1 CloudWatch Alarms

```yaml
# cloudwatch-alarms.yml
Resources:
  # Failed Login Attempts
  FailedLoginAlarm:
    Type: AWS::CloudWatch::Alarm
    Properties:
      AlarmName: XAU-Failed-Login-Attempts
      MetricName: FailedLogins
      Namespace: XAU/Security
      Statistic: Sum
      Period: 300
      EvaluationPeriods: 1
      Threshold: 10
      ComparisonOperator: GreaterThanThreshold
      AlarmActions:
        - !Ref SecuritySNSTopic

  # API Key Usage Anomaly
  ApiKeyUsageAlarm:
    Type: AWS::CloudWatch::Alarm
    Properties:
      AlarmName: XAU-API-Key-Unusual-Usage
      MetricName: ApiKeyUsage
      Namespace: XAU/Security
      Statistic: Average
      Period: 300
      EvaluationPeriods: 2
      Threshold: 1000
      ComparisonOperator: GreaterThanThreshold
      AlarmActions:
        - !Ref SecuritySNSTopic

  # Rate Limit Violations
  RateLimitAlarm:
    Type: AWS::CloudWatch::Alarm
    Properties:
      AlarmName: XAU-Rate-Limit-Violations
      MetricName: RateLimitViolations
      Namespace: AWS/WAFV2
      Statistic: Sum
      Period: 60
      EvaluationPeriods: 5
      Threshold: 100
      ComparisonOperator: GreaterThanThreshold
      AlarmActions:
        - !Ref SecuritySNSTopic
```

### 5.2 Security Log Aggregation

```typescript
// lib/security-logger.ts
import winston from 'winston';

const securityLogger = winston.createLogger({
  level: 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.json()
  ),
  defaultMeta: { service: 'xau-security' },
  transports: [
    new winston.transports.Console(),
    // CloudWatch Logs in production
    ...(process.env.NODE_ENV === 'production' ? [
      new winston.transports.File({ filename: '/var/log/xau/security.log' })
    ] : [])
  ],
});

export function logSecurityEvent(event: {
  type: 'login' | 'api_access' | 'rate_limit' | 'suspicious';
  severity: 'low' | 'medium' | 'high' | 'critical';
  userId?: string;
  ip: string;
  userAgent?: string;
  details: Record<string, unknown>;
}) {
  securityLogger.info('Security Event', {
    ...event,
    timestamp: new Date().toISOString(),
  });
}

// Usage examples
logSecurityEvent({
  type: 'login',
  severity: 'medium',
  userId: 'user-123',
  ip: req.ip,
  details: { success: false, attempts: 3 }
});
```

---

## 6. Security Checklist

### Pre-Deployment Security Checklist

| Category | Item | Status |
|----------|------|--------|
| **Secrets Management** | API keys in Secrets Manager | ☐ |
| | No hardcoded secrets in code | ☐ |
| | Secret rotation policy defined | ☐ |
| **Encryption** | Database encryption at rest enabled | ☐ |
| | TLS 1.2+ enforced | ☐ |
| | Sensitive data encrypted in transit | ☐ |
| **CI/CD** | Security scanning in pipeline | ☐ |
| | Dependency vulnerability check | ☐ |
| | Secret scanning enabled | ☐ |
| **Container** | Non-root user in container | ☐ |
| | Image vulnerability scan passed | ☐ |
| | Read-only filesystem enabled | ☐ |
| **Infrastructure** | WAF rules configured | ☐ |
| | Security groups restricted | ☐ |
| | IAM least privilege applied | ☐ |
| **Monitoring** | Security alarms configured | ☐ |
| | Audit logging enabled | ☐ |
| | Incident response plan documented | ☐ |

---

## 7. Integration with Other Teams

### 7.1 Dependencies

| From Team | Deliverable | Status |
|-----------|-------------|--------|
| Planning | PRD v0.1 (final data source decision) | 🔄 Waiting |
| Development | Docker image specs | 🔄 Waiting |
| Development | Environment variables list | 🔄 Waiting |
| Operations | Terraform/CloudFormation templates | 🔄 Waiting |
| QA/QC | Security test cases | ✅ Ready |

### 7.2 Deliverables to Other Teams

| To Team | Deliverable | Location |
|---------|-------------|----------|
| Development | Security implementation guide | `docs/xau/devsecops/` |
| Operations | IAM policies, WAF rules | `terraform/` |
| QA/QC | Security audit checklist | `docs/xau/devsecops/XAU_SECURITY_AUDIT_v0.1.md` |
| All | CI/CD security pipeline | `.github/workflows/xau-security.yml` |

---

## 8. Next Steps

### Phase 1: Foundation (After PRD)
1. Finalize data source security requirements
2. Setup AWS Secrets Manager structure
3. Create Terraform security resources

### Phase 2: Implementation
1. Implement API key management in code
2. Deploy WAF rules
3. Configure encryption at rest/transit

### Phase 3: Validation
1. Run full security scan
2. Penetration testing with QA/QC
3. Security audit sign-off

---

**เอกสารจัดทำโดย:** DevSecOps Team (วอลต์/ไพพ์)  
**วันที่จัดทำ:** 2026-03-24  
**เวอร์ชัน:** v0.1  
**สถานะ:** Draft - รอ PRD จาก Planning Team
