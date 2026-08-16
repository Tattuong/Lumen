# Lumen

A lighter place to think — local notes on colored paper.

## Package
`com.LumenMNG.Lumen`

## IAP
Remote config: `https://api2.blwsmartware.net/R241.json`

Products: `lmn_pack_1`…`lmn_pack_10`, `lmn_remove_ads`

See `iap_config/GOOGLE_PLAY_PRODUCTS.md` and `docs/iap_products.json`.

## Build
```bash
flutter pub get
python3 tool/generate_logo.py
dart run flutter_launcher_icons
flutter build appbundle --release
```
