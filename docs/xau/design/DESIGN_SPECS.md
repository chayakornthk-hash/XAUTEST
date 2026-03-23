# XAU Trading Platform - Design Specifications

## 1. Design System Overview

### Brand Identity
- **ชื่อแบรนด์:** XAU AI Trader
- **คอนเซ็ปต์:** Luxury + Technology + Trust
- **อารมณ์:** มืออาชีพ น่าเชื่อถือ ทันสมัย แต่เข้าถึงง่าย

### Color Palette

```
Primary Colors:
├── Gold Primary:    #D4AF37 (ทองคำ)
├── Gold Light:      #F4D03F
├── Gold Dark:       #B8860B
└── Gold Accent:     #FFD700

Secondary Colors:
├── Dark Navy:       #0A1628 (พื้นหลังหลัก)
├── Navy:            #1A2B3C (Card Background)
├── Light Navy:      #2A3B4C (Hover/Active)
└── Border:          #3A4B5C

Semantic Colors:
├── Buy/Long:        #00C853 (เขียว)
├── Buy Light:       #69F0AE
├── Sell/Short:      #FF1744 (แดง)
├── Sell Light:      #FF8A80
├── Neutral:         #78909C (เทา)
├── Warning:         #FFC107 (เหลือง)
└── Info:            #2196F3 (ฟ้า)

Text Colors:
├── Text Primary:    #FFFFFF
├── Text Secondary:  #B0BEC5
├── Text Muted:      #78909C
└── Text Gold:       #D4AF37
```

### Typography

```
Font Family:
├── Heading:         "Inter", "Sarabun", sans-serif
├── Body:            "Inter", "Sarabun", sans-serif
├── Numbers/Data:    "JetBrains Mono", monospace
└── Thai Text:       "Sarabun", sans-serif

Hierarchy:
├── H1:              32px / Bold / Line-height 1.2
├── H2:              24px / Bold / Line-height 1.3
├── H3:              20px / SemiBold / Line-height 1.4
├── H4:              18px / SemiBold / Line-height 1.4
├── Body Large:      16px / Regular / Line-height 1.5
├── Body:            14px / Regular / Line-height 1.5
├── Caption:         12px / Regular / Line-height 1.4
└── Data:            14px / Medium / Monospace
```

### Spacing System

```
Base Unit: 4px

Spacing Scale:
├── xs:              4px
├── sm:              8px
├── md:              16px
├── lg:              24px
├── xl:              32px
├── 2xl:             48px
└── 3xl:             64px

Border Radius:
├── sm:              4px
├── md:              8px
├── lg:              12px
├── xl:              16px
└── full:            9999px
```

---

## 2. Component Library

### Buttons

```
Primary Button:
├── Background:      #D4AF37
├── Text:            #0A1628
├── Hover:           #F4D03F
├── Active:          #B8860B
├── Border Radius:   8px
├── Padding:         12px 24px
├── Font:            SemiBold, 14px
└── Shadow:          0 2px 8px rgba(212,175,55,0.3)

Secondary Button:
├── Background:      transparent
├── Border:          1px solid #D4AF37
├── Text:            #D4AF37
├── Hover:           rgba(212,175,55,0.1)
└── Padding:         12px 24px

Signal Button - Buy:
├── Background:      #00C853
├── Text:            #FFFFFF
├── Hover:           #69F0AE
└── Shadow:          0 2px 8px rgba(0,200,83,0.3)

Signal Button - Sell:
├── Background:      #FF1744
├── Text:            #FFFFFF
├── Hover:           #FF8A80
└── Shadow:          0 2px 8px rgba(255,23,68,0.3)
```

### Cards

```
Dashboard Card:
├── Background:      #1A2B3C
├── Border:          1px solid #3A4B5C
├── Border Radius:   12px
├── Padding:         16px
├── Shadow:          0 4px 12px rgba(0,0,0,0.2)
└── Hover:           border-color: #D4AF37

Signal Card - Buy:
├── Background:      rgba(0,200,83,0.1)
├── Border Left:     4px solid #00C853
├── Border Radius:   8px
└── Padding:         16px

Signal Card - Sell:
├── Background:      rgba(255,23,68,0.1)
├── Border Left:     4px solid #FF1744
├── Border Radius:   8px
└── Padding:         16px
```

