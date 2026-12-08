# TripCircle

TripCircle is a Flutter app for planning trips, holidays, celebrations, and other group events day by day.

## Current prototype

The branded splash screen opens into a welcome page with **Sign up** and **Log in**. These create and reopen one local preview profile on the device; there is no password or secure account yet. After entering, the bottom bar has **Events**, a centered **+** button for creating an event, and **Profile** with sign out. Creating an event asks how many days it lasts, then collects a name, type, location, and start date. The app creates a dated plan for each day. Activities and events are saved on the device and can be reopened from **Events**.

Real authentication, group sharing, and AI item suggestions are planned features. The local profile does not protect or separate events, and saved events currently stay on one device.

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
