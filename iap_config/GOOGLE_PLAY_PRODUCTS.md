# Google Play IAP — Lumen

Package: `com.LumenMNG.Lumen`

## Coin packs (consumable)
| Product ID | Coins |
|------------|-------|
| lmn_pack_1 | 50 |
| lmn_pack_2 | 100 |
| lmn_pack_3 | 200 |
| lmn_pack_4 | 350 |
| lmn_pack_5 | 500 |
| lmn_pack_6 | 750 |
| lmn_pack_7 | 1000 |
| lmn_pack_8 | 1500 |
| lmn_pack_9 | 2200 |
| lmn_pack_10 | 3000 |

## Premium (non-consumable)
- `lmn_remove_ads` — Remove ads

## Remote kill-switch
GET `https://api2.blwsmartware.net/R241.json`

If `disable=1`: hide Google Billing UI, shop with coins still works.

Expected JSON fields: `name`, `id`, `version`, `disable`, `code`, `status`, `msg`
