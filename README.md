# TripCircle

TripCircle is a Flutter app for planning trips, holidays, celebrations, and other group events day by day.

## Current prototype

The branded splash screen opens into a welcome page with **Sign up** and **Log in**. These create and reopen one local preview profile on the device; there is no password or secure account yet. After entering, the bottom bar has **Events**, **Friends**, a centered **+** button, **Inbox**, and **Profile**. Creating an event asks how many days it lasts, then collects a name, type, location, and start date. The app creates a dated plan for each day. Activities and events are saved on the device and can be reopened from **Events**.

Friends, people search, requests, and invitations are an explicitly labeled on-device demo. Search the sample people, send a local request, or use **Preview an incoming invitation** in Inbox to try accepting or declining. From an event, **Invite people** records a local demo invitation. Accepting the sample event invitation adds a demo event to Events. None of these actions reach another person's phone.

Real authentication, group sharing, and AI item suggestions are planned features. The local profile does not protect or separate events, and saved events currently stay on one device. A shared account and database backend is required before friend requests or event invitations can be delivered between phones.

## Next backend milestone

Choose permanent Android and iOS app IDs, connect a Firebase project, then replace the local profile with Firebase Authentication and the demo social store with Firestore. Use signed-in user IDs for profiles, friend requests, invitations, and event membership. Only recipients should accept requests or invitations; accepting an event invitation should create membership and update its status together. Keep local events available during migration. The current Android application ID is still `com.example.tripcircle`.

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
