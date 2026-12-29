# Ninja Kingdom / Dojo Mojo - Derin Web & Arşiv Tarama Raporu

> [!IMPORTANT]
> **Net Karar (Açık İnternet):** Açık web'de (Wayback Machine, Archive.org, Flashpoint canlı veritabanı, GitHub/GitLab/Bitbucket/Pastebin, uluslararası ve Türkçe hile forumları, YouTube 2013–2015 videoları, iOS/Android arşivleri) **indirilebilir tek bir `.swf`, `gameSettings.xml` veya `.chls`/`.saz`/`.har` kaydı kalmamıştır.** Oyun açık internette gerçek anlamda **lost media** durumundadır.
>
> **Ancak kritik bir keşif yaptık:** Oyunun gerçek dahili kod adı, üretim sunucusu, Facebook App ID'si ve **tam `.swf` CDN adresi** eski Türk Charles Proxy videolarının karelerinden birebir kurtarıldı. Şimdiye kadar (senin Reddit gönderin dahil) kimse bu gerçek kod adıyla tarayıcı önbelleği (cache) aramadığı için, özel cache arşivlerinde (Flashpoint Discord, Raise the Empires, eski oyuncuların PC'leri) hâlâ bir şans doğdu.

---

## 1. Kritik Adli Bulgu: Oyunun Gerçek Kod Adı ve SWF/Sunucu Mimarisi

Eski Türkçe Charles Proxy videolarının (`SVfgN7odcPk` - 21 Ocak 2014 ve `xb4wqG-0jkw` - 13 Ocak 2014, kanal: Trgala Murat) kare kare incelenmesi ve `crt.sh` SSL sertifika şeffaflık kayıtlarıyla doğrulanan gerçek altyapı bilgileri:

| Alan | Doğrulanmış Değer | Kaynak |
|---|---|---|
| **Gerçek Dahili Kod Adı** | **`ninjaclans`** (dosya yollarında `ninjakingdom` veya `dojomojo` GEÇMİYOR!) | Charles Proxy (`SVfgN7odcPk`, `xb4wqG-0jkw`) + `crt.sh` |
| **Tam SWF CDN URL'si** | `https://zynga1-a.akamaihd.net/ninjaclans/7001153/Game.7001153.swf` | `SVfgN7odcPk` (~6:05, `Referer` başlığı) |
| **Diğer CDN Düğümleri** | `zynga1-a.akamaihd.net`, `zynga2-a.akamaihd.net`, `zynga3-a.akamaihd.net` | `SVfgN7odcPk` (~2:19, ~3:15, ~5:49) |
| **Gözlenen Flash Revizyonları** | `7001153` ve `2001153` (`Game.<rev>.swf`) | `SVfgN7odcPk` AMF `flashRevision` alanı |
| **Üretim Oyun Sunucusu** | `https://fb.ninjaclans.zynga.com` (eski IP: `184.75.170.137`) | Charles Proxy + `shark.comfsm.fm` (20 Tem 2014 proxy istatistiği) |
| **SSL Sertifika Alt Alanları** | `*.ninjaclans.zynga.com`, `*.staging.ninjaclans.zynga.com`, `*.dev1.ninjaclans.zynga.com`, `*.dev2.ninjaclans.zynga.com` | `crt.sh` Certificate Transparency kayıtları |
| **Facebook App ID** | **`550934211623626`** (`fbm_550934211623626=base_domain=.zynga.com`) | `SVfgN7odcPk` (~6:05, `Cookie` başlığı) |
| **Zynga Game ID** | `5000972` | Wayback Zynga Support & `zlive/app_assets/5000972` |
| **Oyun Motoru / Protokol** | **CityVille AMFPHP tabanı** (`POST /flashservices/gateway.php`, `application/x-amf`, `EngineService.dispatchBatch`) | `SVfgN7odcPk`, `xb4wqG-0jkw`, Zynga forum hata logları |

