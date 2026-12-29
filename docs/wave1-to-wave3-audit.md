# Exhaustive Public Web & Archive Search Audit (Waves 1–3)

This audit logs **every public archive, CDN, repository, forum, and database** checked across December 2026 so future preservationists do not waste time repeating confirmed dead ends.

---

## Summary Matrix

| Vector / Source | Queries / Targets Checked | Result (Game Files `.swf`/`.xml`/`.chls`) | Notes |
|---|---|---|---|
| **Live Akamai CDN** | `zynga{1..4}-a.akamaihd.net/ninjaclans/{7001153,2001153}/Game.*.swf`, `gameSettings.xml`, `Preloader.swf`, `crossdomain.xml` | **0 (HTTP 404)** | Edge rule still points `/ninjaclans/*` to `Server: AkamaiNetStorage`, but all objects are purged. |
| **Live Zynga S3 & Servers** | `fb.ninjaclans.zynga.com`, `static.zynga.com/ninjaclans`, `zcache.zgncdn.com/ninjaclans`, `zlive.s3`, `zynga.s3`, `ninjaclans.s3` | **0 (NXDOMAIN / 403 / 404)** | Game servers completely decommissioned. |
| **Wayback Machine (Akamai & Zynga CDN)** | `zynga0-a` through `zynga9-a.akamaihd.net/ninjaclans/*`, `dojomojo`, `ninjakingdom`, `nk`, `dojo`, `ninja`, `ninjaclans-a.akamaihd.net`, `*.zgncdn.com/ninjaclans/*`, `fb.ninjaclans.zynga.com/*` | **0 game files** | `fb.ninjaclans.zynga.com/*` has only 1 capture (`2013-12-27 /images/footer`, HTTP 301). Portal/Support/Forum pages ARE archived (see `wayback-reference-urls.md`). |
| **Archive.org (Metadata + 120+ File/ZIP Audits)** | Metadata searches for `ninjakingdom`, `dojomojo`, `ninjaclans`, `5000972`, `550934211623626`, `Game.7001153.swf`, `zynga1-a`, `DumpedCache`, `pvev2_world1`. Internal `.zip` file listings audited for `decache-finds`, `dcassets5-a`, `roblox-chrome-cache-sep-12-2012`, `cityville2011`, `city-ville-23-01-2026`, `cityville_work_in_progress_20240820`, `cartown-assets`, `millsberry_cache`, `zyngadev`, `EmpiresAllies`, `castleville`, `original-farmville`, `happy-pets-facebook`, `playstation-home-cache-dump`, `comp_legacy_cache_dump_segment`, `softwarelibrary_flash`, `flashpoint` | **0 game files** | Confirmed zero multi-game Zynga browser cache dumps on Archive.org. |
| **Flashpoint Archive (Live DB & Requests)** | Live database (`ninjakingdom`, `dojomojo`, `ninjaclans`, `5000972`, `zynga`, `apps.facebook.com`) + Lost Game Requests sheet (6,882 rows) | **0** | Entire Flashpoint live DB has 0 Zynga Facebook Flash games. Existing "Dojo Mojo" (`28223fe7-...`) is an unrelated i-Ready game. Private `DumpedCache` pool is NOT publicly searchable (requires Flashpoint Discord staff grep). |
| **Other Open Flash Portals** | `flashmuseum.org`, `ruffle.rs` issues, `jpexs-decompiler` issues, `swfchan.com`, `dagobah.net`, `flashgamearchive.com`, `newgrounds.com`, `kongregate.com` | **0** | `Myrient` permanently shut down March 31, 2026. `DataHorde` hosts no public cache dumps. |
| **Global Web Archives** | `Arquivo.pt` (text + CDX), `archive.ph`/`archive.today`, `ghostarchive.org`, `perma.cc`, `megalodon.jp`, `webcitation.org` | **0** | `Common Crawl` 2013–2015 index endpoints returned HTTP 504 / timeout during Dec 2026 checks (only unchecked automated crawler, <1% expected yield). |
| **Code Hosting & Pastebins** | GitHub (repos, commits, issues), GitLab, Bitbucket, Codeberg, Gitea, Sourcegraph, SourceForge, Google Code Archive, Pastebin, Gist, JustPaste, Rentry, Dpaste, Pastie, Ideone, ControlC, Ghostbin | **0** | Checked `ninjaclans`, `dojomojo`, `ninjakingdom`, `5000972`, `550934211623626`, `Game.7001153`, `removeDefenderToriiGate`, `pvev2_world1`, `EAABot`, `60 87 1d 66 be 1f`. |
| **Zynga Revival Repos** | Full file trees of `besuper/CityVilleDotnet` (1,671 files), `Antonio225t/cityville` (19,113 files), `T-Tron/CityVille-Reboot` (2,085 files), `AcidCaos/raisetheempires` (1,496 files) | **0 *Ninja Kingdom* files** | Useful later as **AMFPHP server templates** if a client `.swf` is ever recovered. |
| **Mobile / AIR Archives** | `iOSObscura` (17,668 files), `project-jellyapk` (484 files), APKPure, APKMirror | **0** | Strictly a Facebook/Web Flash game - never shipped native iOS, Android, or Adobe AIR builds. |
| **Cheat / Hack Forums (EN, TR, RU, ID, ES, PT, ZH)** | `flashacking.net` (Wayback), `allbots.org` (Wayback), `konghack.com`, `elitepvpers.com`, `mpgh.net`, `cheatengine.org`, `fearlessrevolution.com`, `unknowncheats.me`, `trgala.com` / `trhackgala.blogspot.com`, `turkmmo`, `turkhackteam`, `donanimhaber`, `zhyk.ru`, `4pda`, `vk.com`, `nyit-nyit.net`, `kaskus.co.id`, `52pojie.cn`, `taringa.net`, `leethax.net`, `kivircikgl3.wix.com/lockerblue` | **0 SWFs / XMLs / `.ct`s** | Recovered historical smoking gun (`flashacking.net` #3622, #4167, #155749, #159333) + 39-byte raw AS3 AOB snippet. |
| **Fandom Wiki Full Audit** | `ninja-kingdom.fandom.com` (all 123 articles, 1,294 non-mainspace talk/wall/forum pages, 308 Discussions API posts, 572 files) + sister wikis (`ninja-kingdom-encyclopedia.wikia.com`, `dojo-mojo.wikia.com`) | **0 SWFs / XMLs** | Preserves **420 PNGs** (including 285+ clean transparent cache-pulled sprites) and complete stat tables. |

---

## Known False Positives (Ignore in Future Searches)
- **Flashpoint "Dojo Mojo"** (`28223fe7-a76a-4b8a-bd18-0e010ec35858`) - unrelated i-Ready math/educational game.
- **Kung Fu Panda: Dojo Mojo** - unrelated Nickelodeon Flash game.
- **Ninja Saga** (`ninja_saga.swf`) - unrelated Emagist Facebook RPG.
- **DojoMojo** - modern sweepstakes/marketing SaaS platform (`dojomojo.com`).
- **GitHub `Frax0r/DojoMojo`, `ktdev123/NinjaKingdom`, `lucasmartiness/NinjaClanShooter`** - unrelated projects.
- **`baronstrainers.com`** (`adf.ly/Wejdb`) - *Criminal Case* trainers only.
- **`zyngadev` on Archive.org** - Windows Phone/UWP XAP/APPX builds of other Zynga mobile titles (no *Ninja Kingdom*).
