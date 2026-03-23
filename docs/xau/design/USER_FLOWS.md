# XAU User Flows

## Site Map Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                           Landing Page                              │
└─────────────────────────────────┬───────────────────────────────────┘
                                  │
              ┌───────────────────┼───────────────────┐
              ▼                   ▼                   ▼
    ┌─────────────────┐ ┌─────────────────┐ ┌─────────────────┐
    │    Register     │ │     Login       │ │   Demo Mode     │
    └────────┬────────┘ └────────┬────────┘ └────────┬────────┘
             │                   │                   │
             └───────────────────┼───────────────────┘
                                 ▼
                    ┌─────────────────────────┐
                    │     Mode Selection      │
                    │  (Newbie / Pro Mode)    │
                    └───────────┬─────────────┘
                                │
              ┌─────────────────┼─────────────────┐
              ▼                 ▼                 ▼
    ┌─────────────────┐ ┌──────────────┐ ┌──────────────┐
    │   Dashboard     │ │   Chart      │ │  Settings    │
    │   (Home)        │ │  Analysis    │ │  / Profile   │
    └───────┬─────────┘ └──────┬───────┘ └──────────────┘
            │                  │
            │                  ├────────────────┬───────────────┐
            │                  ▼                ▼               ▼
            │        ┌──────────────┐ ┌──────────────┐ ┌──────────────┐
            │        │  AI Signal   │ │ Indicators   │ │  Timeframes  │
            │        │  Detail      │ │  Panel       │ │  Selector    │
            │        └──────────────┘ └──────────────┘ └──────────────┘
            │
            ├────────────────┬───────────────┬────────────────┐
            ▼                ▼               ▼                ▼
   ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌──────────────┐
   │ Portfolio    │ │  AI          │ │  Alerts      │ │  History     │
   │ Summary      │ │  Prediction  │ │  / News      │ │  / Backtest  │
   └──────────────┘ └──────────────┘ └──────────────┘ └──────────────┘
```

---

## Primary User Flows

### Flow 1: First-time User Onboarding (Newbie)

```
[เปิดแอพ] 
    │
    ▼
[Welcome Screen] ──(เลือก "เริ่มต้นใช้งาน")──► [Mode Selection]
    │                                               │
    │                              ┌───────────────┴───────────────┐
    │                              ▼                               ▼
    │                    [Newbie Mode]                   [Pro Mode]
    │                        │
    │                        ▼
    │            [Quick Tutorial] ──(ข้ามได้)──► [Dashboard]
    │                        │                        │
    │                        ▼                        ▼
    │              [Feature Highlights]         [First Trade Setup]
    │                        │                        │
    │                        ▼                        ▼
    │                    [Dashboard] ◄──────── [Risk Calculator]
    │                        │
    │                        ▼
    │              [AI Signal แรก] ──(คลิกดูรายละเอียด)──►
    │                                                       │
    │                                                       ▼
    │                                              [Signal Detail + คำอธิบาย]
    │                                                       │
    └───────────────────────────────────────────────────────┘
```

**Key Touchpoints:**
1. **Welcome Screen** - แนะนำแอพสั้นๆ พร้อม CTA ชัดเจน
2. **Mode Selection** - เลือกโหมดที่เหมาะกับตัวเอง
3. **Quick Tutorial** - สอนใช้งานพื้นฐาน 3-5 ขั้นตอน
4. **First Trade Setup** - ช่วยตั้งค่าเงินทุนและความเสี่ยงครั้งแรก
5. **First AI Signal** - สัญญาณแรกที่ได้รับ พร้อมคำอธิบายละเอียด

---

### Flow 2: Daily Trading (Newbie)

```
[เปิดแอพ] 
    │
    ▼
[Dashboard Home]
    │
    ├───(ดูสรุปพอร์ต)────► [Portfolio Card]
    │                           │
    │                           ▼
    │                      [Profit/Loss Summary]
    │
    ├───(ดูสัญญาณ)──────► [AI Signal Card]
    │                           │
    │              ┌────────────┴────────────┐
    │              ▼                         ▼
    │    [Signal แนะนำซื้อ]        [Signal แนะนำขาย]
    │              │                         │
    │              ▼                         ▼
    │    [ดูรายละเอียด]            [ดูรายละเอียด]
    │              │                         │
    │              ▼                         ▼
    │    [Entry Point + SL/TP]     [Entry Point + SL/TP]
    │              │                         │
    │              └────────────┬────────────┘
    │                           ▼
    │                      [Risk Check]
    │                           │
    │              ┌────────────┴────────────┐
    │              ▼                         ▼
    │    [Lot Size ปลอดภัย]       [Lot Size แนะนำปรับ]
    │              │                         │
    │              ▼                         ▼
    │    [ยืนยันเทรด] ◄─────────(ตั้งค่าใหม่)─┘
    │              │
    │              ▼
    │    [Trade Executed] ──► [Track Position]
    │
    ▼
[กลับ Dashboard]
```

**Key Touchpoints:**
1. **Dashboard Home** - สรุปทุกอย่างในหน้าเดียว
2. **AI Signal Card** - สัญญาณล่าสุดพร้อมความมั่นใจ
3. **Signal Detail** - กราฟ + คำอธิบาย + จุดเข้า/ออก
4. **Risk Check** - เตือนเมื่อเกินความเสี่ยงที่ตั้งไว้
5. **Trade Confirmation** - ยืนยันก่อนเทรดจริง

---

### Flow 3: Professional Analysis (Pro)

```
[เปิดแอพ]
    │
    ▼
[Dashboard] ──(เลือก Pro Mode)──► [Advanced Dashboard]
    │
    ▼
