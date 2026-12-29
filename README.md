# Milliways Demo App

  <img src="./docs/screenshot.png" alt width="300" align="right" style="margin-left: 3em; margin-bottom: 3em; border: 2px solid #444; border-radius: 12px; padding: 4px;" />

An iOS (Swift) and Android (Jetpack Compose) application inspired by The Restaurant at the End of the Universe. Designed as a testing ground for mobile automation tools and frameworks from [Mobile Next](https://mobilenext.ai).

## Purpose

This project serves as a testing environment for:
- [Mobile MCP](https://github.com/mobile-next/mobile-mcp)
- [Mobile Next Cloud](https://mobilenext.ai/cloud)
- [Mobilewright](https://github.com/mobile-next/mobilewright)

The app features a food ordering flow with a space-themed menu, shopping cart, delivery tracking, and user account — providing various UI elements and scenarios for testing mobile automation capabilities.

You can [view Mobilewright test report](https://mobilewright-samples.s3.amazonaws.com/milliways/runs/c6d69830dc9cb4e9e1e0d4ce06013d63c1e6c2a5/index.html) of the last build.

## Known Issues

This application contains intentionally placed bugs for testing purposes.

## Getting Started

### iOS

1. Clone the repository
2. Open `ios/Milliways.xcodeproj` in Xcode
3. Build and run on iOS Simulator or real device

### Android

1. Clone the repository
2. Open `android/` in Android Studio
3. Build and run on emulator or real device

## Building with Make

```bash
make all       # Build everything: simulator zip, IPA, and APK
make zip       # Build iOS app for simulator (zip)
make ipa       # Build unsigned IPA
make apk       # Build debug APK (android/build/Milliways.apk)
make clean     # Clean build artifacts
```

## Deep links

The app registers the `milliways://` scheme on both platforms.

| Link | Opens |
| --- | --- |
| `milliways://menu` | The menu, past the welcome screen |
| `milliways://menu/coffee` | A dish, by its name in lower case with dashes |
| `milliways://menu/coffee?quantity=3` | The same dish with the quantity set (1 to 99) |
| `milliways://order` | Your order |
| `milliways://order?coupon=MARVIN` | Your order, with the coupon applied |
| `milliways://account` | My Account |
| `milliways://allergens` | The Allergen Guide |

```bash
xcrun simctl openurl booted "milliways://menu/coffee?quantity=3"
adb shell am start -a android.intent.action.VIEW -d "milliways://menu/coffee?quantity=3"
```

## Network

Applying a coupon fetches `https://mobilewright.dev/samples/milliways/coupons/<CODE>.json`, with `URLSession` on iOS and OkHttp on Android, so it works as a target for network interception. `MARVIN` is the only coupon that exists.

```json
{ "name": "MARVIN", "description": "₭20 off your order", "percentOff": 0, "centsOff": 2000 }
```

When a coupon brings the total of an order to exactly ₭0.00, the order screen says "Your order is free!". `MARVIN` does that only for an order of exactly ₭20, but a test can change the real coupon on its way to the app: `tests/network.test.ts` turns `MARVIN` into 100% off.

## Web views

My Account has two web views. **Allergen Guide** shows pages bundled with the app (`web/`), so it works offline: a search field, allergen checkboxes, an email form and a link to a second page. **README** loads this repository's README from GitHub. **Visit our website** opens the browser.

## Location

Two screens in My Account use the device location, so they work as a target for location overrides such as Mobilewright's `device.setGeolocation()`.

- **Find a Restaurant** shows the nearest of five restaurants and how far it is, and follows the device as it moves. It shows "Location is off" when the permission is denied.
- **Edit Profile** has "Use my location", which reads the location once.

The location is only used on the device. The app never sends it anywhere.

## Community

Join our [Slack](https://mobilenext.ai/join-slack), let's talk.