### Yakalanan Backend Uçları ve AMF Şeması
- **Ana RPC:** `POST https://fb.ninjaclans.zynga.com/flashservices/gateway.php`
  - Hedef: `EngineService.dispatchBatch`
  - Oturum zarfı: `{ zyAuthHash, zySig, zySnid: 1, flashRevision: "7001153" }`
  - Gözlenen servis çağrısı: `RaidService.st...`
  - PvE savaş payload alanları: `battleType` (`"pve"`), `world` (`"pvev2_world1"`), `level` (`"pvev2_w01_01"` / `"pvev2_w01_02"`), `starsEarned`, `percentDamage`, `palaceDestroyed`, `jadeMineDestroyed`, `treasureEarned`, `removeDefenderToriiGate`, `replayIndexing`, `replayActions`, `keyframedReplayActions`, `randomSeeds`, `deactivatedTraps`, `trappedUnits`, `resourcesStolen` (`gold`, `goldStolenStorageOverflow`, `food`, `foodStolenStorageOverflow`, `goldStolenUncollected`, `foodStolenUncollected`), `buildingsResourced`, `buildingsDamaged`.
- **Diğer PHP/JSON uçları:**
  - `POST /record_stats.php`
  - `GET /citygrid.php?zyAuthHash=...` (CityVille mirasından!)
  - `GET /leaderboard.php?action=fetch&zySig=...`
  - `GET /battlelog.php?action=getBattleLogs&zySig=...`
  - `GET /session.json?&action=refreshSig&zySnid=1&...`
  - `POST /splunkErrorLog.php`

> [!TIP]
> **EAABot gizeminin çözümü:** Discord'daki kişinin *"arkadaşım Empires & Allies için olan EAABot'u Dojo Mojo'ya portladı"* demesinin sebebi tam olarak bu! Hem *Empires & Allies* hem *CityVille* hem de *Ninja Kingdom* aynı Zynga AMFPHP protokolünü (`flashservices/gateway.php` + `EngineService.dispatchBatch`) kullanıyordu.

---

## 2. Beş Vektörlü Tarama Özeti

### Vektör 1 - YouTube 2013–2015 Hile, Trainer & Charles Proxy Videoları
- **Tarananlar:** 2013–2015 dönemi Cheat Engine, Charles Proxy, Fiddler, Locker BLUE, Trgala ve İspanyolca/Türkçe/İngilizce hack videoları (`SVfgN7odcPk`, `xb4wqG-0jkw`, `LKYb8fhAA0Y`, `urIU0se-AZs`, `N49ydqE5W8Q`, `EtXUDXc-J8E`, `mtyOiWZg8rw`, `KSTgHvDQTnA`, `8l5VSo11IYU`, `IPa0K3BrT_E`, `FVqv3i7Nkfs`, `xcW6Z-t96fM`).
- **Sonuç:** Hiçbir video açıklamasında veya yorumunda hayatta kalan `.swf`, `.xml`, `.ct`, `.chls` veya EAABot eklentisi yok. Eski trainer `.exe`/`.rar` dosyaları (MediaFire `Project_Flashacking.EXE`, `trgalaflash.rar` - güvenlik riskli / şifreli / ölü) sadece bellek/paket yaması yapan çalıştırılabilir dosyalardı, oyun SWF'si barındırmıyorlardı.
- **Kazanç:** `SVfgN7odcPk` ve `xb4wqG-0jkw` videoları sayesinde yukarıdaki **tam `ninjaclans` CDN/SWF yolu, FB App ID ve AMF şeması** kurtarıldı.

### Vektör 2 - Wayback Machine, Zynga CDN, Resmi Forumlar & `allbots.org`
- **CDN & Canlı Akamai Kontrolü:**
  - `https://zynga1-a.akamaihd.net/ninjaclans/7001153/Game.7001153.swf` canlı CDN'de **HTTP 404** (silinmiş).
  - Wayback Machine Availability API ve CDX sorgularında `fb.ninjaclans.zynga.com`, `ninjaclans-a.akamaihd.net`, `zynga1..4-a.akamaihd.net/ninjaclans`, `ninjaclans.zgncdn.com`, `static.zynga.com/ninjaclans` ve `Game.7001153.swf` için **0 kayıt** var.
  - `zynga.com/play/ninjakingdom` (2014 Wayback kaydı) sadece `zlive` portal sarmalayıcısını içeriyor; oyun SWF'sini yüklemiyor.