### Data Display

```
Price Display (Large):
├── Font:            JetBrains Mono, 32px, Bold
├── Color:           #FFFFFF
├── Decimal:         Different color (#78909C)
└── Example:         2,347<span style="color:#78909C">.50</span>

Price Change:
├── Positive:        #00C853 (▲ +2.45%)
├── Negative:        #FF1744 (▼ -1.23%)
└── Font:            14px, Medium

Confidence Score:
├── High (80-100%):  #00C853
├── Medium (50-79%): #FFC107
├── Low (0-49%):     #78909C
└── Display:         Circular progress + Number
```

### Navigation

```
Bottom Navigation (Mobile):
├── Background:      #1A2B3C
├── Active Item:     #D4AF37
├── Inactive Item:   #78909C
├── Height:          64px
└── Items:           Dashboard | Chart | Alerts | Settings

Sidebar (Desktop):
├── Width:           240px
├── Background:      #0A1628
├── Active Item:     #D4AF37 (background: #1A2B3C)
└── Item Height:     48px
```

---

## 3. Screen Specifications

### Screen 1: Login/Register

**Layout:**
- Centered card, max-width 400px
- Full-height gradient background (Dark Navy to Navy)
- Logo ด้านบน

**Components:**
- Input: Email, Password
- Button: Primary (Login), Secondary (Register)
- Social Login: Google, Line (สำหรับไทย)

### Screen 2: Dashboard (Newbie)

**Layout:**
- Single column, scrollable
- Padding: 16px
- Gap between cards: 16px

**Sections:**
1. **Header** - สวัสดี + วันที่ + Settings icon
2. **Portfolio Summary Card**
   - กำไร/ขาดทุนรวม (Big Number)
   - เปอร์เซ็นต์เปลี่ยนแปลง
   - กราฟเส้นง่าย (7 วัน)
3. **AI Signal Card** (Prominent)
   - Signal Badge (Buy/Sell)
   - Confidence Score
   - Entry Price
   - Stop Loss / Take Profit
   - CTA: "ดูรายละเอียด"
4. **Quick Actions Grid** (2x2)
   - [เปิดกราฟ] [ดูสัญญาณ]
   - [ตั้ง Alert] [ประวัติ]
5. **Recent Trades List**
   - 5 รายการล่าสุด
   - P&L แต่ละรายการ

### Screen 3: Dashboard (Pro)

**Layout:**
- Multi-column grid
- Left: Watchlist + Positions (300px)
- Center: Main Chart (flex)
- Right: AI Panel + Order Book (280px)

**Sections:**
1. **Watchlist**
   - Symbol, Price, Change%, Sparkline
2. **Multi-Chart View**
   - Main: XAU/USD H1
   - Sub: M15, H4 (เล็กกว่า)
3. **AI Analysis Panel**
   - Signal with Confidence
   - Trend Analysis
   - Support/Resistance Levels
   - Risk:Reward Ratio
4. **Open Positions**
   - Table view
   - Current P&L (real-time)

### Screen 4: Chart Analysis

**Layout:**
- Full screen
- Top: Toolbar
- Main: Chart area
- Bottom/Slide: Indicator panel

**Features:**
- TradingView-style chart หรือ Lightweight Charts
- Drawing tools: Trend line, Support/Resistance, Fibonacci
- Timeframes: M1, M5, M15, M30, H1, H4, D1, W1, M1
- Indicators: MA, RSI, MACD, Bollinger Bands, Volume
- AI Overlay: Signal zones, Prediction areas

### Screen 5: AI Signal Detail

**Layout:**
- Scrollable vertical
- Hero section ด้านบน

**Sections:**
1. **Signal Hero**
   - ไอคอนใหญ่ (Buy/Sell)
   - Confidence Score วงกลม
   - Timestamp
