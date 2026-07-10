# Images

## Brand Logo (`org_logo.png`)

**⚠️ REPLACE THE PLACEHOLDER:** Put your brand logo (icon + text combined, landscape layout) here as `org_logo.png`, overwriting the placeholder file.

It is used in two places on the **splash screen** (`lib/pages/splash_page.dart`):

1. **Center** — hero position, rendered at **`width: 200`** (height scales automatically to preserve aspect ratio)
2. **Bottom** — small branding footer, rendered at **`height: 32`** (width scales automatically)

### Guidelines

| Property | Value |
|---|---|
| **File name** | `org_logo.png` (exactly — do not rename) |
| **Format** | PNG with **transparent background** (recommended) |
| **Content** | Logo icon + brand text combined into **one landscape image** |
| **Recommended size** | **~800×200 px** (~4:1 width-to-height ratio) |
| **Minimum width** | At least **200 px** so it doesn't stretch up in the center position |
| **Background** | Must be readable on **white / light background** (splash bg is light) |
| **In case of dark theme** | If you also provide a dark variant as `org_logo_dark.png`, the splash will fall back to it automatically when needed |

### Fallback

If `org_logo.png` is missing or fails to load:

- **Center:** falls back to the square app icon (`assets/icon/icon.png`)
- **Bottom:** shows the text **"YOUR BRAND"** in bold

### Square App Icon

`assets/icon/icon.png` — the standard square app icon used for the launcher. Keep this unchanged; it is only shown if the brand logo is missing.