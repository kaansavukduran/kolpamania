# Sürüm yayınlama

## Yerel derleme

Linux x64 üzerinde Godot 4.7.2 ve sürümle eşleşen export şablonlarını kurmak için `scripts/setup-godot.sh` kullanılabilir. Web paketi için `scripts/build-release.sh web` çalıştır. `GODOT_BIN` ile belirli bir Godot ikilisini seçebilirsin.

Tüm platformları derlemek için Android SDK platform ve build araçlarını, bir JDK, NSIS, appimagetool ve x86_64 AppImage çalışma zamanını hazırla. `ANDROID_HOME` ve `JAVA_HOME` tanımlıyken `scripts/setup-android.sh` ile SDK yollarını Godot’a kaydet. Aşağıdaki ortam değişkenleriyle `scripts/build-release.sh all` çalıştır.

| Değişken | Değer |
|---|---|
| `ANDROID_BUILD_TOOLS` | SDK içindeki `build-tools/35.0.1` dizini |
| `GODOT_ANDROID_KEYSTORE_RELEASE_PATH` | Release PKCS#12 anahtar deposunun yolu |
| `GODOT_ANDROID_KEYSTORE_RELEASE_USER` | Anahtar adı `kolpamania` |
| `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` | Anahtar deposunun parolası |
| `APPIMAGETOOL`, `APPIMAGE_RUNTIME` | AppImage oluşturma aracı ve x86_64 çalışma zamanının dosya yolları |
| `MAKENSIS` | Varsayılan makensis dışında bir ikili kullanılacaksa yolu |

Paketler ve `SHA256SUMS` dosyası `dist/release/` dizinine yazılır. APK güncellemesinde uygulama kimliğini ve imza anahtarını koru. `export_presets.cfg` içindeki Android `version/code` değerini her Android sürümünde ilerlet.

## GitHub Actions

Sürüm değişikliğini `main` ile birleştir ve Godot sürüm adıyla eşleşen `vX.Y.Z` etiketini gönder. `Game checks` oyun kurallarını ve Web derlemesini denetler. `Publish Kolpamania` etiketten paketleri derler, doğrulama özetleriyle Release’e yükler ve Web çıktısını Pages’e aktarır.

GitHub Actions repo sırlarına `ANDROID_KEYSTORE_B64` (PKCS#12 dosyasının Base64 içeriği) ve `ANDROID_KEYSTORE_PASSWORD` eklenir. Anahtar dosyası ve parolası depo dışında yedeklenir. Bu sırlar bulunmadığında imzalı paketler yerelde hazırlanabilir. Paketler, `SHA256SUMS` ve derlenen etiketin commit kimliğini içeren `source-sha.txt` ile `release-staging/vX.Y.Z` dalına konur. `Publish Kolpamania` işi `main` üzerinden `use_staged_packages` seçeneğiyle çalıştırılır.

Repo ayarlarında **Settings → Pages → Build and deployment → Source → GitHub Actions** seçilir. Bir sürümü yeniden dağıtmak veya geri dönmek için `Publish Kolpamania` işini `main` üzerinden mevcut sürüm etiketi ve `pages_only` seçeneğiyle çalıştır. İş, yayımlanmış Web ZIP paketini özetini kontrol ederek kullanır.

Yayın sonrası Release’ten paketleri indirip `SHA256SUMS` ile doğrula. Windows kurulum ve portable sürümünü aç, Linux AppImage ve arşivini başlat, APK’yı kur ve aç, Web sürümünde ağı kapatıp bir vaka oyna.
