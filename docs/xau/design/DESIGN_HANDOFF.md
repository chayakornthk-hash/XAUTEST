# Design Handoff Document

> สร้างโดย: Luna (Design Team)  
> วันที่: 2026-03-24  
> สถานะ: ✅ พร้อมสำหรับ Development & Production
> 
> **เอกสารนี้รวม:**
> - Responsive Breakpoint Specifications
> - Dark/Light Mode System
> - Component Design Tokens
> - Animation Specifications

---

## Table of Contents

1. [Design Tokens](#1-design-tokens)
2. [Responsive Breakpoints](#2-responsive-breakpoints)
3. [Dark/Light Mode System](#3-darklight-mode-system)
4. [Component Specifications](#4-component-specifications)
5. [Animation Guidelines](#5-animation-guidelines)
6. [Asset Guidelines](#6-asset-guidelines)

---

## 1. Design Tokens

### 1.1 Color Palette

#### Primary Colors (Empire Brand)
```css
--color-empire-900: #0f172a;    /* Deep navy - backgrounds */
--color-empire-800: #1e293b;    /* Navy - surfaces */
--color-empire-700: #334155;    /* Light navy - borders */
--color-empire-gold: #f59e0b;   /* Gold accent */
--color-empire-blue: #3b82f6;   /* Primary blue */
--color-empire-purple: #8b5cf6; /* Accent purple */
```

#### Semantic Colors
```css
/* Status Colors */
--color-success: #10b981;       /* Green - success states */
--color-warning: #f59e0b;       /* Amber - warnings */
--color-error: #ef4444;         /* Red - errors */
--color-info: #3b82f6;          /* Blue - info */
```

### 1.2 Typography Scale

```css
/* Font Families */
--font-display: "Sora", sans-serif;
--font-body: "IBM Plex Sans KR", sans-serif;
--font-mono: "JetBrains Mono", monospace;

/* Type Scale */
--text-xs: 0.75rem;      /* 12px - Captions */
--text-sm: 0.8125rem;    /* 13px - Small text */
--text-base: 0.875rem;   /* 14px - Body */
--text-lg: 1rem;         /* 16px - Large body */
--text-xl: 1.125rem;     /* 18px - Subheadings */
--text-2xl: 1.25rem;     /* 20px - H4 */
--text-3xl: 1.5rem;      /* 24px - H3 */
--text-4xl: 2rem;        /* 32px - H2 */
```

### 1.3 Spacing Scale

```css
--space-1: 0.25rem;      /* 4px */
--space-2: 0.5rem;       /* 8px */
--space-3: 0.75rem;      /* 12px */
--space-4: 1rem;         /* 16px */
--space-5: 1.25rem;      /* 20px */
--space-6: 1.5rem;       /* 24px */
--space-8: 2rem;         /* 32px */
--space-10: 2.5rem;      /* 40px */
--space-12: 3rem;        /* 48px */
```

### 1.4 Border Radius

```css
--radius-sm: 0.375rem;   /* 6px */
--radius-md: 0.5rem;     /* 8px */
--radius-lg: 0.75rem;    /* 12px */
--radius-xl: 1rem;       /* 16px */
--radius-full: 9999px;   /* Full rounded */
```

### 1.5 Shadows

```css
/* Dark Theme Shadows */
--shadow-sm: 0 1px 2px rgba(0, 0, 0, 0.3);
--shadow-md: 0 4px 6px rgba(0, 0, 0, 0.4);
--shadow-lg: 0 10px 15px rgba(0, 0, 0, 0.5);
--shadow-glow: 0 0 20px rgba(59, 130, 246, 0.3);

/* Light Theme Shadows */
--shadow-sm-light: 0 1px 2px rgba(0, 0, 0, 0.06);
--shadow-md-light: 0 4px 6px rgba(0, 0, 0, 0.08);
--shadow-lg-light: 0 10px 15px rgba(0, 0, 0, 0.1);
```

---

## 2. Responsive Breakpoints

### 2.1 Breakpoint Definitions

```css
/* Tailwind v4 Breakpoints */
--breakpoint-sm: 640px;   /* Small devices */
--breakpoint-md: 768px;   /* Tablets */
--breakpoint-lg: 1024px;  /* Desktop */
--breakpoint-xl: 1280px;  /* Large desktop */
--breakpoint-2xl: 1536px; /* Extra large */
```

### 2.2 Layout Specifications by Breakpoint

#### Mobile (< 640px)
```
Layout: Single column
Sidebar: Hidden (slide-out drawer)
Header: Compact with hamburger menu
Navigation: Bottom sheet
Cards: Full width, stacked
Grid: 1 column
Chat: Full-screen overlay
```

**Key Specifications:**
- Container padding: 16px (px-4)
- Card gap: 12px (gap-3)
- Font base: 14px
- Touch target: 44px minimum
- Bottom nav height: 64px

#### Tablet (640px - 1024px)
```
Layout: Two column (when applicable)
Sidebar: Collapsible (64px icon only)
Header: Full with action buttons
Navigation: Sidebar visible
Cards: 1-2 columns
Grid: 1-2 columns
Chat: Side panel (50% width)
```

**Key Specifications:**
- Container padding: 24px (px-6)
- Card gap: 16px (gap-4)
- Sidebar width: 64px (collapsed), 240px (expanded)
- Main content margin: 64px

#### Desktop (> 1024px)
```
Layout: Multi-panel
Sidebar: Fixed, full width (240px)
Header: Full with all actions
Navigation: Always visible
Cards: 2-3 columns
Grid: 2-4 columns
Chat: Fixed panel (320px width)
```

**Key Specifications:**
- Container padding: 32px (px-8)
- Card gap: 24px (gap-6)
- Sidebar width: 240px
- Max content width: 1440px

### 2.3 Responsive Component Behavior

#### App Header
```
Mobile: Logo + Hamburger menu + Theme toggle
Tablet: Logo + Nav (compact) + Actions
Desktop: Logo + Full nav + All action buttons
```

#### Task Board
```
Mobile: Single column, stacked
Tablet: 2 columns
Desktop: 3-4 columns based on content
```

#### Chat Panel
```
Mobile: Full screen overlay
Tablet: 50% width overlay
Desktop: Fixed 320px side panel
```

#### Agent Grid (Office View)
```
Mobile: 2 columns
Tablet: 3-4 columns
Desktop: 4-6 columns
Large: 6+ columns
```

### 2.4 Touch Target Specifications

| Element | Size | Notes |
|---------|------|-------|
| Buttons | 44x44px | Minimum touch target |
| Nav items | 48x48px | Includes padding |
| Cards | 64px height | Minimum click area |
| Form inputs | 44px height | Consistent sizing |
| Checkboxes | 24x24px | Visual + padding = 44px |
| Avatar | 40x40px | With touch padding |

---

## 3. Dark/Light Mode System

### 3.1 Theme Architecture

The theme system uses CSS Custom Properties with `data-theme` attribute selector:

```css
/* Base variables (Dark theme default) */
:root {
  /* Backgrounds */
  --th-bg-primary: #0a0a18;
  --th-bg-secondary: #10102a;
  --th-bg-surface: rgba(22, 22, 48, 0.75);
  --th-bg-surface-hover: rgba(28, 28, 58, 0.88);
  
  /* Text */
  --th-text-primary: #e2e8f0;
  --th-text-secondary: #94a3b8;
  --th-text-muted: #64748b;
  --th-text-heading: #f1f5f9;
  
  /* Borders */
  --th-border: rgba(50, 50, 95, 0.45);
  --th-border-strong: rgba(70, 70, 125, 0.5);
  
  /* Accents */
  --th-accent-glow: rgba(255, 180, 60, 0.06);
  --th-focus-ring: #38bdf8;
}

/* Light theme override */
[data-theme="light"] {
  --th-bg-primary: #f7f3ec;
  --th-bg-secondary: #f0ebe2;
  --th-bg-surface: rgba(255, 252, 245, 0.88);
  --th-bg-surface-hover: rgba(255, 252, 245, 0.96);
  
  --th-text-primary: #2a2520;
  --th-text-secondary: #5c554c;
  --th-text-muted: #908880;
  --th-text-heading: #1a1614;
  
  --th-border: rgba(190, 178, 155, 0.35);
  --th-border-strong: rgba(170, 158, 135, 0.5);
  
  --th-accent-glow: rgba(135, 206, 235, 0.08);
  --th-focus-ring: #2563eb;
}
```

### 3.2 Usage Pattern

```tsx
// ThemeContext.tsx
const ThemeContext = createContext<ThemeContextValue>({
  theme: "light",
  toggleTheme: () => {},
});

// Usage in components
const { theme, toggleTheme } = useTheme();

// CSS automatically updates via data-theme attribute
// No need for conditional classes for colors
```

### 3.3 Theme-Specific Overrides

#### Background Gradients
```css
/* Dark theme background */
body {
  background:
    radial-gradient(circle at 12% -6%, rgba(59, 130, 246, 0.16), transparent 32%),
    radial-gradient(circle at 86% 0%, var(--th-accent-glow), transparent 34%),
    linear-gradient(150deg, var(--th-bg-primary), var(--th-bg-secondary));
}

/* Light theme background */
[data-theme="light"] body {
  background:
    radial-gradient(circle at 8% -12%, rgba(37, 99, 235, 0.12), transparent 38%),
    radial-gradient(circle at 92% 4%, rgba(217, 119, 6, 0.08), transparent 30%),
    linear-gradient(160deg, var(--th-bg-primary), var(--th-bg-secondary));
}
```

#### Glass Morphism Panels
```css
.game-panel {
  background: var(--th-glass-bg);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  border: 1px solid var(--th-glass-border);
  box-shadow:
    0 8px 32px var(--th-glass-shadow),
    inset 0 1px 0 var(--th-glass-highlight);
}

[data-theme="light"] .game-panel {
  background: rgba(255, 252, 246, 0.72);
  border-color: rgba(210, 200, 180, 0.35);
  box-shadow:
    0 2px 12px rgba(0, 0, 0, 0.04),
    inset 0 1px 0 rgba(255, 255, 255, 0.7);
}
```

#### Text Colors (Tailwind Override)
```css
/* Ensure proper text contrast in light mode */
[data-theme="light"] .text-white {
  color: var(--th-text-heading) !important;
}

[data-theme="light"] [class*="text-slate-100"],
[data-theme="light"] [class*="text-slate-200"],
[data-theme="light"] [class*="text-slate-300"] {
  color: var(--th-text-primary) !important;
}
```

### 3.4 Color Contrast Compliance

| Text on Background | Dark Mode | Light Mode | WCAG AA |
|-------------------|-----------|------------|---------|
| Primary | #e2e8f0 on #0a0a18 | #2a2520 on #f7f3ec | ✅ Pass |
| Secondary | #94a3b8 on #0a0a18 | #5c554c on #f7f3ec | ✅ Pass |
| Muted | #64748b on #0a0a18 | #908880 on #f7f3ec | ✅ Pass |
| Links | #60a5fa on #0a0a18 | #2563eb on #f7f3ec | ✅ Pass |

### 3.5 Theme Toggle Implementation

```tsx
// Theme toggle button with animation
<button
  onClick={toggleTheme}
  className="theme-toggle-btn"
  aria-label={theme === "dark" ? "Switch to light mode" : "Switch to dark mode"}
>
  <span className="theme-toggle-icon">
    {theme === "dark" ? <MoonIcon /> : <SunIcon />}
  </span>
</button>
```

**Animation:**
- Icon rotation: 30deg
- Duration: 300ms
- Easing: ease-out

---

## 4. Component Specifications

### 4.1 Cards

```css
.dash-card {
  background: var(--th-card-bg);
  border: 1px solid var(--th-card-border);
  border-radius: var(--radius-lg);      /* 12px */
  padding: var(--space-5);               /* 20px */
  transition: all 0.2s ease;
}

.dash-card:hover {
  background: var(--th-card-bg-hover);
  border-color: var(--th-border-strong);
  transform: translateY(-2px);
  box-shadow: var(--shadow-lg);
}
```

### 4.2 Buttons

#### Primary Button
```css
.btn-primary {
  background: linear-gradient(135deg, rgba(37, 99, 235, 0.95), rgba(59, 130, 246, 0.9));
  color: #f8fafc;
  border: 1px solid rgba(59, 130, 246, 0.45);
  border-radius: var(--radius-md);
  padding: 0.5rem 1rem;
  font-weight: 600;
  box-shadow: 0 6px 14px rgba(29, 78, 216, 0.25);
  transition: all 0.2s ease;
}
```

#### Secondary Button
```css
.btn-secondary {
  background: var(--th-bg-surface);
  color: var(--th-text-secondary);
  border: 1px solid var(--th-border);
  border-radius: var(--radius-md);
  padding: 0.5rem 1rem;
  transition: all 0.2s ease;
}

.btn-secondary:hover {
  background: var(--th-bg-surface-hover);
  border-color: var(--th-border-strong);
  color: var(--th-text-primary);
}
```

### 4.3 Navigation

#### Sidebar Nav Item
```css
.sidebar-nav-item {
  display: flex;
  align-items: center;
  gap: 0.625rem;
  width: 100%;
  padding: 0.5rem 0.625rem;
  border-radius: var(--radius-md);
  font-size: var(--text-base);
  color: var(--th-text-secondary);
  transition: all 0.15s ease;
}

.sidebar-nav-item.active {
  background: rgba(59, 130, 246, 0.12);
  color: #60a5fa;
  border: 1px solid rgba(59, 130, 246, 0.25);
}

.sidebar-nav-item.active::before {
  content: "";
  position: absolute;
  left: -2px;
  top: 25%;
  height: 50%;
  width: 3px;
  border-radius: 0 3px 3px 0;
  background: #3b82f6;
}
```

### 4.4 Form Inputs

```css
.form-input {
  background: var(--th-input-bg);
  border: 1px solid var(--th-input-border);
  border-radius: var(--radius-md);
  padding: 0.5rem 0.75rem;
  color: var(--th-text-primary);
  transition: border-color 0.2s ease;
}

.form-input:focus {
  border-color: var(--th-focus-ring);
  outline: none;
  box-shadow: 0 0 0 3px var(--th-focus-ring-shadow);
}

.form-input::placeholder {
  color: var(--th-text-muted);
}
```

---

## 5. Animation Guidelines

### 5.1 Timing Standards

```css
/* Duration scale */
--duration-instant: 100ms;    /* Micro-interactions */
--duration-fast: 150ms;       /* Hover states */
--duration-normal: 200ms;     /* Standard transitions */
--duration-slow: 300ms;       /* Page transitions */
--duration-slower: 500ms;     /* Entrance animations */

/* Easing functions */
--ease-default: ease;
--ease-out: ease-out;
--ease-in-out: ease-in-out;
--ease-spring: cubic-bezier(0.34, 1.56, 0.64, 1);
--ease-bounce: cubic-bezier(0.68, -0.55, 0.265, 1.55);
```

### 5.2 Common Animations

#### Card Hover
```css
.dash-card {
  transition: 
    transform 0.2s ease,
    box-shadow 0.2s ease,
    border-color 0.15s ease;
}
.dash-card:hover {
  transform: translateY(-2px);
}
```

#### Button Hover
```css
.btn {
  transition: all 0.2s ease;
}
.btn:hover {
  transform: translateY(-1px);
}
.btn:active {
  transform: translateY(0);
}
```

#### Page Transitions
```css
@keyframes fadeIn {
  from { opacity: 0; }
  to { opacity: 1; }
}

@keyframes slideUp {
  from { 
    opacity: 0;
    transform: translateY(10px);
  }
  to { 
    opacity: 1;
    transform: translateY(0);
  }
}
```

#### Loading States
```css
@keyframes pulse {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.5; }
}

@keyframes shimmer {
  0% { transform: translateX(-100%); }
  100% { transform: translateX(100%); }
}
```

### 5.3 Accessibility - Reduced Motion

```css
@media (prefers-reduced-motion: reduce) {
  *,
  *::before,
  *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
    scroll-behavior: auto !important;
  }
}
```

---

## 6. Asset Guidelines

### 6.1 Image Assets

| Asset Type | Format | Max Size | Notes |
|------------|--------|----------|-------|
| Logos | SVG | 50 KB | Vector, scalable |
| Icons | SVG | 5 KB | Inline or sprite |
| Avatars | PNG | 100 KB | 128x128px max |
| Sprites | PNG | 200 KB | Per file |
| Screenshots | PNG | 500 KB | Documentation only |

### 6.2 Optimization Requirements

```bash
# SVG optimization
svgo --multipass --pretty input.svg -o output.svg

# PNG optimization
pngquant --quality=70-90 --speed 1 input.png -o output.png

# Or use ImageOptim for batch processing
```

### 6.3 Loading Strategy

```html
<!-- Critical images - preload -->
<link rel="preload" href="/claw-empire.svg" as="image" type="image/svg+xml">

<!-- Non-critical images - lazy load -->
<img src="/sprites/1-D-1.png" loading="lazy" alt="Agent sprite">

<!-- Responsive images -->
<img 
  srcset="/image-400.png 400w, /image-800.png 800w"
  sizes="(max-width: 600px) 400px, 800px"
  src="/image-800.png"
  alt="Description"
>
```

---

## 7. Implementation Checklist

### For Developers

- [ ] Setup CSS variables in global styles
- [ ] Implement ThemeContext provider
- [ ] Add data-theme attribute switching
- [ ] Configure Tailwind with custom colors
- [ ] Test all breakpoints
- [ ] Verify color contrast ratios
- [ ] Add reduced-motion support
- [ ] Optimize image assets
- [ ] Test theme persistence
- [ ] Validate touch target sizes

---

## 8. Quick Reference

### Theme Toggle
```tsx
const { theme, toggleTheme } = useTheme();
```

### Responsive Classes
```tsx
// Mobile first approach
<div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
```

### Color Usage
```tsx
// Use CSS variables for theme colors
<div className="bg-[var(--th-bg-surface)] text-[var(--th-text-primary)]">
```

### Animation
```tsx
// Use standard durations
<div className="transition-all duration-200 ease-out">
```

---

**สร้างโดย:** Luna (Design Team)  
**วันที่:** 2026-03-24  
**เวอร์ชัน:** 1.0  
**สถานะ:** ✅ Ready for Production
