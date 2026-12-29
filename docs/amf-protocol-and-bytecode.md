# Captured Network Protocol, AMF Schema & AS3 Bytecode Evidence

Everything below was transcribed directly from 2014 Charles Proxy 3.8.1 captures (`SVfgN7odcPk`, `xb4wqG-0jkw`), Wayback Machine (`apps.facebook.com/ninjakingdom*`), and archived `flashacking.net` threads (`#3622`, `#155749`).

---

## 1. Verified HTTP / PHP Endpoints

### Game Server (`https://fb.ninjaclans.zynga.com`)
| Method | Path & Parameters | Notes |
|---|---|---|
| `POST` | `/flashservices/gateway.php` | Primary AMF0/AMF3 RPC gateway (`Content-Type: application/x-amf`). |
| `POST` | `/record_stats.php` | Telemetry / action stats reporting. |
| `GET` | `/leaderboard.php?action=fetch&zySig=...` | Trophy / clan / friend leaderboard fetch. |
| `GET` | `/citygrid.php?zyAuthHash=...&action=...` | Village / city grid endpoint (inherited from *CityVille*). |
| `GET` | `/battlelog.php?action=getBattleLogs&zySig=...` | Defense & attack battle log retrieval. |
| `GET` | `/session.json?&action=refreshSig&zySnid=1&...` | Session signature refresh. |
| `POST` | `/splunkErrorLog.php` | Client error / crash reporting to Splunk. |

### Facebook Canvas Entrypoints (`https://apps.facebook.com/ninjakingdom/`)
Observed in Wayback CDX (`200` captures):
- `/flash.php` - Flash client container/loader page
- `/preauth.php` - Facebook OAuth / pre-authentication flow
- `/reward.php?action=app_notif&sendkey=...&fb_ref=upgrade_complete` - Notification & reward deep links
- Alternate staging/demo canvas: `apps.facebook.com/ninjakingdom-demo/`

---

## 2. AMF Request Envelope (`POST /flashservices/gateway.php`)

Observed in Charles Proxy Breakpoints (`SVfgN7odcPk` @ 2:18–3:15 & `xb4wqG-0jkw` @ 2:22–2:49):

```json
{
  "Target": "EngineService.dispatchBatch",
  "Response": "/9",
  "Content": [
    {
      "zyAuthHash": "90370ca22a5b4f8f881aaed0a2a8d048",
      "zySig": "ffc1201767ffa0c8500e9b78f2f11deef28e...",
      "zySnid": 1,
      "flashRevision": "7001153"
    },
    [
      {
        "stamp": 1390313813588,
        "transaction": {},
        "sequence": 11,
        "functionName": "RaidService.st...",
        "params": []
      }
    ]
  ]
}
```

### Observed PvE Battle Result Payload Fields
Captured inside `EngineService.dispatchBatch` battle completion packets (`xb4wqG-0jkw` @ 2:43–2:49 & `SVfgN7odcPk` @ 2:39, 4:43, 6:30):

```text
battleType: "pve"
world: "pvev2_world1"
level: "pvev2_w01_01" / "pvev2_w01_02"
starsEarned: <int>
percentDamage: <int>
palaceDestroyed: <bool>
jadeMineDestroyed: <bool>
treasureEarned: <object/int>
removeDefenderToriiGate: <bool>
replayIndexing: <int> (e.g. 11744947)
replayActions: <Array>
keyframedReplayActions: <Array>
randomSeeds: <Array>
deactivatedTraps: <Array>
trappedUnits: <Array>
buildingsResourced: <Array/Object>
buildingsDamaged: <Array/Object>
resourcesStolen: {
  gold: <int>,
  goldStolenStorageOverflow: <int>,
  food: <int>,                 // internal name for Sushi!
  foodStolenStorageOverflow: <int>,
  goldStolenUncollected: <int>,
  foodStolenUncollected: <int>
}
```

*(Note: Internally, Sushi was named **`food`** in the server payload, and a building ID `ship_0` was confirmed via Zynga forum crash reports.)*

---

## 3. Client SWF Internals (Recovered Forensics)

### Built-in Developer Debug Console
- Source: `flashacking.net` thread `#3622` (`dojo mojo by z***a`, posted July 28, 2013 by `cpw`).
- Finding: Pressing **`Shift + `` ` ``** (backtick) inside the Flash client opens an embedded debug console.
- Compilation note: Older Sothink SWF Decompiler builds failed to decompile the July 2013 SWF (`=eko=`, Aug 9, 2013), indicating newer SWF compression / AVM2 bytecode features (likely LZMA SWF v15+ handled by JPEXS / RABCDAsm / AS3 Sorcerer).

### Raw ActionScript 3 ABC Bytecode AOB Snippet
- Source: `flashacking.net` thread `#155749` (`ninja-kingdom-hacks`, posted Dec 29, 2013 by admin `DaSpamer` - unlimited troop deploy patch).
- **Original 39-byte AVM2 ABC sequence inside `Game.*.swf`:**
  ```hex
  60 87 1d 66 be 1f d1 66 a1 1f 62 08 24 01 a1 61 96 1f 60 87 1d 2c e6 2a 60 87 1d 2c e6 2a 66 a1 1f 24 01 a1 61 a1 1f
  ```
- **Patch replacement:** `02` × 39 (`nop` × 39)
- **Quick AVM2 opcode decode of the snippet:**
  - `60 87 1d` (`findpropstrict` multiname) → `66 be 1f` (`getproperty`) → `d1` (`getlocal_1`) → `66 a1 1f` (`getproperty`) → `62 08` (`getlocal 8`) → `24 01` (`pushbyte 1`) → `a1` (`subtract`) → `61 96 1f` (`setproperty`) ... `24 01 a1 61 a1 1f` (decrementing remaining troop count by `1` and storing it back!).
- **Preservation utility:** This 39-byte fingerprint can be used as a binary signature if inspecting unknown/unnamed `.swf` files recovered from old Flash caches!
