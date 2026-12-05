# aiphotokit





You are helping me refactor my existing Flutter app into a theme-based AI photo app. Keep my current Flutter project structure, state management, and existing backend/API calls for image generation. Do not rewrite things that already work (auth, purchases, photo upload, generation call). Refactor and extend them.

TECH CONTEXT
- Framework: Flutter (Dart). Follow the conventions and packages already used in my project (state management, routing, networking). Only add a new package if there is a clear benefit, and tell me why.
- Target: iOS.

EFFICIENCY AND SIMPLIFICATION (important)
While scanning the project, actively look for inefficiencies and ways to make the app simpler, faster, or easier to maintain. Examples: duplicated widgets or logic, hardcoded colors and strings, large build methods, unnecessary rebuilds, heavy images loaded without caching, unused packages or dead code, inconsistent state handling, and slow or redundant API calls.
- If you find something that would make this refactor easier or the app better, tell me and propose the change, even if I did not ask for it.
- Group your findings in the plan as: "Must fix for this design", "Recommended improvements", and "Optional".
- Do not apply these extra changes without my approval. Explain the benefit of each in one sentence.

GOAL
Turn the current app into ONE template where all themes (Valentine's, Christmas, etc.) are driven by a single config. Adding or switching a theme must require only editing data, not code.

STEP 1: THEME CONFIG (do this first) (current version in data.json)
Create a typed theme model in Dart (e.g. an AppTheme class with a JSON or Dart-const source in a themes/ folder). Each theme contains:
- id, name (as a localization key, not hardcoded text)
- season: seasonal or evergreen, plus optional startDate/endDate for auto-activation
- palette: primary, secondary, accent, background (dark neutral base), card, text
- icon: asset reference
- cards: list of style cards, each with id, title key, example image asset, and the generation prompt (see data.json for example)
- loadingMessages: list of localization keys (e.g. "Adding roses...")
Add a single activeTheme / currentSeason setting that controls what appears at the top of Home.
Expose the active theme through a ThemeProvider (using the state management already in my project) that builds Flutter's ThemeData and a ThemeExtension for custom colors, so widgets never hardcode colors.

Example:

{
  "id": "valentines",
  "name": "theme_valentines",
  "season": "seasonal",
  "priority": 1,
  "startDate": "02-01",
  "endDate": "02-15",
  "palette": {
    "primary": "#E85D75",
    "secondary": "#AD4969",
    "accent": "#FFC0CB",
    "background": "#151315",
    "card": "#252125",
    "text": "#FFFFFF"
  },
  "icon": "assets/themes/valentines/icon.png",
  "cards": [
    {
      "id": "romantic_portrait",
      "title": "valentines_romantic_portrait",
      "image": "assets/themes/valentines/romantic.png",
      "prompt": "..."
    }
  ],
  "loadingMessages": [
    "Adding roses",
    "Creating magic"
  ]
}


STEP 2: CORE FLOW (3 taps to a result)
1. Pick a theme: grid of big visual cards showing example result images, not text.
2. Upload a photo: one big button with the tip "Face clearly visible, good light". Support multiple faces (couples and groups). Show "We don't store your photos" on this screen.
3. Generate and share: progress animation with rotating fun messages from the active theme's loadingMessages, then the result with Share, Save, and Try Another as the main buttons.

STEP 3: SCREENS
- Home: current season's themes at the top, evergreen themes below, in a visual grid.
- Result: large image, share buttons on top, always a "Make another" button.
- Credits/paywall: credit packs with clear value, a "Best value" badge on the 30-credit pack, and price per image shown on each pack. (handled by revenucat)
- Gallery/history: saved results, stored locally on device.
- Settings: privacy info, delete data, and Restore Purchases (required by Apple).

STEP 4: CONVERSION LOGIC
- Show example results and let the user pick a theme BEFORE any paywall.
- Give 1 free generation that is watermarked or low-res.
- Show the result with button generate HD version, show buy credits paywall.
- Since 1 free generation has been provided but a persistant flag that all new generation show paywall unless there are credits.

STEP 5: VISUAL STYLE
- Dark neutral base so photos stand out; theme colors only for accents, buttons, and badges, all read from the theme config.
- Big images, minimal text.
- Rounded cards, large buttons, thumb-friendly layout (primary actions in the bottom half of the screen).
- Light motion: subtle fade/scale animation when the result appears and when cards load. Respect the reduced-motion setting (MediaQuery.disableAnimations).
- Use cached, appropriately sized images for the theme grid so scrolling stays smooth.