- **`allbots.org` (EAABot) Arşivi:**
  - Wayback Ağustos 2013 kayıtlarına göre `allbots.org` ana sayfasında sadece *CoasterVille, Dragon City, ChefVille, The Ville, CastleVille, CityVille, Pioneer Trail, Empires & Allies (`EAAbot ver. 0.42beta`, geliştiriciler: `theonewalker` & `eunique`), Hidden Chronicles, Mafia Wars 2, Adventure World* botları vardı.
  - Resmi bir Dojo Mojo / Ninja Kingdom botu hiç yayımlanmadı; sadece `forum/viewforum.php?f=23` ("Other games", 30 Ağustos 2013) altında `"REQUEST : Dojo Moja Trick :)"` başlıklı bir istek konusu açılmıştı ve site 2013 sonu/2014'te kapandı. Yani Discord'daki kişinin arkadaşının yazdığı eklenti **özel/yayınlanmamış** bir porttu.
- **Resmi Zynga Forumları ve Destek Sayfaları (ARŞİVLENMİŞ):**
  - `zyngaplayerforums.com` (`2095-Dojo-Mojo` / `2095-Ninja-Kingdom`, `2096-Bug-Reporting`, `2097-General-Discussion`, `2098-Feedback-amp-Suggestions`) ve `support.zynga.com/article/ninja-kingdom/*` sayfaları Wayback'te geniş ölçüde duruyor. Oyun mekanikleri ve hata kodları için referans niteliğinde (ör. `Bad building on Target User: ship_0`), ancak `.swf` veya oyun dosyası içermiyor.

