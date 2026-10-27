# Factory for Android — Jetpack Compose Style Reference

> Terminal war room at midnight. Adapted for mobile touch screens, this style turns your Android device into a stark black control surface. The only object on the screen is the work itself.

**Theme:** Strictly Dark Mode (No light mode variant)
**Framework:** Jetpack Compose (Material 3 overrides)

Factory operates as a terminal war room: deep black canvas, weight-400 Geist type pressed tight with negative tracking, and generous negative space. The signature move is the light card floating on a near-black ground (Bone #EEEEEE panels on Obsidian #101010 canvas), creating stark figure/ground contrast. 

Almost all interaction is carried by monochrome surfaces. Chromatic color is strictly reserved for live data states, Bluetooth connection status, and NLP audio pulse — never decoration. Components sit flat with minimal radii (3dp to 10dp) and zero shadow/elevation dependency.

## Tokens — Colors (Compose `Color.kt`)

| Name | Hex Code | Compose Name | Role in App |
|------|----------|--------------|-------------|
| Obsidian Canvas | `#101010` | `ObsidianCanvas` | `Scaffold` background, primary screen canvas |
| Carbon Lift | `#1D1A18` | `CarbonLift` | Filled action buttons, Bottom Navigation base, FABs |
| Ash Stroke | `#3D3A39` | `AshStroke` | Hairline borders, dividers, unselected icon tints |
| Graphite Mid | `#4D4947` | `GraphiteMid` | Disabled button states, secondary container fills |
| Warm Granite | `#8A8380` | `WarmGranite` | Muted body text, secondary copy, inactive tab labels |
| Pale Stone | `#B8B3B0` | `PaleStone` | Tertiary text, section eyebrows (e.g., "SERVO STATUS") |
| Bone | `#EEEEEE` | `Bone` | Primary text, light card surfaces (figures on dark ground) |
| Chalk | `#FAFAFA` | `Chalk` | High-emphasis light button fills (e.g., "CONNECT BLUETOOTH") |
| Signal Orange | `#EE6018` | `SignalOrange` | NLP active listening pulse, disconnected status, error alerts |
| Metric Green | `#A0CA92` | `MetricGreen` | Active Bluetooth connection dot, positive metrics |

## Tokens — Typography (Compose `Type.kt`)

The app uses only two font families. Download `Geist` and `Geist Mono` `.ttf` files and place them in `res/font/`.

**1. Geist (Primary)**
- **Role:** All interface text — body, headings, standard buttons.
- **Rule:** Used at `FontWeight.Normal` (400) almost universally. Authority is implied by size and negative tracking, not by bold weight.

**2. Geist Mono (Secondary)**
- **Role:** Captions, sensor labels, status tags, metric units, MAC addresses.
- **Rule:** ALWAYS uppercase, 12sp, with tight tracking. Carries the 'terminal' voice.

### Type Scale (Jetpack Compose Material 3 Mapping)

| Role | Family | Weight | Size | Line Height | Letter Spacing |
|------|--------|--------|------|-------------|----------------|
| `labelSmall` (Caption) | Geist Mono | 400 | 12.sp | 12.sp | -0.24.sp |
| `bodyMedium` (Body Sm) | Geist | 400 | 14.sp | 20.sp | 0.sp |
| `bodyLarge` (Body) | Geist | 400 | 16.sp | 24.sp | 0.sp |
| `titleLarge` (Heading) | Geist | 400 | 36.sp | 40.sp | -1.12.sp |
| `displayMedium` (Display) | Geist | 400 | 72.sp | 72.sp | -2.88.sp |

## Tokens — Spacing & Shapes

**Base unit:** 8.dp

### Spacing Scale
- `8.dp`, `16.dp`, `24.dp`, `32.dp`, `40.dp`, `56.dp`
- **Screen Padding:** 24.dp (left and right)
- **Element Gap:** 24.dp

### Shapes (`Shape.kt`)
- **Buttons / TextFields:** `RoundedCornerShape(3.dp)`
- **Cards / Modals:** `RoundedCornerShape(10.dp)`
- **Large Bottom Sheets:** `RoundedCornerShape(topStart = 20.dp, topEnd = 20.dp)`
- **Rule:** Do not use `CircleShape` for buttons unless it is a strict floating action button or connection pulse dot.

## Core Mobile Components

### 1. The Canvas (Screen Base)
Always use `Surface(color = ObsidianCanvas)` or `Scaffold(containerColor = ObsidianCanvas)`. No gradient backgrounds.

### 2. Top App Bar (Header)
- **Background:** Transparent.
- **Title:** Left-aligned, `Geist Mono`, 12.sp, Uppercase, `Bone` color. Example: "BISCO / MECHANICAL HAND".
- **Action Icon:** Right-aligned Bluetooth status dot (6.dp circle). `MetricGreen` if connected, `SignalOrange` if disconnected.

### 3. Dark Filled Button (Primary Control)
- **Role:** Standard actions (e.g., manual servo override).
- **Style:** `ButtonDefaults.buttonColors(containerColor = CarbonLift, contentColor = Bone)`.
- **Shape:** 3.dp radius.
- **Text:** 14.sp `Geist` weight 400.

### 4. Chalk Button (High-Emphasis Action)
- **Role:** Connecting Bluetooth or triggering the NLP Microphone.
- **Style:** `ButtonDefaults.buttonColors(containerColor = Chalk, contentColor = ObsidianCanvas)`.
- **Shape:** 3.dp radius.

### 5. Bone Surface Card (The Figure)
- **Role:** Displaying critical information that needs to pop out (e.g., the NLP recognized text result).
- **Style:** `CardDefaults.cardColors(containerColor = Bone, contentColor = ObsidianCanvas)`.
- **Shape:** 10.dp radius.
- **Elevation:** 0.dp (STRICTLY NO SHADOWS). Contrast creates the depth.

### 6. Metric Tile (Dashboard Grid)
- **Role:** Displaying individual servo angles or battery status.
- **Style:** A transparent `Column` with a 1.dp bottom border (`AshStroke`). 
- **Padding:** 20.dp.
- **Eyebrow Label:** `Geist Mono`, 12.sp, `PaleStone`, Uppercase.
- **Value:** `Geist`, 36.sp, `Bone`.

### 7. Status Pulse
- **Role:** Visual feedback when the microphone is recording.
- **Style:** A `Canvas` drawing a 6.dp or 12.dp circle in `SignalOrange`. Can have a subtle scaling animation to indicate listening state.

## Do's and Don'ts for Android

### Do
- Keep the `Scaffold` background `#101010` on every screen.
- Use `Geist` 400 for everything. Avoid `FontWeight.Bold`.
- Build depth through `#EEEEEE` cards on `#101010` canvas.
- Use `Geist Mono` 12.sp uppercase for eyebrows, servo IDs, MAC addresses, and status labels to signal "instrument, not marketing".
- Set `elevation = 0.dp` on all Compose `Card`, `Button`, and `Surface` components.

### Don't
- **DO NOT** use Material Design drop shadows (`shadowElevation`). Depth is built by contrast.
- **DO NOT** use primary colors (like Material Purple or Blue) for buttons. Buttons are always monochrome (`CarbonLift` or `Chalk`).
- **DO NOT** use `SignalOrange` or `MetricGreen` as button backgrounds. They are reserved exclusively for data signals, Bluetooth dots, and microphone active states.
- **DO NOT** use `CircleShape` for buttons (except for status dots). Keep the 3.dp tight corner radius to maintain the CLI/Terminal feel.