# TripCircle

TripCircle is a Flutter app for planning trips, holidays, celebrations, and other group events day by day.

## Current prototype

The branded splash screen opens into a welcome page. **Create an event** asks how many days the event lasts, then opens a simple day planner where activities can be added and removed. This prototype keeps plans in memory; shared accounts, saved events, and AI item suggestions are planned features.

## Run

Install Flutter, then run:

```sh
flutter pub get
flutter run
```

## Branding

The launcher icons and native launch images use the same TripCircle route mark. On Windows, regenerate the Android and iOS image sizes with:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tool/generate_brand_assets.ps1
```
