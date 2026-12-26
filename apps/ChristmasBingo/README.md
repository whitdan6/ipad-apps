# Bingo (`com.whiting.christmasbingo`)

Native Objective-C/UIKit iPad app for iOS 9.3.5 (`armv7`, `-mno-thumb`, iPad mini 1st Gen). Display name **Bingo**. Version **2.0.4**.

## Features
- Holiday and party themes, including Christmas, Halloween, birthday, and party cards.
- Dinosaurs and unicorns on every card. Christmas cards always include Baby Jesus.
- A kid’s birthday theme can use that child’s photos.
- Host/caller, iPad join over local Wi-Fi, and a browser player.
- Free space can be selected. Other squares can be marked only after that picture is called.
- Players call their own Bingo. An invalid claim shows that it is not a Bingo yet.
- Every player briefly sees the drawn card.
- The same top parent bar as the other games shows time left, Parent, and the PIN. Parent settings have a shared daily limit and an optional Bingo cap.

## Build
```bash
SDK=../../.sdk/iPhoneOS14.5.sdk ./build_deb.sh
```
