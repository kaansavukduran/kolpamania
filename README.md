# Kolpamania

Kolpamania, kurgusal iddiaları kanıtlarla karşılaştırdığın Türkçe bir dedektiflik oyunu. İddiayı oku, üç kanıt kartını incele ve **Tutarlı** ya da **Kolpa** kararını ver. Kolpa diyorsan çelişen kanıtı seç. Her dosya sonunda kararın gerekçesini görürsün.

**[Son sürümü indir](https://github.com/kaansavukduran/kolpamania/releases/latest)**

![Kolpamania ana menüsü ve oyun modları](docs/kolpamania.png)

## Oyun modları

- **Kolpa Avcısı.** Kurgusal arşivdeki 12 vakayı tek başına oyna. Her doğru karar bir puan kazandırır. Vaka sırası yeni oyunda değişir.
- **Yerel düello.** Kolpacı kanıtları okuyup bir iddia seçer ve cihazı Avcıya verir. Avcı doğru karar verirse bir puan alır. Yanlış karar Kolpacıya puan kazandırır. Her oyuncu iki rolü de üçer kez oynar.

## Paketler

| Platform | Paket | Açma |
|---|---|---|
| Android 7+ | İmzalı `-android.apk` | APK’yı telefona yükle. |
| Windows x64 | `-windows-x64-setup.exe` | Kullanıcı hesabına kur. |
| Windows x64 portable | `-windows-x64-portable.zip` | ZIP’i aç ve yanındaki `.pck` dosyasıyla birlikte `Kolpamania.exe`yi çalıştır. |
| Linux x64 | `-linux-x64.AppImage` | `chmod +x` ile çalıştırma izni ver ve aç. |
| Linux x64 arşiv | `-linux-x64.tar.gz` | Arşivi aç ve `Kolpamania.x86_64` dosyasını çalıştır. |

Paketler indirildikten sonra oyun çevrimdışı çalışır. Windows paketleri kod imzası taşımıyor. Sürümdeki dosyaların SHA-256 özetlerini `SHA256SUMS` ile denetleyebilirsin.

## Web

GitHub Releases’deki `-web.zip` paketini aç. Paketin içinden şu komutla yerel sunucuyu başlat ve tarayıcıda `http://localhost:8088` adresine git.

```sh
python3 -m http.server 8088
```

Web sürümü ilk açılışta oyun dosyalarını tarayıcıya kaydeder. Önbellek tamamlandığında tarayıcıda çevrimdışı yeniden açılabilir. Yeni sürüme geçerken oyunun açık sekmelerini kapatıp yeniden aç. En iyi skor tarayıcıda saklanır.

## Geliştirme

Projeyi [Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/) ile aç. Vaka metinleri [data/cases.json](data/cases.json) dosyasındadır. Testleri çalıştırmadan önce motorun fontları ve görselleri içe aktarmasını bekle.

```sh
godot --headless --editor --import --quit
godot --headless --script tests/test_game.gd
```

Eşleşen Godot export şablonları kurulduktan sonra `scripts/build-release.sh web` Web paketi üretir. Android imzalama, Windows paketleme, Linux AppImage ve GitHub Pages yayın adımları [yayın kılavuzunda](packaging/RELEASING.md) bulunur.

## Katkı

Bir hata için [Issues](https://github.com/kaansavukduran/kolpamania/issues) sayfasında sürümü, platformu ve hatayı tekrar oluşturma adımlarını yaz. Yeni bir vaka eklerken özgün bir iddia, üç ayrı kanıt ve tek bir doğrudan çelişki ya da tutarlı bir gerekçe kullan.

Kod [MIT](LICENSE) lisansıyla yayımlanır. Godot ve yazı tiplerinin bildirimleri [assets](assets/) dizinindedir.
