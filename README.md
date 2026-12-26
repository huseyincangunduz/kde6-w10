# kde6-w10

[English](README.en.md)

KDE Plasma 6 için Windows 10 görünümü. Fedora 45 ve Plasma 6.8 üzerinde denendi.

## Kurulum

```bash
./kur.sh
```

Betik değiştireceği ayarları önce `~/.local/share/kde6-w10-yedek/` altına yedekler. Yeniden çalıştırmak güvenlidir, güncelleme için de aynı komut kullanılır.

| Seçenek | Etkisi |
|---|---|
| `-y` | Soru sormaz |
| `--klassysiz` | Klassy'yi kurmaz, ayarlarına dokunmaz |
| `--panelsiz` | Panelin düzenini değiştirmez |

Sonunda paneli yeniden başlat:

```bash
systemctl --user restart plasma-plasmashell.service
```

## İçindekiler

| Yol | Ne yapar |
|---|---|
| `renk-semasi/` | W10 Koyu ve W10 Açık renk şemaları |
| `plasma-stili/w10-dark/` | Panel, görev düğmeleri ve köşeli açılır pencereler |
| `plasmoid/…baslat10` | Döşemeli başlat menüsü |
| `plasmoid/…peek10` | İnce "masaüstünü göster" düğmesi, üzerinde bekleyince göz atma |
| `plasmoid/…tepsi10` | Gizli tepsi simgeleri için küçük pencere |

## Klassy

Pencere çerçeveleri ve uygulama stili [Klassy](https://github.com/paulmcauley/klassy)'den gelir. Klassy bu depoda bulunmaz. Kurulu değilse betik, Fedora'da resmî deposundan indirip derler (`sudo` ister). Diğer dağıtımlarda önce Klassy'yi kendin kur, sonra betiği çalıştır.

Kullanılan ön ayar **Defenestrated 10**. Elle seçmek için: Klassy ayarları → Presets… → Defenestrated 10 → Load.

Betik Klassy'nin `plasma6.6` dalını kullanır. Başka bir dal için: `KLASSY_DAL=master ./kur.sh`

## Bilinenler

- `tepsi10`, KDE sistem tepsisinin iç yapısını kullanır ve büyük bir Plasma güncellemesinde bozulabilir. Tepsiyi bulamazsa KDE'nin kendi oku görünür kalır.
- Sistem Ayarları'nda özel vurgu rengi seçmek şemadaki seçim renklerini ezer. Vurgu rengini "renk şemasından" olarak bırak.

## Kaynaklar ve lisans

Bu proje [GPL-3.0-or-later](LICENSE) ile lisanslıdır. Başka projelerden türeyen parçalar kendi lisanslarını korur:

- `baslat10`: [Zren/plasma-applet-tiledmenu](https://github.com/Zren/plasma-applet-tiledmenu) çatalı, GPL-2.0+. [huseyincangunduz/plasma-applet-tiledmenu](https://github.com/huseyincangunduz/plasma-applet-tiledmenu) deposunun `huso` dalından (`e27fbc3`) alındı, artık burada geliştiriliyor.
- `plasma-stili/w10-dark`: Klassy Dark (Paul A McAuley) ve KDE'nin varsayılan Plasma stilinden türetildi, [LGPL](LICENSES/LGPL-2.1.txt).
- Renk şemaları KDE Breeze şablonuna dayanır, LGPL-2.0-or-later.

Windows, Microsoft'un ticari markasıdır. Bu proje Microsoft ile bağlantılı değildir, logo, simge ya da font içermez.
