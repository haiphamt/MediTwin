---
name: MediTwin Design System
colors:
  surface: '#f8f9ff'
  surface-dim: '#cbdbf5'
  surface-bright: '#f8f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#eff4ff'
  surface-container: '#e5eeff'
  surface-container-high: '#dce9ff'
  surface-container-highest: '#d3e4fe'
  on-surface: '#0b1c30'
  on-surface-variant: '#424753'
  inverse-surface: '#213145'
  inverse-on-surface: '#eaf1ff'
  outline: '#727784'
  outline-variant: '#c2c6d5'
  surface-tint: '#095bbf'
  primary: '#00418f'
  on-primary: '#ffffff'
  primary-container: '#0058bc'
  on-primary-container: '#c3d4ff'
  inverse-primary: '#adc6ff'
  secondary: '#0058bc'
  on-secondary: '#ffffff'
  secondary-container: '#0070eb'
  on-secondary-container: '#fefcff'
  tertiary: '#004b57'
  on-tertiary: '#ffffff'
  tertiary-container: '#006574'
  on-tertiary-container: '#60e5ff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#d8e2ff'
  primary-fixed-dim: '#adc6ff'
  on-primary-fixed: '#001a41'
  on-primary-fixed-variant: '#004494'
  secondary-fixed: '#d8e2ff'
  secondary-fixed-dim: '#adc6ff'
  on-secondary-fixed: '#001a41'
  on-secondary-fixed-variant: '#004493'
  tertiary-fixed: '#a4eeff'
  tertiary-fixed-dim: '#3ad8f4'
  on-tertiary-fixed: '#001f25'
  on-tertiary-fixed-variant: '#004e5a'
  background: '#f8f9ff'
  on-background: '#0b1c30'
  surface-variant: '#d3e4fe'
typography:
  display-lg:
    fontFamily: Manrope
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
  headline-md:
    fontFamily: Manrope
    fontSize: 20px
    fontWeight: '700'
    lineHeight: 28px
  headline-sm:
    fontFamily: Manrope
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Manrope
    fontSize: 16px
    fontWeight: '500'
    lineHeight: 24px
  body-md:
    fontFamily: Manrope
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-sm:
    fontFamily: Manrope
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 18px
  label-md:
    fontFamily: Manrope
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Manrope
    fontSize: 10px
    fontWeight: '500'
    lineHeight: 14px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 4px
  xs: 8px
  sm: 12px
  md: 16px
  lg: 24px
  xl: 32px
  gutter: 16px
  margin-mobile: 20px
---

## Brand & Style

This design system is built for the medical sector, focusing on trust, clarity, and accessibility. The visual narrative balances a modern **Corporate / Modern** aesthetic with **soft organic shapes** to reduce user anxiety common in healthcare environments.

The brand personality is authoritative yet approachable. It utilizes a predominantly white and light-gray environment to signify cleanliness, accented by a deep medical blue that conveys expertise. Key characteristics include high legibility, generous whitespace for information density management, and a distinct "bubble-cap" header style that provides a unique brand identifier across mobile screens.

## Colors

The palette is centered on a monochromatic blue scale to maintain professional rigor. 
- **Primary Blue (#0058bc):** Used for primary actions and core branding elements.
- **Secondary Blue (#0070eb):** Used for interactive states and decorative backgrounds to provide depth.
- **Tertiary Cyan (#00c4df):** Reserved for highlight moments, success states, or informational badges (like "Add Patient").
- **Neutral Grays:** A slate-based neutral palette ensures that text remains legible while maintaining a soft contrast against the pure white surfaces.

Backgrounds utilize a very subtle off-white to allow pure white cards to "pop" via elevation and shadows.

## Typography

**Manrope** is used exclusively to maintain a modern, technical, yet friendly atmosphere. The type scale is optimized for high readability of medical data.

- **Headlines:** Use Bold (700) or SemiBold (600) weights to create a clear information hierarchy.
- **Body:** Uses Medium (500) for primary content to ensure it feels substantial on high-resolution displays, and Regular (400) for long-form descriptions.
- **Color usage:** Primary text should use a dark slate (#1e293b), while secondary descriptions use a lighter neutral (#64748b) to recede. Use the primary blue only for interactive links or primary headings.

## Layout & Spacing

This design system utilizes a **Fluid Grid** for mobile devices with fixed side margins of 20px. 

- **Vertical Rhythm:** Elements are spaced using an 8px-based scale. Related items (like a label and its input) use 8px, while distinct sections (like 'Services' and 'Articles') use 24px-32px spacing.
- **The Header "Capsule":** A signature layout element where the top 25% of the screen is a solid Primary Blue container with a large 40px bottom-border-radius, creating a "dip" effect that frames the main content.
- **Content Grouping:** Cards should have internal padding of 16px to 20px to ensure touch targets are comfortable and text doesn't feel cramped.

## Elevation & Depth

Visual hierarchy is established through **Tonal Layers** and **Ambient Shadows**.

1.  **Level 0 (Background):** The base layer is #f8fafc.
2.  **Level 1 (Cards):** Surfaces are pure white (#ffffff) with a soft, diffused shadow.
    - *Shadow Profile:* 0px offset-y, 10px blur, 0% opacity black, tinted with the primary blue at 4% (e.g., `rgba(0, 88, 188, 0.04)`).
3.  **Level 2 (Active States/Floating):** Use a more pronounced shadow (20px blur) to indicate elements that are being dragged or are currently active.

Outlines are avoided unless they are ultra-light (1px #e2e8f0) to separate identical white elements on a white background.

## Shapes

The shape language is high-radius and friendly, avoiding sharp corners to maintain a "gentle" medical feel.

- **Containers/Cards:** Use a large **24px radius** for all major content containers, news cards, and promotion banners.
- **Buttons & Inputs:** Use a **12px radius** to provide a distinct look from the outer containers while remaining soft.
- **Icon Enclosures:** Small circular backgrounds (pill or 100% radius) are used for icons within service lists to create "targets" for the eye.

## Components

### Buttons
- **Primary:** Solid #0058bc fill with white text, 12px radius. Height: 48px for mobile.
- **Secondary:** White fill with 1px #0058bc border and primary blue text.
- **Ghost:** Primary blue text with no background, used for "See all" or "Cancel" actions.

### Cards
- Standard cards feature 24px corner radius and a light 1px border (#f1f5f9) or a soft shadow. 
- **Article Cards:** Horizontal orientation with a 12px rounded image thumbnail on the left and text on the right.

### Input Fields
- 12px radius, light gray background (#f1f5f9) or white with a light border. 
- Icons (Search, User, Lock) should be centered vertically and use the neutral-400 color.

### Navigation Bar
- A floating or fixed bottom bar with a white background. 
- Use a "Active Indicator" that highlights the current icon in Primary Blue, while inactive icons remain in neutral slate.

### Chips & Badges
- Used for categories (e.g., "Popular", "Discount"). These should have an 8px radius and use low-saturation versions of the status colors (e.g., light red background with dark red text for "Discount").