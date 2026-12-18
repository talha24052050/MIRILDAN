# CHANGELOG

Tüm önemli değişiklikler bu dosyada belgelenir.
Format: [Keep a Changelog](https://keepachangelog.com/tr/1.0.0/)

---

## [Unreleased]

## Google ile Giriş Hazırlığı

**Branch:** `feature/google-sign-in` | **Tarih:** Aralık 2026

### Değişenler
- `auth_service.dart`: google_sign_in v7 için `initialize()` eklendi (önceden eksikti, giriş her zaman hata veriyordu); iptal ve hata kodları ayrıldı; Firebase yapılandırılmamışken çökmeden "yapılandırılmadı" hatası veriyor
- Yeni hata metni `authErrorNotConfigured` (tr/en); `invalid-credential` hatalı şifre olarak gösteriliyor
- Android: `google-services.json` varsa Google Services eklentisi uygulanıyor; `android/key.properties` varsa release sabit anahtarla imzalanıyor
- GitHub Actions: `GOOGLE_SERVICES_JSON` ve imza anahtarı sırları tanımlıysa derlemeye ekleniyor, anahtarın SHA-1'i günlüğe yazılıyor
- `test/features/auth/auth_service_test.dart`: 4 test

## Aşama 14 — Stabilizasyon ve PRD Eksiklerinin Tamamlanması

**Branch:** `fix/stabilize-and-complete` | **Tarih:** Aralık 2026

### Düzeltildi
- **Temalar:** Ekranlar sabit koyu renk kullanıyordu; seçilen tema (Beyaz Minimal, Kağıt vb.) artık tüm ekranlara uygulanıyor (`AppPalette`)
- **Tüm Verileri Sil:** Yalnızca tercihleri siliyordu; artık kayıtlar, ses dosyaları, rozetler, tercihler ve zamanlanmış bildirimler de siliniyor
- **Listede kaydırarak silme:** Silinen satır ağaçta kalıp hataya yol açıyordu; satır artık anında gizleniyor
- **Galaksi:** Kaydırma/yakınlaştırma sırasında detay sayfası yanlışlıkla açılıyordu (`onTapDown` → `onTapUp`); kapanmış ekranda `setState` çağrısı engellendi
- **Ekranlar arası yenileme:** Kayıt eklenince/silinince liste ve galaksi ortak `entriesRevisionProvider` ile birlikte yenileniyor
- **Dil:** Uygulama ilk açılışta cihaz dilini seçiyor (TR değilse EN); tema ve dil ilk karede doğru yükleniyor (açılışta yanıp sönme yok)
- **Çeviri eksikleri:** Giriş hataları, bildirim metinleri, sayfa bulunamadı ekranı, renk adları ve tarih biçimleri artık seçili dilde; İngilizcede tarihler Türkçe çıkmıyor; Türkçe büyük harf (i → İ) düzeltildi
- **Bildirimler:** Android 13+ için `POST_NOTIFICATIONS`, yeniden başlatma sonrası için `RECEIVE_BOOT_COMPLETED` ve alıcılar eklendi; izin verilmezse anahtar geri kapanıyor; saat `20:05` biçiminde kaydediliyor
- **Kayıt hatası:** Ses kaydı başarısız olunca kullanıcıya nazik bir mesaj gösteriliyor
- Kullanılmayan `/entry/:id` yer tutucu rotası kaldırıldı; uygulama adı cihazda "Mırıldan" olarak görünüyor

### Eklendi (PRD MVP)
- Detay sayfasında **dinle/duraklat** ve **dinlenme sayısı** (`play_count`, şema v2 + veri kaybetmeyen geçiş)
- Detay sayfasında **rengi sonradan değiştirme**; galakside noktaya **uzun basınca** da aynı sayfa açılıyor
- Listede **karışık dinleme** (ses kayıtları rastgele sırayla art arda)
- **Zaman filtresi** (bugün / bu hafta / bu ay) listede ve galakside; galaksiye filtre sayfası
- **Karışık kayıt:** Ses kaydına birkaç kelime eklenince kayıt "karışık" olarak saklanıyor
- Ayarlarda **tarih gösterimi** tercihi (kesin / göreceli / ay bazlı)
- Ayarlarda **minimal istatistik** (toplam kayıt, renk dağılımı)
- **JSON dışa aktarma** (ses dosyaları hariç) paylaşım sayfasıyla
- **Gizli rozetler (Aşama 11):** 8 rozet, streak yok; kazanılınca nazik bir bildirim, Ayarlar'da liste

### Testler
- 71 → 99 test: şema geçişi, repository ek işlemleri, rozet kuralları, tarih biçimleri, zaman filtresi, karışık dinleme, yeni ekran davranışları

## Aşama 13 — Çok Dilli Destek + Tablet Optimizasyonu + Son Cilalama

**Branch:** `feature/phase-13-polish` | **Tarih:** Nisan 2026

### Eklendi
- `lib/core/localization/l10n_extensions.dart` — `context.l10n` extension helper
- `lib/core/utils/responsive.dart` — `isTablet(context)` ve `responsive<T>()` yardımcı fonksiyonlar (600dp tablet breakpoint)

### Değişti
- **AppStrings → AppLocalizations geçişi:** Tüm ekranlardaki statik `AppStrings` sabitler çalışma zamanı `context.l10n.xxx` çağrılarıyla değiştirildi
  - `auth_screen.dart`, `galaxy_screen.dart`, `entry_detail_sheet.dart`
  - `list_view_screen.dart`, `filter_bar.dart`, `entry_list_tile.dart`, `date_group_header.dart`
  - `recording_screen.dart`, `color_picker_screen.dart`
  - `settings_screen.dart`, `onboarding_screen.dart`
- **Tablet layout adaptasyonu:** Tüm ana ekranlar geniş ekranda ortalanmış, sınırlı genişlikte içerik gösterir
  - `recording_screen.dart` — `_CenteredContent` widget (max 480px)
  - `color_picker_screen.dart` — `Center > ConstrainedBox` (max 480px)
  - `list_view_screen.dart` — liste max 640px
  - `entry_detail_sheet.dart` — bottom sheet max 560px
  - `onboarding_screen.dart` — butonlar max 480px
- **Testler güncellendi:** Tüm widget testlerine `localizationsDelegates` ve `locale: Locale('tr')` eklendi

---

## Aşama 12 — Paylaşım Özelliği

**Branch:** `feature/phase-12-sharing` | **Tarih:** Nisan 2026

### Eklendi
- `lib/features/sharing/presentation/widgets/share_card_widget.dart` — Anı kartı widget'ı: duygu rengi gradient arka plan, içerik (ses/metin/karışık), tarih ve uygulama adı
- `lib/features/sharing/data/sharing_service.dart` — `SharingService` singleton: `Overlay` ile görünmez render → PNG → `SharePlus.instance.share(ShareParams)`
- `test/features/sharing/sharing_test.dart` — 7 widget testi (ShareCardWidget × 5, EntryDetailSheet paylaş butonu × 2)

### Değişti
- `EntryDetailSheet`: `StatelessWidget` → `StatefulWidget`; Paylaş + Sil butonları yan yana Row; paylaş tıklanınca loading state

---

## Aşama 10 — Bildirimler, Ayarlar, Tema Seçenekleri

**Branch:** `feature/phase-10-settings` | **Tarih:** Nisan 2026

### Eklendi
- `lib/features/settings/data/notification_service.dart` — `flutter_local_notifications` v21 wrapper: günlük tekrarlayan hatırlatma, izin isteme, iptal
- `lib/features/settings/providers/notification_provider.dart` — bildirim açma/kapatma ve saat seçimi; `SharedPreferences`'e kalıcı kaydeder
- `lib/features/settings/presentation/settings_screen.dart` — Görünüm (tema/dil), Bildirimler, Hesap ve Veri bölümleri; Google/e-posta hesabı veya misafir gösterimi
- `test/features/settings/settings_screen_test.dart` — 8 widget + unit testi
- `timezone: ^0.11.0` bağımlılığı eklendi

### Değişti
- `ThemeNotifier`: seçilen tema `SharedPreferences`'a kaydedilip uygulama açılışında yükleniyor
- `LocaleNotifier`: seçilen dil `SharedPreferences`'a kaydedilip uygulama açılışında yükleniyor
- `app_router.dart`: `/settings` rotası artık `SettingsScreen`'e bağlı (placeholder değil)
- `main.dart`: `NotificationService.instance.init()` startup'ta çağrılıyor
- Tüm kaynak dosyalara `dart format` uygulandı

---

## Aşama 9 — Onboarding ve Hesap Sistemi

**Branch:** `feature/phase-9-onboarding` | **Tarih:** Nisan 2026

### Eklendi
- `lib/features/onboarding/presentation/onboarding_screen.dart` — 3 sayfalık onboarding akışı (PageView, sayfa göstergesi, son sayfada Hesap Oluştur / Şimdi değil)
- `lib/features/auth/data/auth_service.dart` — Firebase Auth wrapper: Google Sign-In (v7 API), e-posta/şifre giriş + kayıt, şifre sıfırlama, çıkış
- `lib/features/auth/providers/auth_providers.dart` — `authService`, `authState` (stream), `onboardingCompleted`, `AuthNotifier` provider'ları
- `lib/features/auth/presentation/auth_screen.dart` — Giriş/Kayıt ekranı: Google butonu, e-posta + şifre formu, hata mesajları, misafir devam
- `UserPreferences.onboardingCompleted` alanı eklendi (freezed + build_runner)
- `app_router.dart`: `redirect` callback ile onboarding tamamlanmamışsa `/onboarding`'e yönlendirme
- `AppRoutes.auth` rotası eklendi
- Auth string'leri `AppStrings`'e eklendi
- `test/features/onboarding/onboarding_test.dart` — 5 widget testi
- `test/features/auth/auth_screen_test.dart` — 5 widget testi

### Değişti
- `main.dart`: `Firebase.initializeApp()` eklendi (config dosyası olmadan hata yutulur)

---

## Aşama 8 — Galaxy Görünümü

**Branch:** `feature/phase-8-galaxy` | **Tarih:** Nisan 2026

### Eklendi
- `lib/features/galaxy/providers/galaxy_providers.dart` — `GalaxyFilter` (renk/tip filtresi) ve `galaxyEntries` (filtreli kayıt listesi) provider'ları
- `lib/features/galaxy/presentation/galaxy_painter.dart` — `GalaxyPainter` (`CustomPainter`): Fibonacci spiral algoritmasıyla noktaları yerleştirir, glow + halo efektleri
- `lib/features/galaxy/presentation/galaxy_screen.dart` — Tam ekran galaksi görünümü: `InteractiveViewer` ile zoom/pan, nokta tap → detay sheet, boş durum, kayıt butonu
- `lib/features/galaxy/presentation/widgets/entry_detail_sheet.dart` — Kayıt detay bottom sheet: renk etiketi, tarih, içerik, ses süresi, silme akışı
- `test/features/galaxy/galaxy_test.dart` — 9 widget testi (GalaxyScreen × 4, EntryDetailSheet × 4)

### Değişti
- `app_router.dart`: Galaxy route `_PlaceholderScreen` → `GalaxyScreen`

---

## Aşama 7 — Kayıt Listesi, Oynatma ve Filtreleme

**Branch:** `feature/phase-7-list-playback` | **Tarih:** Nisan 2026

### Eklendi
- `lib/features/list_view/data/audio_player_service.dart` — `AudioPlayerService` soyut arayüzü + `JustAudioPlayerService` implementasyonu (`positionStream`, `playingStream`, `processingStateStream`)
- `lib/features/list_view/providers/list_view_providers.dart` — `EntryListFilter`, `filteredEntries`, `audioPlayerService`, `PlayerNotifier` provider'ları
- `lib/features/list_view/presentation/list_view_screen.dart` — tarih gruplu kayıt listesi, boş/hata durumları, oynatıcı durduğunda liste güncellemesi (`ref.listen`)
- `lib/features/list_view/presentation/widgets/entry_list_tile.dart` — `Dismissible` tile, oynatma ikonu, renk noktası
- `lib/features/list_view/presentation/widgets/date_group_header.dart` — Türkçe tarih başlıkları (Bugün/Dün/tarih)
- `lib/features/list_view/presentation/widgets/filter_bar.dart` — yatay renk ve tip filtre chip'leri
- `lib/features/list_view/presentation/widgets/mini_player_bar.dart` — alt oynatma çubuğu, progress slider, ayrı `StreamBuilder<bool>` play/pause ikonu için
- `lib/core/utils/duration_formatter.dart` — paylaşımlı süre formatlayıcı (`DurationFormatter.format`)
- `lib/core/widgets/confirm_dialog.dart` — paylaşımlı onay diyalogu (`showConfirmDialog`)
- `lib/core/router/app_router.dart`: `/list` → `ListViewScreen` rotası eklendi
- `test/features/list_view/list_view_test.dart` — 12 widget testi (ListViewScreen, FilterBar, EntryListTile)

### Değişti
- `RecordingScreen`: `_formatDuration` → `DurationFormatter.format`, `_showCancelDialog` → `showConfirmDialog`
- `ColorPickerScreen`: `_showCancelDialog` → `showConfirmDialog`, double `.trim()` düzeltildi
- `AppStrings`: liste görünümü string'leri eklendi

---

## Aşama 6 — Renk ve Metin Ekleme Akışı

**Branch:** `feature/phase-6-color-text-flow` | **Tarih:** Nisan 2026

### Eklendi
- `AppStrings`: iptal onay diyalogu string'leri (`recordCancelConfirmTitle/Body*/Yes/No`), `recordSaveError`, `recordTextMaxLength` (280)
- `RecordingScreen`: metin moduna 280 karakterlik sayaç (`buildCounter`)
- `RecordingScreen`: kayıt/metin iptal akışında onay diyalogu (`PopScope` + AppBar X butonu)
- `ColorPickerScreen`: renk seçiminde haptic feedback (`HapticFeedback.selectionClick()`)
- `ColorPickerScreen`: geri/İptal butonunda onay diyalogu (`PopScope` dahil)
- `ColorPickerScreen`: body `SingleChildScrollView`'a sarıldı — küçük ekranlarda scroll desteği
- `app_router.dart`: ColorPickerScreen geçişi `CustomTransitionPage` + slide-up animasyonu
- `test/features/recording/color_picker_screen_test.dart` — 6 yeni widget testi
- `test/features/recording/recording_screen_test.dart` — 5 yeni widget testi (toplam 10'a çıktı)

### Değişti
- `RecordingScreen._handleClose`: GoRouter çağrısı erken return'lerden sonraya taşındı (`canPop()` kontrolü eklendi)
- `ColorPickerScreen._cancel`: `canPop()` kontrolü eklendi, ses dosyası async delete güvenliği düzeltildi

---

## Aşama 5 — Ana Ekran: Kayıt Butonu ve Ses Kaydı

**Branch:** `feature/phase-5-recording` | **Tarih:** Nisan 2026

### Eklendi
- `lib/features/recording/data/audio_recorder_service.dart` — `record` paketi wrapper, amplitude stream
- `lib/features/recording/domain/recording_state.dart` — freezed sealed state (idle, recording, done, permissionDenied, error)
- `lib/features/recording/providers/recording_providers.dart` — `RecordingController` (@riverpod): kayıt başlat/durdur/iptal
- `lib/features/recording/presentation/recording_screen.dart` — ses kaydı ekranı + metin modu (mikrofon izni reddedilince)
- `lib/features/recording/presentation/color_picker_screen.dart` — renk seçimi, not ekleme, DB'ye kaydetme
- `lib/features/recording/presentation/widgets/record_button.dart` — amplitude'a göre pulse animasyonlu kayıt butonu
- `lib/features/recording/presentation/widgets/waveform_display.dart` — animasyonlu dalga formu görselleştirmesi
- `test/features/recording/recording_screen_test.dart` — 5 widget testi
- Android `RECORD_AUDIO` izni + iOS `NSMicrophoneUsageDescription` eklendi
- `app_router.dart` güncellendi: `/record` → RecordingScreen, `/record/color` → ColorPickerScreen
- `AppStrings`: `recordRelease`, `recordPermissionDenied`, `recordTextHint`, `recordContinue` eklendi
- `AppRoutes`: `colorPicker`, `colorPickerRelative` eklendi

---

---

## Aşama 4 — Veri Modeli ve Yerel Depolama

**Branch:** `feature/phase-4-data-model` | **Tarih:** Nisan 2026

### Eklendi
- `lib/data/models/entry.dart` — Entry modeli (freezed, EntryType + EntryColor enum)
- `lib/data/models/user_preferences.dart` — UserPreferences modeli (freezed)
- `lib/data/models/earned_badge.dart` — EarnedBadge modeli (freezed)
- `lib/data/repositories/entry_repository.dart` — CRUD, renk/tip filtresi, count, tarih sıralama
- `lib/data/repositories/preferences_repository.dart` — tema ve dil tercihi okuma/yazma
- `lib/data/services/audio_file_service.dart` — ses dosyası kaydetme, silme, orphan temizleme
- `lib/data/services/database_service.dart` — `initInMemory()` test desteği eklendi
- `test/data/repositories/entry_repository_test.dart` — 8 unit test (hepsi geçiyor)

---

## Aşama 3 — Proje İskeleti ve Temel Mimari

**Branch:** `feature/phase-3-skeleton` | **Tarih:** Nisan 2026

### Eklendi
- `lib/main.dart` — ProviderScope + DatabaseService.init() ile gerçek uygulama girişi
- `lib/app.dart` — MiriildanApp (ConsumerWidget, tema + locale reaktif)
- `lib/core/router/` — go_router ile 6 rota (galaxy, onboarding, record, entry/:id, list, settings)
- `lib/core/providers/theme_provider.dart` — AppThemeType state yönetimi
- `lib/core/providers/locale_provider.dart` — Locale state yönetimi
- `lib/data/services/database_service.dart` — Isar singleton başlatma servisi
- `lib/core/localization/l10n/` — TR ve EN .arb dosyaları + generate edilmiş AppLocalizations
- `l10n.yaml` — Localization yapılandırması
- `pubspec.yaml` — Tüm bağımlılıklar eklendi (Riverpod, Isar, go_router, Firebase, audio, vb.)
- `build_runner` çalışır hale getirildi

---

## Aşama 2 — Tasarım Sistemi ve Mockup'lar

**Branch:** `feature/phase-2-design-system` | **Tarih:** Nisan 2026

### Eklendi
- `lib/core/constants/app_colors.dart` — 8 duygu rengi + 4 tema paleti
- `lib/core/constants/app_spacing.dart` — Spacing, radius, size, duration sabitleri
- `lib/core/constants/app_text_styles.dart` — 9 tipografi stili (Inter font ailesi)
- `lib/core/constants/emotion_colors.dart` — EmotionColor enum + Türkçe etiketler
- `lib/core/theme/app_theme.dart` — 4 tam tema (darkGalaxy, gradientNight, whiteMinimal, paper)
- Statik mockup ekranları: Onboarding (×3), Galaxy (dolu/boş), Ses kaydı + renk seçimi, Ayarlar
- Flutter klasör yapısı: core, features, data alt dizinleri

---

## Aşama 1 — PRD + Teknik Karar Dokümanı

**Branch:** `main` | **Tarih:** Nisan 2026

### Eklendi
- `docs/Mirildan_PRD_v1.0.docx` — Ürün Gereksinim Dokümanı
- `docs/Mirildan_Teknik_Karar_Dokumani_v1.0.docx` — Mimari ve teknoloji kararları
- `CLAUDE.md` — Proje kuralları ve Claude Code talimatları
- `README.md` — Proje tanıtımı
