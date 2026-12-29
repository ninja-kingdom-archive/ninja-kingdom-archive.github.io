# Historical Analysis: Cheat Ecosystem & Why No SWF/XML Survived Publicly

Other Zynga Facebook Flash games (*CityVille*, *FarmVille*, *Empires & Allies*) survived partly because 2011–2013 cheaters routinely distributed modified `.swf` and `gameSettings.xml` files for Charles Proxy "Map Local". Our forensic reconstruction of 2013–2015 hack forums proves **why that never happened for *Ninja Kingdom* (`ninjaclans`)**.

---

## 1. `flashacking.net` (Wayback Machine vBulletin 4 Archive)

In mid-2013, `flashacking.net` migrated to vBulletin 4 (`showthread.php?*`) and auto-censored "zynga" as `z***a`. Key surviving threads:

1. **Thread `#3622` - `dojo mojo by z***a` (Jul 28 – Aug 9, 2013)**
   - Wayback: https://web.archive.org/web/20130915201812id_/http://flashacking.net/showthread.php?3622-dojo-mojo-by-z***a
   - `cpw` (Jul 28, 2013): Inspected the SWF with a decompiler, discovered the built-in debug console on **`Shift + `` ` ``**, and asked `Morgs888` to look at it.
   - `=eko=` (Aug 9, 2013): Confirmed Sothink SWF Decompiler failed to decompile the binary.
2. **Thread `#4167` - `Open Jockey hack DojoMojo Upgrade Building and Worker` (Aug 31 – Sep 4, 2013)**
   - Wayback: https://web.archive.org/web/20130907030328id_/http://flashacking.net:80/showthread.php?4167-Open-Jockey-hack-DojoMojo-Upgrade-Building-and-Worker
   - Indonesian account booster `okiemp2` (`facebook.com/groups/DojoMojoUNIVERSAL/`) offered paid TeamViewer boosting.
   - **`Morgs888`** (owner/admin of `flashacking.net`, well-known `.swf` modder for *Battle Pirates* / *Backyard Monsters* / *War Commander*) confirmed the exploit worked, banned `okiemp2` for leeching, and **never published a Dojo Mojo / Ninja Kingdom `.swf` mod**.
3. **Thread `#155749` - `ninja-kingdom-hacks` (Dec 29, 2013 – Jan 2014)** *(The Smoking Gun)*
   - Wayback: `http://flashacking.net:80/forum/games-hacking/facebook-games-hacks-exploits-stuff/disucss-ask-question/155749-ninja-kingdom-hacks` (`20140105`, `20140107`)
   - Admin **`DaSpamer`** announced removing *Ninja Kingdom* from `Project_Flashacking` because Zynga executed target functions before memory patching could attach:
     > *"So bottom line modified SWF is the solution... Anyway, on this I call Morgs or any other .SWF makers. I'm removing Ninja Kingdom from Flashacking Project."*
   - He shared only a single 39-byte raw AS3 ABC AOB snippet (`60 87 1d 66 be 1f...`); **no modified `.swf` was ever posted.**
4. **Thread `#159333` - `release-ninja-kingdom-gold-sushi-13-01-2014-by-rox` (Jan–Feb 2014)**
   - `rox` / `roxerx` released a **live Charles Proxy SSL packet-editing method** against `fb.ninjaclans.zynga:443` - no Map Local `.swf` or `.xml` files. (Decoded `adf.ly/c3YBW` → deleted YouTube video `rABTFYsQiVc`.)

---

## 2. `allbots.org` (`EAABot` Lead Investigation)

- **Origin of lead:** A Discord user reported that their friend ported `EAABot` (*Empires & Allies* bot) to *Dojo Mojo* as a plugin.
- **Wayback Machine check (`allbots.org`, Aug 2013):**
  - `allbots.org/eaapage` (`2013-08-06`): Confirmed `EAAbot ver. 0.42beta` by `theonewalker` & `eunique` using PHP `hooks.php` plugins (`LevelUP`, `GetPart`, `GetWarRoom`, `WorldDomination`).
  - `allbots.org` homepage listed bots for 11 Zynga/Social games - **no official Dojo Mojo / Ninja Kingdom bot**.
  - `allbots.org/forum/viewforum.php?f=23` (`2013-08-30`) contained only a user request thread (`"REQUEST : Dojo Moja Trick :)"`) shortly before `allbots.org` shut down in late 2013/2014.
- **Conclusion:** The Discord contact's friend wrote an **unpublished private plugin** leveraging the shared `EngineService.dispatchBatch` AMFPHP gateway.

---

## 3. Turkish Charles Proxy & Trainer Scene (`Trgala` & `Locker BLUE`) & KongHack

- **Trgala Murat (`@trgalamurat1851` / `trgala.com` / live Blogger mirror `trhackgala.blogspot.com`):**
  - Published live Charles Proxy 3.8.1 SSL AMF breakpoint demos (`SVfgN7odcPk`, `xb4wqG-0jkw`) editing `gateway.php` battle payloads directly - never shared local `.swf` or `.xml` files.
  - Also distributed compiled trainer `Locker BLUE.EXE` (`kivircikgl3.wix.com/lockerblue`, `@LockerBlueKivGL2`) with 7 memory-patched exploits (Dumb Enemy, Super Janissary, 1000× Storage, Unlimited Jade, Instant Upgrade, Unban, Unlimited Architects) - strictly compiled trainers, never game SWFs. *(Untrusted legacy `.exe`/`.rar` links intentionally never downloaded or executed.)*
- **KongHack (`https://konghack.com/topic/8831-ninja-kingdom`, Jun 2014):**
  - Game database entry `106988-ninja-kingdom` has **0 hacks, 0 mods, 0 saves**.
  - Users `jarly` and `spyrosys` confirmed Zynga actively handed out 48-hour suspensions and level-1 account resets to anyone opening Charles Proxy or Cheat Engine.
