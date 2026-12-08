# Oda Tarama

Native **iPhone** uygulaması (SwiftUI + RoomPlan). LiDAR ile odayı tarar, taban poligonlarından **gerçek m²** hesaplar. İstersen aynı modelin içinde 3D gezersin. Web sarmalayıcı değil.

iPhone 12 Pro ve sonrası Pro modeller (LiDAR) gerekir. Tek uygulama hedefi; widget yok.

## iPhone’a kurulum (Mac gerekmez)

GitHub Actions, barındırılan bir Mac’te (`macos-15-intel`; GitHub `macos-14`’ü Kasım 2026’da emekli etti, arm64 `macos-15` ise kapasite sıkıntısı yaşadı) **imzasız** `.ipa` üretir (`Payload/OdaTarama.app` zip’i). Sideloadly bunu ücretsiz Apple ID ile yeniden imzalar.

1. **[Actions](https://github.com/gookberk/oda-tarama/actions/workflows/ios-ipa.yml)** sayfasını aç.
2. `main` üzerindeki **Build unsigned IPA** işinin bitmesini bekle, veya **Run workflow** ile çalıştır.
3. Yeşil çalıştırmayı aç → **Artifacts** → `oda-tarama.ipa` indir. GitHub artifact’ı zip’ler; `oda-tarama.ipa.zip` gelirse açıp içindeki `.ipa` dosyasını al.
4. Windows veya Mac’te [Sideloadly](https://sideloadly.io) aç, `.ipa` dosyasını bırak, Apple ID ile giriş yap, USB’li iPhone’a kur.

Bundle ID: `com.gookberk.OdaTarama`. Bu repoda Apple sertifikası veya developer hesap dosyası yok.

Ücretsiz Apple ID ile kurulan uygulama **7 günde** yenilenir. Süre dolmadan Sideloadly ile yeniden imzala.

## Xcode’da açmak (Mac, isteğe bağlı)

1. Projeyi klonla, `OdaTarama.xcodeproj` dosyasını aç.
2. iPhone 15 Pro / 16 Pro simülatörü seçilebilir; **tarama** LiDAR istediği için gerçek Pro cihazda çalışır.
3. CI IPA imzasızdır (`CODE_SIGNING_ALLOWED=NO`). Yerel cihazda çalıştırmak için **Signing & Capabilities** altında Team seç.
4. **Run** (⌘R).

## Ne yapar

1. **Başla** — kısa izin notu, **Odayı tara**
2. **Tarama** — RoomPlan kamerası. Tüm köşeleri dolaş.
3. **Sonuç** — büyük m² (taban poligonları), en × boy kontrol, duvar / kapı / pencere, kaydet, yeniden tara
4. **İçinde gez** — dışarıdan yörünge veya birinci şahıs yürüme (aynı 1:1 model)
5. **Kayıtlar** — tarihe ve m²’ye göre telefonda saklanan taramalar

m², odanın bounding box’ı (en × boy) değildir. L oda, girinti ve kolon payı poligon toplamına yansır. Cam, ayna, karanlık köşe veya yarım tarama sapıtır.

## Proje düzeni

```
OdaTarama.xcodeproj/     Xcode projesi + paylaşılan scheme
OdaTarama/
  OdaTaramaApp.swift     SwiftUI giriş
  ContentView.swift      Ekran geçişleri
  Palette.swift          Koyu palet + TR sayı biçimi
  Models/                Taban m², kayıt, disk
  Scan/                  RoomPlan
  Walk/                  RealityKit orbit + yürüme
  UI/                    Başla, tarama, sonuç, kayıtlar
  Assets.xcassets/       İkon + vurgu rengi
```

Üçüncü taraf Swift paketi yok. Widget yok.

## Bilerek dışarıda (v1)

- Mobilya m², duvar boyası, tavan yüksekliği raporu
- PDF / CAD
- Birden fazla odayı toplayıp daire toplamı
- Fotoğraf-gerçekçi mesh
- App Store
