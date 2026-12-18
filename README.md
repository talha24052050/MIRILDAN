# Mırıldan 🌌

> **Duygularını yakala, takip etme.**

Mırıldan, kullanıcıların ses veya kısa yazı ile duygusal anlarını zorunluluk hissetmeden yakalamalarını sağlayan minimal bir mobil uygulamadır.

---

## ✨ Felsefe

Piyasadaki mood tracker uygulamalarının çoğu kullanıcıyı sürekli takip etmeye, streak tutmaya ve disipline zorlar. Mırıldan bunun tam tersidir:

- 🎯 **Yakala, takip etme.** Her gün girmek zorunda değilsin.
- 🤫 **Sessiz ve minimal.** Dikkatini dağıtmaz.
- 💝 **Commitment-free.** Streak kırılması, suçluluk yaratan mekanikler yoktur.
- 📸 **Duygusal arşiv.** Kayıtların, hayatının renkli anılarıdır.

---

## 🎨 Nasıl Çalışır?

1. **Kaydet:** Ses kaydı yap (önerilen 10 sn), yazı yaz veya ikisini birlikte bırak.
2. **Renklendir:** 8 duygu renginden biriyle o anını etiketle.
3. **İzle:** Zamanla, kayıtların bir galaxy gibi büyür. İstediğin zaman geri dön, dinle.

---

## 🛠️ Teknoloji Stack

- **Framework:** Flutter 3.41 (Dart 3.11)
- **State:** Riverpod 3.x (riverpod_generator)
- **Database:** sqflite (yerel)
- **Navigation:** go_router
- **Auth:** Firebase (Google + Apple + Email — isteğe bağlı)
- **Mimari:** Feature-first + Clean Architecture

---

## 📱 Desteklenen Platformlar

- iOS 13.0+
- Android 6.0+ (API 23+)
- iPad ve Android tabletler

**Diller:** Türkçe, İngilizce

---

## 📋 Geliştirme Durumu

**Versiyon:** v1.0 — Tüm aşamalar tamamlandı 🎉

### Aşamalar

- [x] **1.** PRD + Teknik Karar Dokümanı
- [x] **2.** Tasarım Sistemi ve Mockup'lar
- [x] **3.** Proje İskeleti ve Temel Mimari
- [x] **4.** Veri Modeli ve Yerel Depolama
- [x] **5.** Ana Ekran: Kayıt Butonu ve Ses Kaydı
- [x] **6.** Renk ve Metin Ekleme Akışı
- [x] **7.** Kayıt Listesi, Oynatma ve Filtreleme
- [x] **8.** Galaxy Görünümü
- [x] **9.** Onboarding ve Hesap Sistemi
- [x] **10.** Bildirimler, Ayarlar, Tema
- [x] **11.** Gizli rozetler *(streak yok; baskı kurmayan, kendiliğinden ortaya çıkan 8 rozet)*
- [x] **12.** Paylaşım Özelliği
- [x] **13.** Çok Dilli Destek + Tablet Optimizasyonu + Son Cilalama
- [x] **14.** Stabilizasyon: hata düzeltmeleri ve PRD'deki eksik MVP özellikleri

### Yerelde çalıştırma

Üretilen dosyalar (`*.g.dart`, `*.freezed.dart`) repoda tutulmaz; klonladıktan sonra:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter analyze && flutter test
```

### Google ile giriş (Android)

Yapılandırılmazsa uygulama misafir modda çalışır. Açmak için:

1. Sabit bir imza anahtarı oluştur: `keytool -genkey -v -keystore mirildan.jks -keyalg RSA -keysize 2048 -validity 10000 -alias mirildan`
2. SHA-1'ini al: `keytool -list -v -keystore mirildan.jks -alias mirildan`
3. Firebase Console'da proje aç, Authentication → Google sağlayıcısını etkinleştir, `com.mirildan.mirildan` paket adıyla Android uygulaması ekle ve SHA-1'i gir, `google-services.json` dosyasını indir.
4. GitHub → Settings → Secrets and variables → Actions altına şu sırları ekle:
   - `ANDROID_KEYSTORE_BASE64`: `mirildan.jks` dosyasının base64 hali
   - `ANDROID_KEYSTORE_PASSWORD`: anahtar şifresi
   - `ANDROID_KEY_ALIAS`: `mirildan`
   - `GOOGLE_SERVICES_JSON`: `google-services.json` dosyasının içeriği
5. Actions'ta derlemeyi yeniden çalıştır; çıkan APK'da Google ile giriş çalışır.

Yerelde denemek için `google-services.json` dosyasını `android/app/` altına koy ve kendi debug anahtarının SHA-1'ini de Firebase'e ekle. Bu dosya ve anahtar repoya eklenmez.

---

## 📚 Dokümantasyon

- [PRD (Ürün Gereksinim Dokümanı)](docs/Mirildan_PRD_v1.0.docx)
- [Teknik Karar Dokümanı](docs/Mirildan_Teknik_Karar_Dokumani_v1.0.docx)
- [Claude Code Talimatları](CLAUDE.md)
- [Değişiklik Günlüğü](CHANGELOG.md)

---

## 🤝 Geliştirme

Bu proje, Claude Code ile yönetici-AI arasında iş bölümü yapılarak geliştirilmektedir. Detaylar `CLAUDE.md` içinde.

### Branch Stratejisi

- `main` — Yayınlanan versiyonlar
- `develop` — Aktif geliştirme
- `feature/phase-N-...` — Her aşamanın kendi branch'i

### Commit Konvensiyonu

[Conventional Commits](https://www.conventionalcommits.org/) kullanılır.

---

## 📄 Lisans

TBD (henüz belirlenmedi)

---

_Acele yok. Temel sağlam olacak._