### Vektör 3 - GitHub, GitLab, Bitbucket, Pastebin & Hile Forumları
- **Kod Barındırma Platformları:** `ninjakingdom`, `dojomojo`, `ninjaclans`, `5000972`, `550934211623626`, `Game.7001153.swf`, `pvev2_world1`, `removeDefenderToriiGate`, `EAABot` aramalarında **0 ilgili depo, commit, issue veya paste** çıktı.
- **Uluslararası ve Türkçe Hile Forumları:** `elitepvpers`, `konghack` (topic `8831-ninja-kingdom` - 2014'te Charles açanların 2 gün ban yediğini ve hile yapılamadığını doğruluyor), `mpgh`, `cheatengine.org`, `fearlessrevolution`, `unknowncheats`, `donanimhaber`, `turkhackteam`, `4pda`, `vk`, `kaskus`, `taringa`, `mpcforum` tarandı. Sadece eski istek konuları ve Türkçe Blogspot aynaları (`trhackgala.blogspot.com`, `facebookoyunhileleriindir.blogspot.com`) mevcut; kurtarılabilir oyun dosyası yok.

### Vektör 4 - Oyun Koruma Ağları, Cache Havuzları & Zynga Private Server Toplulukları
- **Flashpoint Archive Canlı Veritabanı:** Tüm veritabanında **0 Zynga Facebook Flash oyunu** var (oradaki "Dojo Mojo" tamamen alakasız bir i-Ready eğitim oyunu).
- **Flashpoint Lost Game Requests (6.882 satır):** *Ninja Kingdom / Dojo Mojo / 5000972 / ninjaclans* için **0 talep** - bugüne kadar kimse Flashpoint'e resmi olarak bile talep açmamış!
- **Archive.org:** *Ninja Kingdom*, *Dojo Mojo*, `5000972`, `ninjaclans`, `550934211623626` için **0 öğe**. Genel bir "Zynga çoklu oyun cache dump'ı" yok; yalnızca tekil diğer oyun kurtarmaları (`original-farmville`, `EmpiresAllies`, `cityville2011`, `castleville`) mevcut.
- **DataHorde & Myrient:** DataHorde sadece blog/araç barındırıyor (ham cache dump yayınlamıyor). Myrient 31 Mart 2026'da kalıcı olarak kapandı.
- **Mobil / AIR / Standalone:** `iOSObscura` (17.668 dosya), `project-jellyapk` (484 dosya), APKPure/APKMirror/Kongregate/Newgrounds denetlendi. Oyun **sadece Facebook/Zynga.com Flash** sürümü olarak çıktı, hiçbir zaman iOS/Android/AIR paketi olmadı.
- **Zynga Revival Repoları:** `AcidCaos/raisetheempires`, `besuper/CityVilleDotnet`, `Antonio225t/cityville`, `T-Tron/CityVille-Reboot` incelendi - Ninja Kingdom kaydı yok ama aynı `CityVille` / `Empires & Allies` altyapısına sahip topluluklar.

### Vektör 5 - Fandom Wiki & Geliştirici Jeneriği
- **Yerel Wiki Arşivimiz (`wiki-archive/`):** 123 makale ve 547 görsel incelendi; sadece 9 harici URL var (Facebook, Zynga forumları, Twitter `@_ninjakingdom`, YouTube fragmanı). Toplam **285 şeffaf (alpha) sprite** 2014-2015 dönemindeki wiki katkıcıları tarafından tarayıcı önbelleğinden çekilip yüklenmiştir.
- **Geliştirici Ekip (Zynga San Francisco + Zynga San Diego / Carlsbad, yalnızca tarihsel jenerik):**
  - **Matt Monasch** (Full-stack mühendis, *CityVille* & *Dojo Mojo*)
  - **Kevin Dressel** (Programcı, *CityVille* / *Ninja Kingdom*)
  - **Tom Casey** (VP/GM, Zynga San Diego)
  - **Dave Tully** (Lead Animator)
  - **Casey Edwards** (Konsept sanatçı; Sarah Lowe ve Irene Strychalski ile erken konseptler)
  - **Corey Barba** (Sanatçı / Animatör), **Tom Biondolillo** (Konsept sanat), **Jim Diaz** (Ses tasarımı)
- **Kamuya açık animasyon reel / sprite sheet / OST:** Yok.

---

## 2B. İkinci Dalga (Wave-2) `ninjaclans` Odaklı Kesin Kapanış Taraması

Yeni bulunan `ninjaclans`, `Game.7001153.swf`, `Game.2001153.swf` ve `550934211623626` kimlikleriyle ilk dalgada bakılmayan tüm açık arşivler de tek tek kapatıldı:

- **Archive.org Dosya & ZIP İçi Tarama (120+ öğe):** Eski PC tarayıcı cache dökümleri ve Zynga/Facebook paketlerinin (`/metadata/<id>/files` ve `/download/<id>/*.zip/` iç dosya listeleri: `decache-finds`, `dcassets5-a`, `roblox-chrome-cache-sep-12-2012`, `cityville2011`, `cityville_work_in_progress_20240820`, `cartown-assets`, `millsberry_cache`, `zyngadev`, `EmpiresAllies`, `castleville`, `original-farmville`, `happy-pets-facebook`, `comp_legacy_cache_dump_segment`, `akamaihd.net-SNAPSHOTS/HISTORY`) tamamı temiz çıktı (**0 eşleşme**).
- **Wayback Machine (Tüm Akamai Düğümleri & Küresel Arşivler):** `zynga0-a` ile `zynga9-a.akamaihd.net/ninjaclans/*` (10 alt alan adının tamamı), `Arquivo.pt` (Portekiz/küresel 2013–2015 arşivi), `Sourcegraph` kaynak kod araması, JPEXS/Ruffle GitHub issue'ları, Rus/Endonezya/Çin/İspanyol forumları (`zhyk.ru`, `nyit-nyit.net`, `leethax.net`, `kivircikgl3.tr.gg`) **0 oyun dosyası** verdi. `fb.ninjaclans.zynga.com` için Wayback'te tüm tarihte sadece 1 boş yönlendirme kaydı (`2013-12-27 /images/footer` HTTP 301) var.
- **Canlı Akamai CDN Kanıtı:** `https://zynga1-a.akamaihd.net/ninjaclans/*` yolundaki Akamai yönlendirme kuralı bugün bile hâlâ `Server: AkamaiNetStorage` döndürüyor (kök dizin `AmazonS3`'e düşerken), fakat içindeki tüm dosyalar (`Game.7001153.swf`, `Game.2001153.swf`, `gameSettings.xml`, `Preloader.swf`) tamamen silinmiş (**HTTP 404**). `fb.ninjaclans.zynga.com` ise `NXDOMAIN`.
- **Neden açık internette tek bir `.swf` / `gameSettings.xml` bile dolaşmadığının tarihsel kanıtı (`flashacking.net` Wayback konuları `3622`, `155749`, `159333`):**
  - 28 Temmuz 2013'te (`3622-dojo-mojo`) `cpw` adlı kullanıcı SWF'de `Shift + \`` ile açılan gizli debug konsolu bulduğunu ama Sothink SWF Decompiler'ın dosyayı decompile edemediğini yazmış.
  - 29 Aralık 2013'te (`155749-ninja-kingdom-hacks`) `Project_Flashacking` admini **`DaSpamer`**, Zynga yamayı engellediği için *Ninja Kingdom*'ı projeden kaldırdığını (*"bottom line modified SWF is the solution... I call Morgs or any other .SWF makers"*) duyurmuş - sadece orijinal SWF'den **39 baytlık tek bir AS3 ABC bytecode AOB parçası** paylaşmış (`60 87 1d 66 be 1f d1 66 a1 1f ...`), ama **hiç kimse modifiye `.swf` veya `gameSettings.xml` yayınlamamış**.
  - 2014'teki tüm çalışan hileler (`rox` - `fb.ninjaclans.zynga:443`, `Trgala`, `Locker BLUE`) Charles Map Local `.swf`/`.xml` dağıtmak yerine **canlı Charles SSL paket düzenleme** ve **derlenmiş bellek trainer'ı** kullanmış. Diğer Zynga oyunları (*CityVille*, *Empires & Allies*) modifiye `.swf`/`gameSettings.xml` paylaşıldığı için açık internette yaşadı; *Ninja Kingdom*'da bu hiç yaşanmadı.

---

## 2C. Üçüncü Dalga (Wave-3) Derin OSINT & Birincil Kaynak Bulguları

3. dalgada `Morgs888`, 39 baytlık AS3 AOB kodu (`60 87 1d 66 be 1f...`), tüm Pastebin klonları (`justpaste`, `rentry`, `dpaste`, `pastie`, `ideone`, `gist`), alternatif web arşivleri (`archive.ph`, `ghostarchive`, `perma.cc`, `megalodon.jp`), Fandom'un tüm 308 Discussions/Message Wall gönderisi + 572 dosyası ve eski Zynga geliştiricilerinin portföyleri tek tek tarandı.

- **Client `.swf` / `.xml` / `.ct` / `.chls` Sonucu:** **Açık internette kesin olarak 0.**
  - `flashacking.net` vBulletin4 konusu `4167` (`2013-09-01`) ile `Morgs888`'in `flashacking.net` sahibi/admini olduğu, Dojo Mojo açığının çalıştığını bizzat doğruladığı ama `okiemp2` (`DojoMojoUNIVERSAL`) konusunu kilitlediği ve hiçbir zaman Dojo Mojo/Ninja Kingdom `.swf` modu yayınlamadığı kesinleşti.
  - `flashacking.net` konusu `3622` (`2013-07-28`): `cpw`, SWF içinde **`Shift + \``** tuşuyla açılan yerleşik bir debug konsolu bulunduğunu ve eski Sothink SWF Decompiler'ın dosyayı decompile edemediğini teyit etti.
  - Fandom Wiki'de 1.294 konuşma/mesaj duvarı/forum sayfası ve Discussions API'deki 308 gönderinin tamamında `.swf`/`.xml`/arşiv linki yok (`Canti-sama`'nın `IceTower-Lvl5.png` ve `Tank.png` dosyalarının doğrudan tarayıcı önbelleğinden alınan gevşek PNG'ler olduğu doğrulandı; `adf.ly/c3YBW` çözüldü ancak hedef YouTube videosu `rABTFYsQiVc` silinmiş).

### Wave-3'te Kurtarılan Somut Birincil Kaynaklar (Tamamı Canlı / Doğrulanmış)
1. **Yeni Doğrulanan Backend PHP Uçları & Demo Uygulama (Wayback `apps.facebook.com/ninjakingdom*`):**
   - `apps.facebook.com/ninjakingdom/flash.php`
   - `apps.facebook.com/ninjakingdom/preauth.php`
   - `apps.facebook.com/ninjakingdom/reward.php?action=app_notif&sendkey=...&fb_ref=upgrade_complete`
   - `apps.facebook.com/ninjakingdom-demo/` (alternatif demo canvas!)
2. **Orijinal 3D Resmi Fragman & Sinematik Reel (Dave Tully - Lead Animator, Zynga Carlsbad):**
   - **Orijinal 3D Fragman (74 sn, Vimeo - `"Ninja Kindom Trailer"` yazım hatasıyla):** https://vimeo.com/94662791
   - **Sinematik Reel (195 sn, Vimeo):** https://vimeo.com/111586110
3. **Orijinal Yapım Flash Animatic & Konsept Sanatlar (Corey Barba & Casey Edwards):**
   - **Yapım Flash Animatic (YouTube, 0:23 - `"Ninja Village Animatic"`):** https://www.youtube.com/watch?v=kVjaJwrjlkU
   - **Casey Edwards İlk Konseptler (ArtStation):** https://www.artstation.com/artwork/KaOrk9
4. **4 Doğrulanmış Resmi Zynga / KongHack PNG Görseli:**
   - Masaüstü açılış banner'ı (505 KB): https://web.archive.org/web/20150223040552id_/https://zynga.com/sites/default/files/styles/gametop__standard/public/ninja_kingdom_gamelanding_desktop.png?itok=TAtDlOe3
   - Resmi marka logosu (130 KB): https://web.archive.org/web/20140719083458id_/https://support.zynga.com/resources/common/images/ninja-kingdom/ninja-kingdom-brand.png
   - Destek arka planı: https://web.archive.org/web/20140719090046id_/https://support.zynga.com/resources/common/images/ninja-kingdom/ninja-kingdom-background.png
   - Resmi S3 uygulama ikonu (128px): https://kh-gameimages-us.s3.amazonaws.com/000000106988-128.png

---

## 3. Eski Disklerde Aranacak Doğrulanmış Anahtar Kelimeler

Oyun 7 Temmuz 2015'te (2020 sonundaki büyük Flash EOL arşivleme dalgasından 5.5 yıl önce) kapandığı için açık web tarayıcılarına takılmadı. Orijinal `Game.*.swf` dosyasını bulmanın tek gerçekçi yolu, 2013-2015 yıllarında Facebook'ta bu oyunu oynamış eski bir bilgisayarın tarayıcı önbelleğidir.

**Doğru arama anahtarları:**
> `ninjaclans` · `zynga1-a.akamaihd.net/ninjaclans` · `zynga2-a.akamaihd.net/ninjaclans` · `zynga3-a.akamaihd.net/ninjaclans` · `Game.7001153.swf` (ve `Game.*.swf`) · `fb.ninjaclans.zynga.com` · `550934211623626` · `5000972`

Kayıp Flash oyunlarıyla ilgilenen genel koruma toplulukları: Flashpoint Archive, Lost Media Wiki ve r/DHExchange.