[Chart Analysis]
    │
    ├───(เลือก Timeframe)──► [M15] [H1] [H4] [D1] [W1]
    │
    ├───(เพิ่ม Indicator)──► [Indicator Panel]
    │                           │
    │           ┌───────────────┼───────────────┐
    │           ▼               ▼               ▼
    │    [MA] [RSI] [MACD]  [Bollinger]  [Custom...]
    │
    ├───(ดู AI Analysis)──► [AI Prediction Panel]
    │                           │
    │           ┌───────────────┼───────────────┐
    │           ▼               ▼               ▼
    │    [Trend Analysis] [Support/Resist] [Sentiment]
    │           │               │               │
    │           └───────────────┼───────────────┘
    │                           ▼
    │                  [Confidence Score + Factors]
    │                           │
    │                           ▼
    │                  [Entry/Exit Recommendations]
    │
    ▼
[Multi-Timeframe View] ──(สลับดูหลาย TF)──► [Correlation Matrix]
    │
    ▼
[Backtest Strategy] ──(เลือกช่วงเวลา)──► [Result Report]
    │
    ▼
[Export Data / Save Strategy]
```

**Key Touchpoints:**
1. **Advanced Dashboard** - ข้อมูลเยอะ กราฟหลายอัน
2. **Chart Analysis** - TradingView-style หรือเทียบเท่า
3. **Indicator Panel** - เปิด/ปิด indicator ได้
4. **AI Prediction Panel** - วิเคราะห์หลายมิติ
5. **Multi-Timeframe** - ดูสอดคล้องกันของหลาย TF
6. **Backtest** - ทดสอบกลยุทธ์ย้อนหลัง

---

### Flow 4: Alert & News Management

```
[Dashboard]
    │
    ▼
[Alerts Tab]
    │
    ├───(ดู Alert ปัจจุบัน)──► [Active Alerts List]
    │                              │
    │                              ▼
    │                    [Alert Detail + Chart Snapshot]
    │
    ├───(สร้าง Alert ใหม่)──► [Alert Type Selection]
    │                              │
    │              ┌───────────────┼───────────────┐
    │              ▼               ▼               ▼
    │       [Price Alert]  [Indicator Alert]  [AI Signal Alert]
    │              │               │               │
    │              ▼               ▼               ▼
    │       [ตั้งราคา]       [เลือกเงื่อนไข]    [เลือก Signal Type]
    │              │               │               │
    │              └───────────────┼───────────────┘
    │                              ▼
    │                    [Notification Settings]
    │                              │
    │              ┌───────────────┴───────────────┐
    │              ▼                               ▼
    │    [Push Notification]           [Email Notification]
    │
    ▼
[News Tab] ──(เลือกหมวด)──► [Economic News] [Technical News] [AI Insights]
    │
    ▼
[News Detail] ──(กด Trade จาก News)──► [Quick Trade Modal]
```

---

## Screen Specifications

### 1. Landing Page
**จุดประสงค์:** แนะนำแอพและชักชวนให้สมัคร
**ส่วนประกอบ:**
- Hero section พร้อมกราฟ XAU สวยงาม
- Feature highlights (3-4 จุดเด่น)
- Testimonials
- CTA: "เริ่มต้นฟรี"

### 2. Dashboard (Newbie Mode)
**จุดประสงค์:** สรุปทุกอย่างที่ต้องรู้ในหน้าเดียว
**ส่วนประกอบ:**
- กำไร/ขาดทุนวันนี้ (Big Number)
- AI Signal ล่าสุด (Card)
- กราฟราคาสรุป (Simple)
- Quick Actions (4 ปุ่ม)
- Recent Trades (List)

### 3. Dashboard (Pro Mode)
**จุดประสงค์:** ข้อมูลครบถ้วนสำหรับตัดสินใจ
**ส่วนประกอบ:**
- Multi-chart layout (2-4 กราฟ)
- Watchlist แบบ Scannable
- AI Analysis Panel
- Economic Calendar Widget
- Position Summary

### 4. Chart Analysis
**จุดประสงค์:** วิเคราะห์กราฟอย่างละเอียด
**ส่วนประกอบ:**
- Main Chart (ใหญ่)
- Indicator Panel (Sidebar)
- Drawing Tools
- Timeframe Selector
- AI Overlay (บนกราฟ)

### 5. AI Prediction Detail
**จุดประสงค์:** แสดงผล AI แบบละเอียด
**ส่วนประกอบ:**
- Signal หลัก (Buy/Sell/Hold)
- Confidence Score (%)
- Supporting Factors (List)
- Risk Assessment
- Recommended Entry/Exit

### 6. Settings
**จุดประสงค์:** จัดการบัญชีและการตั้งค่า
**ส่วนประกอบ:**
- Profile Settings
- Trading Preferences
- Notification Settings
- Risk Management Settings
- API Keys (Pro only)
- Theme Settings

---

## Mobile vs Desktop Considerations

### Mobile-First (Newbie)
- Single column layout
- Bottom navigation bar
- Swipe gestures
- Large touch targets
- Push notifications สำคัญมาก

### Desktop-Optimized (Pro)
- Multi-panel layout
- Keyboard shortcuts
- Drag-and-drop
- Right-click context menus
- Multiple window support

---

## สรุปจำนวนหน้าจอหลัก

| หมวดหมู่ | จำนวนหน้า | รายละเอียด |
|---------|----------|-----------|
| Auth | 3 | Login, Register, Forgot Password |
| Onboarding | 2 | Welcome, Mode Selection |
| Main | 4 | Dashboard, Chart, AI Detail, Alerts/News |
| Trading | 2 | Trade Execution, Position Tracking |
| Settings | 2 | Settings, Profile |
| **รวม** | **13** | ไม่รวม Modal และ Sub-screens |
