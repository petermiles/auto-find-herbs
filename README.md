# Auto Find Herbs

A small World of Warcraft addon for herbalists. It turns **Find Herbs** tracking on for you:

- when you log in or `/reload`,
- after you come back from the dead (dying drops your tracking).

If you've deliberately switched to a different tracking, such as Find Minerals, it leaves that alone. If you want herbs on no matter what, use `/autoherbs always`.

It waits until it's safe to switch: not in combat, not casting, not looting, not dead and not on a flight. It retries every 2 seconds until it succeeds, and prints a one-time chat message when it turns tracking on.

## Commands

| Command | What it does |
|---|---|
| `/autoherbs` | Shows the status: on or off, the mode, and whether Find Herbs is currently tracking. |
| `/autoherbs always` | Keeps Find Herbs on even if you switch to another tracking. |
| `/autoherbs normal` | Only turns Find Herbs on when no other tracking is on. This is the default. |
| `/autoherbs off` / `on` | Disables or enables the addon. |

Settings are saved per character.

## Install

1. Download this repository: **Code → Download ZIP**.
2. Unzip it and rename the folder to `AutoFindHerbs`.
3. Move the folder into your addons folder, for example:
   - Windows: `World of Warcraft\_retail_\Interface\AddOns\AutoFindHerbs`
   - macOS: `/Applications/World of Warcraft/_retail_/Interface/AddOns/AutoFindHerbs`

   Use `_classic_era_`, `_anniversary_`, `_forever_` and so on for other game versions.
4. Restart the game and enable **Auto Find Herbs** in the AddOns list.

## Compatibility

The addon uses the `C_Minimap` tracking API (`GetNumTrackingTypes`, `GetTrackingInfo`, `SetTracking`) and finds Find Herbs by its spell ID, 2383. The TOC lists interface versions 120100, 16001 and 11509. If your game version shows it as out of date, tick **Load out of date AddOns**.

## License

MIT. See [LICENSE](LICENSE). This is an unofficial fan project, not affiliated with Blizzard Entertainment.
