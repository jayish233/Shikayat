Shikayat logo (concept A: speech bubble + voice bars)

Colours: Saffron #C2410C, dark-mode orange #F97316, Zinc #09090B, grey #71717A
Fonts: Inter ExtraBold (Shikayat), Noto Sans Devanagari Bold (शिकायत)
All text in the SVGs is converted to outlines, so no fonts are needed to open them.

svg/
  shikayat-mark.svg                    Main mark (saffron bubble, white bars)
  shikayat-mark-black/white/saffron    One-colour marks (bars cut out, any background)
  shikayat-logo-horizontal.svg         Mark + wordmark for light backgrounds
  shikayat-logo-horizontal-white.svg   Same for dark backgrounds (transparent)
  shikayat-logo-horizontal-on-dark.svg With its own dark background
  shikayat-app-icon-rounded.svg        Web / PWA icon with rounded corners
  shikayat-app-icon-square.svg         Full-bleed square for Android & iOS (the OS adds the mask)

png/
  app-icon-1024.png        Flutter app icon source (flutter_launcher_icons)
  app-icon-rounded-512/192 PWA manifest icons (web/icons/)
  apple-touch-icon-180.png iOS home screen for the web app
  favicon.ico, favicon-32  Browser tab (web/favicon.png)
  shikayat-mark-*.png      Mark in several colours
  shikayat-logo-*.png      Horizontal logo for slides, README and the pitch

Flutter: put png/app-icon-1024.png at app/assets/icon/app_icon.png and run
  dart run flutter_launcher_icons
