# Kolpamania

Kolpamania, kurgusal iddiaları kanıtlarla karşılaştırdığın Türkçe bir dedektiflik oyunu. İddiayı oku, üç kanıt kartını incele ve **Tutarlı** ya da **Kolpa** kararını ver. Kolpa diyorsan çelişen kanıtı seç. Her dosya sonunda kararın gerekçesini görürsün.

**[Sürümleri indir](https://github.com/kaansavukduran/kolpamania/releases)**

## Web

GitHub Releases’deki `-web.zip` paketini aç. Paketin içinden şu komutla yerel sunucuyu başlat ve tarayıcıda `http://localhost:8088` adresine git.

```sh
python3 -m http.server 8088
```

Web sürümü ilk açılışta oyun dosyalarını tarayıcıya kaydeder. Önbellek tamamlandığında tarayıcıda çevrimdışı yeniden açılabilir. En iyi skor kullandığın cihazda saklanır.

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
