# Ninja Kingdom (Dojo Mojo) Archive

If you played **Ninja Kingdom** (originally **Dojo Mojo**) on Facebook between July 2013 and July 7, 2015, you probably remember how it vanished once the servers went offline. We're a small group of former players who still miss the game, want to save everything that's left of it, and hope to get it playable again someday for old fans with zero commercial intent.

**Live site (8 languages):** https://ninja-kingdom-archive.github.io/

**Found a file on an old PC?** [Share a lead](https://github.com/ninja-kingdom-archive/ninja-kingdom-archive.github.io/issues/new/choose) · **Want something removed?** [Request immediate takedown](https://github.com/ninja-kingdom-archive/ninja-kingdom-archive.github.io/issues/new?template=takedown-request.yml)

## Checking an Old 2013-2015 Computer or Drive?

Searching for "Ninja Kingdom" or "Dojo Mojo" won't match old browser caches because Zynga served the game under the internal name `ninjaclans`. These are the exact strings that appear in surviving captures and cache dumps:

| Field | Value |
|---|---|
| Internal codename | `ninjaclans` |
| Exact SWF URL | `https://zynga1-a.akamaihd.net/ninjaclans/7001153/Game.7001153.swf` (also rev `2001153`) |
| CDN shards | `zynga1-a` .. `zynga3-a.akamaihd.net/ninjaclans/` |
| Production server | `fb.ninjaclans.zynga.com` (legacy IP `184.75.170.137`) |
| Facebook App ID | `550934211623626` |
| Zynga Game ID | `5000972` |
| Binary SWF signature (39 B) | `60871d66be1fd166a11f62082401a161961f60871d2ce62a60871d2ce62a66a11f2401a161a11f` |

## What's Inside This Repository

- `index.html`: Main site (8 languages via `data/i18n.js`) with simple steps for checking an old PC, gameplay screenshots and video links, 6 Maya 3D rigs, 2 concept sheets, featured wiki sprites, Charles Proxy captures, AMF protocol and AS3 bytecode notes, search audit, developer credits, and docs.
- `wiki.html`: Offline reader for all 123 saved Fandom Wiki articles (stat tables, inline resource icons, internal links, local images, raw wikitext) plus 247 saved wall and forum posts.
- `gallery.html`: Searchable gallery of all 547 saved Fandom Wiki images (545 WebP + 2 ICO, including 285 transparent alpha sprites, 13.2 MB total).
- `assets/`: Charles Proxy captures (`charles/`), official Zynga banners and concept sheets (`official/`), Dave Tully Maya 3D rigs (`rigs/`), and Fandom Wiki images (`wiki/`).
- `data/`: `i18n.js`, `wiki_data.js`, `articles.json`, `images_meta.json`, `discussions_sanitized.json`, `identifiers.json`.
- `docs/`: Server and CDN notes, AMF protocol and bytecode notes, Wave 1-3 search audit, 2013-2015 forum history, Wayback links, Turkish deep-scan report, developer credits, surviving media list, and the read-only `scan-old-pc-cache.ps1` script.

## Fan Project & Takedown Notice

This is a hobby project put together by former players, with no affiliation with Zynga and zero commercial intent (no ads, no donations, and nothing for sale). We just want to keep the history of the game alive and, if the original client files ever turn up, hopefully let old fans play it again someday.

All trademarks, game assets, 3D renders, concept sheets, and media belong to Zynga and the original artists and community contributors (including Dave Tully, Corey Barba, Casey Edwards, Fandom Wiki editors, and original video uploaders). If you are a rights holder, former developer, artist, or creator and want any file, image, or link removed, please [open a takedown issue](https://github.com/ninja-kingdom-archive/ninja-kingdom-archive.github.io/issues/new?template=takedown-request.yml) and we will remove it right away.
