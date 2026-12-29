# Technical Architecture - Server, CDN & Platform Identifiers

All values below are **primary-source verified** from 2014 Charles Proxy captures (`SVfgN7odcPk`, `xb4wqG-0jkw`), Certificate Transparency logs (`crt.sh`), Wayback Machine captures (`apps.facebook.com`, `support.zynga.com`, `zyngaplayerforums.com`), live Akamai edge headers, and College of Micronesia July 2014 proxy stats (`shark.comfsm.fm`).

---

## 1. Core Identity Table

| Field | Verified Value | Primary Source |
|---|---|---|
| **Public Titles** | *Dojo Mojo* (Jul 2013 – late 2013) → *Ninja Kingdom* (late 2013 – Jul 7, 2015) | Official Zynga Forums / Support |
| **Internal Zynga Codename** | **`ninjaclans`** | Charles Proxy (`SVfgN7odcPk`, `xb4wqG-0jkw`) + `crt.sh` |
| **Zynga Game ID** | **`5000972`** | `support.zynga.com` & `zynga1-a.akamaihd.net/zlive//app_assets/5000972/` |
| **Facebook App ID** | **`550934211623626`** | Cookie `fbm_550934211623626=base_domain=.zynga.com` (`SVfgN7odcPk` @ ~6:05) + `appdata.com` |
| **Facebook Canvas Slugs** | `apps.facebook.com/ninjakingdom/`, `apps.facebook.com/dojomojo/`, `apps.facebook.com/ninjakingdom-demo/` | Wayback Machine (`apps.facebook.com/ninjakingdom*`) |
| **Zynga Portal Slugs** | `zynga.com/play/ninjakingdom`, `zynga.com/games/ninja-kingdom`, `zyngagames.com/play/ninjakingdom?cam=5000972` | Wayback Machine |
| **Client Versions (Public)** | `14.02.05`, `14.03.24` (date-based release strings) | User research / Zynga Forums |
| **Client Flash Revisions (CDN)** | **`7001153`** (Jan 21, 2014) and **`2001153`** | Charles Proxy `Referer` & AMF `flashRevision` (`SVfgN7odcPk`) |
| **Client Technology** | Adobe Flash (Flex / ActionScript 3, AVM2) | Matt Monasch portfolio + `SVfgN7odcPk` + `flashacking.net` |
| **Backend Technology** | PHP + AMFPHP (`application/x-amf`), shared **CityVille** engine stack | Charles Proxy (`EngineService.dispatchBatch`, `citygrid.php`) + Matt Monasch resume |

---

## 2. Exact SWF & Static Asset CDN Structure

- **Verified Full SWF URL (`SVfgN7odcPk` @ ~6:05 `Referer` header):**
  ```text
  https://zynga1-a.akamaihd.net/ninjaclans/7001153/Game.7001153.swf
  ```
- **Observed Origin Header:** `https://zynga1-a.akamaihd.net`
- **Observed Flash Revisions:** `7001153`, `2001153` → pattern: `https://zynga{1..3}-a.akamaihd.net/ninjaclans/{revision}/Game.{revision}.swf`
- **Observed Akamai CDN Shards (`SVfgN7odcPk`):**
  - `https://zynga1-a.akamaihd.net:443`
  - `https://zynga2-a.akamaihd.net:443`
  - `https://zynga3-a.akamaihd.net:443`
- **Live CDN Forensic Status (Checked Dec 2026):**
  - `https://zynga1-a.akamaihd.net/ninjaclans/*` still routes at the Akamai edge to `Server: AkamaiNetStorage` (while root `/` falls through to `AmazonS3`), proving the `/ninjaclans/` NetStorage origin mapping once hosted the game - all tested files (`Game.7001153.swf`, `Game.2001153.swf`, `gameSettings.xml`, `Preloader.swf`, `crossdomain.xml`) return **HTTP 404 (purged)**.
- **Loose Cached Asset Evidence:** Fandom Wiki uploader `Canti-sama` explicitly noted pulling clean PNGs directly from browser cache as late as March 20, 2015 (`IceTower-Lvl5.png`, `Tank.png`), confirming at least building/unit icons were downloaded as loose image assets by the Flash client rather than solely embedded inside `Game.*.swf`.

---

## 3. Production & Staging Game Servers

- **Production Backend Host:** `https://fb.ninjaclans.zynga.com` (also observed over `http://` in `xb4wqG-0jkw` on Jan 13, 2014)
- **Legacy Production IP:** `184.75.170.137` (`xb4wqG-0jkw` Charles Proxy Overview)
- **Current DNS Status:** `NXDOMAIN`
- **SSL Certificate Transparency Subdomains (`crt.sh` query `%.ninjaclans.zynga.com`):**
  - `ninjaclans.zynga.com` & `*.ninjaclans.zynga.com`
  - `staging.ninjaclans.zynga.com` & `*.staging.ninjaclans.zynga.com`
  - `dev1.ninjaclans.zynga.com` & `*.dev1.ninjaclans.zynga.com`
  - `dev2.ninjaclans.zynga.com` & `*.dev2.ninjaclans.zynga.com`
- **Auxiliary Zynga & Facebook Hosts Observed:**
  - `https://track.api.zynga.com:443`
  - `https://graph.facebook.com:443`
  - `https://fbcdn-profile-a.akamaihd.net:443`
  - `https://static.ak.fbcdn.net`

---

## 4. Shared Engine Lineage (Why *CityVille* / *Empires & Allies* Matter for Revival)

*Ninja Kingdom* was built by members of Zynga's **San Francisco *CityVille* team** (e.g., Matt Monasch, Kevin Dressel) paired with **Zynga San Diego / Carlsbad** leadership (Tom Casey, Dave Tully). Proof of direct codebase inheritance from *CityVille*:
1. Uses identical AMFPHP RPC gateway: `POST /flashservices/gateway.php` → `Target: EngineService.dispatchBatch` with `{ zyAuthHash, zySig, zySnid, flashRevision }`.
2. Uses `/citygrid.php?zyAuthHash=...` endpoint directly named after *CityVille*'s city grid.
3. Official Zynga Forum bug log (`showthread.php?1978196-Loading-Issues`) quotes the verbatim *CityVille* error string: `"Oops! There is an error with the city you are trying to load. Bad building on Target User: ship_0"`.
4. Explains why a Discord user's friend could port `EAABot` (*Empires & Allies* AMFPHP bot) to *Dojo Mojo* as a plugin.

**Implication for future private-server revival:** If `Game.*.swf` ever surfaces from a private cache, existing open-source AMFPHP emulators (`besuper/CityVilleDotnet`, `AcidCaos/raisetheempires`, `Antonio225t/cityville`) already implement the core `EngineService.dispatchBatch` transport layer.
