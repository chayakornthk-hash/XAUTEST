# XAU Trading Platform - Design Deliverables

> สร้างโดย: Luna (Design Team)  
> วันที่: 2026-03-24  
> สถานะ: Ready for Development Review

---

## สรุป Deliverables

เอกสารนี้รวม Design Specifications สำหรับโปรเจกต์ XAU AI Trading Platform ซึ่งเป็นเว็บแอพพลิเคชันสำหรับวิเคราะห์กราฟทองคำ (XAU/USD) ด้วย AI

---

## 📁 รายการเอกสาร

### 1. [PERSONAS.md](./PERSONAS.md)
**User Personas หลัก 2 กลุ่ม:**
- **นิวบี้ (Newbie Trader)** - มือใหม่ เน้นความง่ายและการเรียนรู้
- **โปร (Pro Trader)** - มืออาชีพ เน้นข้อมูลลึกและการวิเคราะห์

รวมถึง Comparison Matrix และ Design Implications

### 2. [USER_FLOWS.md](./USER_FLOWS.md)
**User Flows หลัก 4 เส้นทาง:**
- First-time Onboarding (Newbie)
- Daily Trading Flow (Newbie)
- Professional Analysis Flow (Pro)
- Alert & News Management

รวมถึง Site Map และ Screen Specifications สำหรับ 13 หน้าจอหลัก

### 3. [DESIGN_SPECS.md](./DESIGN_SPECS.md)
**รายละเอียด Design System:**
- Color Palette (Gold Theme)
- Typography (Inter + Sarabun)
- Spacing System
- Component Library (Buttons, Cards, Data Display)
- Screen Specifications 6 หน้าหลัก
- Responsive Breakpoints
- Animations & Interactions
- Accessibility Guidelines

---

## 🎯 Key Design Decisions

### 1. การแบ่งโหมดผู้ใช้ (Dual Mode)
- แยก UI สำหรับ Newbie (ง่าย) และ Pro (ข้อมูลเยอะ)
- สามารถสลับโหมดได้ตลอดเวลา

### 2. สีทองเป็น Primary Brand Color
- สื่อถึง Luxury และ Gold (XAU)
- ใช้ร่วมกับ Dark Navy สำหรับความเป็นมืออาชีพ

### 3. Mobile-First for Newbie, Desktop-Optimized for Pro
- Newbie ใช้มือถือเป็นหลัก → Bottom nav, simple layout
- Pro ใช้ Desktop → Multi-panel, shortcuts, drag-drop

### 4. AI Signal Presentation
- แสดงผลชัดเจน: Buy (เขียว) / Sell (แดง)
- พร้อม Confidence Score และ Risk Assessment
- Newbie: คำอธิบายละเอียด | Pro: ข้อมูลเชิงลึก

---

## 📊 จำนวนหน้าจอที่ออกแบบ

| หมวดหมู่ | จำนวน |
|---------|-------|
| Auth | 3 |
| Onboarding | 2 |
| Main App | 4 |
| Trading | 2 |
| Settings | 2 |
| **รวม** | **13** |

---

## 🚀 สำหรับทีม Development

### ขั้นตอนถัดไป:
1. **Review** เอกสารทั้งหมด
2. **เลือก Tech Stack** สำหรับ Chart (แนะนำ: TradingView Charting Library หรือ Lightweight Charts)
3. **สร้าง Design System** ใน code (Tailwind config หรือ CSS Variables)
4. **Build Prototype** เริ่มจาก Dashboard และ AI Signal Card

### Dependencies ที่แนะนำ:
- **Charting:** `lightweight-charts` (TradingView) หรือ `recharts`
- **Icons:** `lucide-react` (มีใน project อยู่แล้ว)
- **Styling:** TailwindCSS (มีใน project อยู่แล้ว)
- **Fonts:** Google Fonts (Inter, Sarabun, JetBrains Mono)

---

## 📝 หมายเหตุ

- เอกสารนี้สร้างขึ้นตาม requirements จาก Kickoff Meeting (2026-03-23)
- ออกแบบโดยไม่ต้องรอ PRD เพื่อให้ทีม Dev เริ่ม spike ได้เร็วขึ้น
- หากมีข้อสงสัยหรือต้องการปรับแก้ ติดต่อ Design Team

---

**Next Step:** Awaiting Development Team feedback and tech stack confirmation.
