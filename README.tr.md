# aendir-drone

FiveM için kontrol edilebilir kameralı dron: gece görüşü, termal görüş, canlı HUD ve Rockstar Editor ile kayıt. QBox, QBCore ve ESX ile çalışır; ox_inventory, qb-inventory ve qs-inventory destekler.

[English](README.md)

## Özellikler

- Dron item'ı kullanınca önünde havalanır, karakter elinde tabletle kumanda eder
- Fiziğe dayalı akıcı uçuş: ileri/geri, sağa/sola, yukarı/aşağı, hızlanma
- Mouse ile etrafa bakma, tekerlekle zoom
- Görüş modları: normal, gece görüşü, termal
- HUD: batarya, sinyal gücü, yükseklik, mesafe, hız, yön, zoom, mod, LIVE/REC
- Sınırlı batarya (hızlanınca daha hızlı biter) ve sınırlı menzil; uzaklaştıkça görüntü karlanır
- Batarya biterse, sinyal kesilirse ya da pilot yaralanırsa dron olduğu yere düşer
- İnen dron dünyada kalır; yanına giden herkes alabilir (ox_target veya [E] tuşu)
- Rockstar Editor ile kayıt (R). **Kayıt için Rockstar Editor açık olmalı**
- Diller: English, Türkçe, Deutsch, Italiano, Русский, العربية, हिन्दी

## Gereksinimler

- [ox_lib](https://github.com/overextended/ox_lib)
- OneSync (QBox'ta varsayılan olarak açık)
- İsteğe bağlı: [ox_target](https://github.com/overextended/ox_target)

## Kurulum

1. Klasör adı **`aendir-drone`** olmalı.
2. `server.cfg` içine ox_lib'den sonra ekle:
   ```
   ensure aendir-drone
   ```
3. `config.lua` içinde `Config.Locale` (`'tr'` yap), `Config.Framework`, `Config.Inventory`, `Config.Target` ve `Config.Item` değerlerini ayarla.
4. Item'ı `ox_inventory/data/items.lua` dosyasına ekle:

```lua
['drone'] = {
    label = 'Drone',
    weight = 1500,
    stack = false,
    close = true,
    consume = 0,
    server = { export = 'aendir-drone.useItem' },
},
```

`consume = 0` şart. Script, dron havalanınca item'ı kendisi siler ve dron alınınca geri verir. İkon için `ox_inventory/web/images/` klasörüne `drone.png` koy.

qb-inventory veya qs-inventory kullanıyorsan `Config.Inventory` değerini `'qb'` veya `'qs'` yap. Item'ın envanterde tanımlı olması yeterli.

## Kontroller

| Tuş | İşlem |
|---|---|
| `W A S D` | Hareket |
| `Space / Sol Ctrl` | Yukarı / aşağı |
| `Sol Shift` | Hızlan |
| Mouse | Etrafa bak |
| Mouse tekerleği | Zoom |
| `E` | Görüş modunu değiştir |
| `R` | Kaydı başlat / durdur |
| `Backspace` | İniş yap |

Tüm tuşlar `Config.Controls` içinden değiştirilebilir.

## Kayıt (Rockstar Editor)

> **Kayıt için Rockstar Editor açık olmalı.** Sunucu Rockstar Editor'ü kapatmışsa kayıt başlamaz ve oyuncuya uyarı gösterilir.

Klipler oyuncunun kendi bilgisayarına, Rockstar Editor > Klip Yönetimi bölümüne kaydedilir. Videoya çevirince `Belgeler/Rockstar Games/GTA V/Videos` klasörüne düşer. Kaydı kapatmak için `Config.Recording.enabled = false`.

## Ayar notları

- `Config.Flight`: hız, hızlanma, ivme, menzil, en yüksek irtifa, batarya süresi (saniye).
- `Config.Camera`: görüş açısı, zoom sınırları, mouse hassasiyeti, gece ve termal görüşün açık olup olmadığı.
- `Config.Model`: dron modeli. Varsayılan `ch_prop_casino_drone_02a`.
- `Config.Pilot`: pilotun animasyonu ve elindeki tablet.
- `Config.Target = false` yaparsan dron ox_target yerine `[E]` tuşuyla alınır.
- İnen dronlar veritabanına kaydedilmez. Sunucu yeniden başlayınca kaybolur; uçuş sırasında pilot oyundan çıkarsa dron silinir.

## Diller

`Config.Locale` için: `en`, `tr`, `de`, `it`, `ru`, `ar`, `hi`. Yeni dil eklemek için `locales/en.lua` dosyasını kopyala, `Locales['en']` kısmını kendi dil koduna çevir ve metinleri çevir. Eksik metinler İngilizce görünür.

## Lisans

MIT
