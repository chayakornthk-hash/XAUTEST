# XAU Infrastructure Checklist

> รายการตรวจสอบ Infrastructure สำหรับการ Deploy XAU

---

## ✅ Pre-Deployment Infrastructure Checklist

### 1. Runtime Environment

| # | รายการ | คำสั่งตรวจสอบ | สถานะ | หมายเหตุ |
|---|--------|--------------|-------|----------|
| 1.1 | Docker Engine ติดตั้งแล้ว | `docker --version` | ⬜ | ต้องเป็นเวอร์ชัน >= 24.0 |
| 1.2 | Docker ทำงานปกติ | `docker ps` | ⬜ | ไม่มี error |
| 1.3 | Docker Compose ติดตั้งแล้ว | `docker-compose --version` | ⬜ | หรือ `docker compose` |
| 1.4 | Node.js >= 22 ติดตั้งแล้ว | `node --version` | ⬜ | ต้องเป็น v22.x |
| 1.5 | pnpm ติดตั้งแล้ว | `pnpm --version` | ⬜ | ต้องเป็น >= 10.30.1 |
| 1.6 | Git ติดตั้งแล้ว | `git --version` | ⬜ | ต้องเป็น >= 2.40 |

### 2. Network & Ports

| # | รายการ | คำสั่งตรวจสอบ | สถานะ | หมายเหตุ |
|---|--------|--------------|-------|----------|
| 2.1 | Port 80 ไม่ถูกใช้งาน | `netstat -tlnp \| grep :80` | ⬜ | หรือ `ss -tlnp \| grep :80` |
| 2.2 | Port 443 ไม่ถูกใช้งาน | `netstat -tlnp \| grep :443` | ⬜ | สำหรับ HTTPS |
| 2.3 | Port 3000 ไม่ถูกใช้งาน | `netstat -tlnp \| grep :3000` | ⬜ | สำหรับ Frontend |
| 2.4 | Port 8790 ไม่ถูกใช้งาน | `netstat -tlnp \| grep :8790` | ⬜ | สำหรับ Backend |
| 2.5 | Firewall อนุญาต Port 80 | `sudo ufw status` | ⬜ | หรือ `sudo iptables -L` |
| 2.6 | Firewall อนุญาต Port 443 | `sudo ufw status` | ⬜ | HTTPS |
| 2.7 | Internet Connection ปกติ | `curl -I https://google.com` | ⬜ | ต้องได้ HTTP 200 |

### 3. SSL & Security

| # | รายการ | คำสั่งตรวจสอบ | สถานะ | หมายเหตุ |
|---|--------|--------------|-------|----------|
| 3.1 | SSL Certificate พร้อม | `ls -la /etc/ssl/certs/` | ⬜ | หรือ path ที่กำหนด |
| 3.2 | SSL Key พร้อม | `ls -la /etc/ssl/private/` | ⬜ | Permission ต้องถูกต้อง |
| 3.3 | Nginx ติดตั้งแล้ว | `nginx -v` | ⬜ | เวอร์ชัน >= 1.24 |
| 3.4 | Nginx Config Test ผ่าน | `sudo nginx -t` | ⬜ | ไม่มี error |
| 3.5 | OS Security Updates | `sudo apt list --upgradable` | ⬜ | ควร up-to-date |

### 4. Storage & Resources

| # | รายการ | คำสั่งตรวจสอบ | สถานะ | หมายเหตุ |
|---|--------|--------------|-------|----------|
| 4.1 | Disk Space >= 10GB | `df -h /` | ⬜ | แนะนำ >= 20GB |
| 4.2 | RAM >= 4GB | `free -h` | ⬜ | แนะนำ >= 8GB |
| 4.3 | CPU Cores >= 2 | `nproc` | ⬜ | แนะนำ >= 4 cores |
| 4.4 | Inodes เพียงพอ | `df -i /` | ⬜ | ใช้ < 80% |

### 5. Monitoring & Logging

| # | รายการ | คำสั่งตรวจสอบ | สถานะ | หมายเหตุ |
|---|--------|--------------|-------|----------|
| 5.1 | Log Directory มีอยู่ | `ls -la /var/log/xau/` | ⬜ | หรือ path ที่กำหนด |
| 5.2 | Log Rotation ตั้งค่าแล้ว | `cat /etc/logrotate.d/xau` | ⬜ | Optional |
| 5.3 | Systemd มีอยู่ | `systemctl --version` | ⬜ | สำหรับ service management |
| 5.4 | Monitoring Agent ติดตั้ง | `systemctl status prometheus` | ⬜ | Optional |

---

## 🔧 Environment Variables Checklist

```bash
# สร้างไฟล์ .env จาก .env.example และตรวจสอบค่าต่อไปนี้:

# Required
PORT=8790
HOST=0.0.0.0
OAUTH_ENCRYPTION_SECRET=<random-32-bytes-hex>
INBOX_WEBHOOK_SECRET=<random-32-bytes-hex>

# Database
DB_PATH=/app/data/xau.sqlite
LOGS_DIR=/app/data/logs

# Optional - OAuth
OAUTH_GITHUB_CLIENT_ID=<your-github-client-id>
OAUTH_GITHUB_CLIENT_SECRET=<your-github-client-secret>
OAUTH_GOOGLE_CLIENT_ID=<your-google-client-id>
OAUTH_GOOGLE_CLIENT_SECRET=<your-google-client-secret>

# Optional - AI Providers
OPENAI_API_KEY=<your-openai-key>
GOOGLE_CLOUD_PROJECT=<your-gcp-project>
```

---

## 🚀 Quick Verification Commands

```bash
#!/bin/bash
# รันคำสั่งนี้เพื่อตรวจสอบ Infrastructure ทั้งหมด

echo "=== XAU Infrastructure Check ==="

echo -e "\n[1] Docker Check:"
docker --version && docker ps > /dev/null 2>&1 && echo "✅ Docker OK" || echo "❌ Docker Failed"

echo -e "\n[2] Node.js Check:"
node --version | grep -E "v22\.|v23\." && echo "✅ Node.js OK" || echo "❌ Node.js version must be >= 22"

echo -e "\n[3] Ports Check:"
for port in 80 443 3000 8790; do
  if ss -tlnp | grep -q ":$port "; then
    echo "⚠️ Port $port is in use"
  else
    echo "✅ Port $port is available"
  fi
done

echo -e "\n[4] Resource Check:"
echo "Disk: $(df -h / | awk 'NR==2 {print $4}') available"
echo "Memory: $(free -h | awk '/^Mem:/ {print $7}') available"
echo "CPU: $(nproc) cores"

echo -e "\n[5] Network Check:"
curl -s -o /dev/null -w "%{http_code}" https://google.com | grep -q "200" && echo "✅ Internet OK" || echo "❌ Internet Failed"

echo -e "\n=== Check Complete ==="
```

---

## 📋 Sign-off

| ทีม | ผู้ตรวจสอบ | วันที่ | ลายเซ็น |
|-----|-----------|-------|---------|
| DevSecOps | _________________ | _______ | _______ |
| Operations | _________________ | _______ | _______ |

**หมายเหตุ:** Checklist นี้ต้องผ่านทั้งหมดก่อนเริ่ม Deployment