2. **Price Information**
   - Current Price
   - Recommended Entry
   - Stop Loss
   - Take Profit 1, 2, 3
3. **Analysis Breakdown**
   - Trend Analysis (ข้อความ + กราฟเล็ก)
   - Technical Indicators (ตาราง)
   - Market Sentiment
   - News Impact
4. **Risk Calculator**
   - เงินทุนของผู้ใช้
   - Risk % ที่ยอมรับได้
   - Lot Size ที่แนะนำ
   - Max Loss บาท
5. **Action Buttons**
   - [เปิด Position] (ถ้ายังไม่มี)
   - [ตั้ง Alert]
   - [แชร์]

### Screen 6: Alerts & News

**Layout:**
- Tab-based: Alerts | News | Economic Calendar

**Alerts Tab:**
- Active alerts list
- Create alert button (FAB)
- Alert item: Symbol, Condition, Status

**News Tab:**
- Filter: All | Technical | Fundamental | AI
- News card: Image, Title, Time, Impact level
- AI Insights: สรุปข่าว + ผลต่อราคา

---

## 4. Responsive Breakpoints

```
Mobile:       < 640px   (Single column, bottom nav)
Tablet:       640-1024px (2 columns, sidebar collapsible)
Desktop:      > 1024px  (Multi-column, fixed sidebar)
Wide:         > 1440px  (Full multi-chart layout)
```

### Mobile Adaptations
- Cards stack vertically
- Bottom navigation
- Swipe gestures
- Simplified charts
- Full-screen modals

### Desktop Adaptations
- Multi-panel layouts
- Drag and drop
- Right-click menus
- Keyboard shortcuts
- Resizable panels

---

## 5. Animations & Interactions

### Micro-interactions

```
Button Hover:
├── Duration:        200ms
├── Easing:          ease-out
└── Effect:          Scale 1.02 + Shadow increase

Card Hover:
├── Duration:        150ms
└── Effect:          Border color change + Y translate -2px

Signal Appearance:
├── Duration:        500ms
├── Easing:          spring
└── Effect:          Scale from 0.8 + Fade in

Price Update:
├── Flash Green:     #00C853 (when price up)
├── Flash Red:       #FF1744 (when price down)
└── Duration:        300ms

Loading States:
├── Skeleton:        Pulse animation
├── Spinner:         Rotating gold circle
└── Progress:        Linear with gold color
```

### Page Transitions

```
Slide (Mobile):
├── Direction:       Horizontal
├── Duration:        300ms
└── Easing:          ease-in-out

Fade (Desktop):
├── Duration:        200ms
└── Easing:          ease-out
```

---

## 6. Icons & Imagery

### Icon Set
- **Library:** Lucide React หรือ Heroicons
- **Style:** Outlined, 2px stroke
- **Size:** 20px (default), 24px (large)
- **Color:** Inherit from text

### Key Icons
- Dashboard: LayoutDashboard
- Chart: CandlestickChart
- Signal: Zap
- Alert: Bell
- Settings: Settings
- Buy: TrendingUp
- Sell: TrendingDown
- Profit: ArrowUpRight
- Loss: ArrowDownRight

### Imagery Style
- Abstract geometric patterns
- Gold/Dark blue color scheme
- Subtle gradients
- No real people photos (ใช้ illustration แทน)

---

## 7. Accessibility

### Color Contrast
- ทุกข้อความต้องผ่าน WCAG AA (4.5:1)
- ข้อความใหญ่ (18px+) ต้องผ่าน 3:1
- ไม่ใช้สีอย่างเดียวบอกสถานะ (ต้องมี icon/ข้อความประกอบ)

### Interactive Elements
- Touch target ขั้นต่ำ 44x44px
- Focus state ชัดเจน
- Keyboard navigation รองรับทุก feature

### Motion
- Respect `prefers-reduced-motion`
- Animation ไม่กระพริบเร็วเกิน 3 ครั้ง/วินาที
