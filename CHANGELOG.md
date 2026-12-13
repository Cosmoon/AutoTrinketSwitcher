# Changelog

All notable changes to AutoTrinketSwitcher are documented here.

## 2.4.7 - 2026-12-13
- Added keybinds for the trinket slots. Set them under Options > Keybinds (click the button, then press a key; right-click clears), or under AddOns > AutoTrinketSwitcher in the game's Key Bindings menu.
- The keybind is shown in the top-right corner of each slot, shortened like action-bar hotkeys (for example `SM4` for Shift + Mouse Button 4). Turn it off with "Show keybinds on slots", and pick its colour with "Keybind colour" next to it.
- Added a What's new window that appears once per account after an update. Tick "Don't show this after future updates" to stop it, or toggle "Show what's new after updates" in Options. Open it any time with `/ats whatsnew` or the What's new button at the top right of Options; `/ats resetwhatsnew` makes it appear again on the next login.
- The options window now uses the game's own Options window frame and follows the look of the game's addon settings: section titles between lines instead of boxes, a header with logo, version and author, a Close button, and the game's own settings sliders with arrow buttons on both ends and a value box you can type into.
- General settings are split into General, Display, Tooltips and Mount speed sections in three columns. The Mount speed section only appears when you have mount-speed gear.
- With DarkMode installed, the options window frame now takes the colour DarkMode uses for the game's windows, so it matches them instead of staying gold.
- With ClassicFrames installed, the options window gets the same classic frame as the game's Options window.
- Fixed the options not showing changes made with minimap shortcuts: Alt + click (mount-speed trinkets) and Shift + click (lock windows) now update their checkboxes.

## 2.4.6 - 2026-12-13
- Fixed `Auras cannot be accessed when secret while tainted by 'AutoTrinketSwitcher'` errors on current clients, for example when hovering over the minimap icon. They happened most often with nameplates turned on or in combat.
- Buff checks for Gift of Galloping, trinket use effects and special trinkets such as Serpent-Coil Braid now skip auras the game keeps hidden from addons, and use the last known state until the buff can be read again.

## 2.4.5 - 2026-12-12
- Fixed clicking a colour swatch in the options not opening the colour picker on current clients. The addon now uses the new colour picker API when it's available, and the picker opens above the options window.

## 2.4.4 - 2026-12-12
- Restored the libraries, modules, sounds and support files that were missing from the 2.4.3 package. 2.4.3 failed to load with errors such as `attempt to index global 'AutoTrinketSwitcherCompatibility'`; 2.4.4 includes every 2.4.3 change and loads normally again.
- New addon logo.

## 2.4.3 - 2026-12-12
- Fixed trinket slots getting stuck with a red border and no auto switching after mounting. A pending mount-speed restore no longer waits for an exact item link (links change when you level), drops itself when the saved item is no longer in your bags, and gives up after a few failed tries.
- Switching after combat works again on affected slots, since it was blocked by the same stuck restore.
- Added `/ats resetmount` to clear any pending mount-speed restore by hand.

## 2.4.2 - 2026-12-04
- Fixed normal trinket queues staying paused while mounted after turning off mount-speed trinket switching.
- Limited a pending trinket restore to its own slot so other gear restores no longer hold up trinket queues.
- Added a brief delay before retrying mount trinket equips such as Carrot on a Stick.

## 2.4.1 - 2026-11-27
- Forever detects additional speed gear from English tooltips and checks zone restrictions before equipping it.
- The mount-speed manager can equip up to two speed rings and checks bag gear for binding and wearability before swapping.
- The two-handed weapon option appears when the addon detects eligible weapons and defaults to off.
- A one-time chat reminder appears when Gift of Galloping is in your bags and its buff is inactive.

## 2.4.0 - 2026-11-27
- Expanded Forever’s mount-speed manager to stack Carrot on a Stick with The Desert Rose in desert zones and detect Riding Skill gloves and Mithril Spurs boots.
- Added zone-aware switching for Wintersaber Hide Lined Gloves, Agamaggan’s Clutch, and the Blessing of Kalimdor and Rider of the Plaguelands two-piece bonuses.
- Added an opt-in setting for two-handed zone-speed weapons. The manager restores your original gear as you change zones or dismount.
- The minimap tooltip shows Gift of Galloping when it’s active or in your bags. Use the consumable manually.

## 2.3.2 - 2026-10-25
- Fixed manual-mode trinket selection: left-click equips slot 13 and right-click equips slot 14 when the selected slot is in manual mode, even while auto switching is enabled. The selected trinket is remembered as the manual preference.

## 2.3.1 - 2026-10-25
- Minimap Ctrl, Shift and Alt shortcuts now work with either left-click or right-click.

## 2.3.0 - 2026-10-24
- AutoTrinketSwitcher now supports Classic, TBC, MoP, Retail and Forever.
- Added Retail Masterwork Riding Crop and Forever The Desert Rose.
- Hide irrelevant mount controls and special-item modes; preserve stored choices.
- Mana Surge switching now holds Serpent-Coil Braid through the buff, yields until Mana Emerald is ready, and uses a 120-second fallback when the gem cooldown is unavailable. Permanent auras no longer hold the braid.
- Serpent-Coil Braid now uses the reference modes: off, Mana Emerald display only, or Mana Surge hold with Mana Emerald rotation. Existing combined modes migrate to automatic rotation.

## 2.2.4 - 2026-10-11
- Macro button ready glow for action-bar macros using trinket slots 13 or 14.
- Audio alerts when an equipped trinket becomes ready.

## 2.2.2 - 2026-06-26
- Debounced all talent-change events and deferred profile switching while talent points remain unspent, preventing repeated "Switched trinket queues to current talents" spam during respec/relearn flows.

## 2.2.1 - 2026-06-25
- Added Warrior-only Solarian's Sapphire support. It can show Battle Shout's remaining duration and optionally use that duration as the rotation cooldown.

## 2.2.0 - 2026-06-24
- Added class/special trinket handling in `Modules\SpecialTrinkets.lua`.
- Added Serpent-Coil Braid support with three options: off, show mana gem cooldown only, or use the mana gem cooldown for rotation switching.
- Added a dynamic Special trinkets options list that shows detected supported trinkets with per-trinket dropdowns.
- Reorganized addon files into the `Modules\` folder and updated the addon load order.
- Improved cooldown handling so special trinkets can provide separate display and rotation cooldown logic.
- Improved mount-speed gear restore when a slot was originally empty.
- Hardened trinket menu and queue scans against missing bag APIs or partial saved queue data.
- Cleaned up README documentation for the new module layout and special-trinket behavior.

## 2.1.1 - 2026-06-13
- Added Skybreaker Whip

## 2.1.0 - 2026-06-13
- Added mount-speed gear management: ATS can equip Carrot on a Stick, Riding Crop, Riding Skill gloves, and Mithril Spurs boots from bags while mounted.
- Restores the previously equipped trinkets, gloves, and boots immediately on dismount when the mount-speed manager is enabled. Much faster switching back to default gear. Works when dismounting using ability's.
- Added a General settings toggle for the mount-speed manager; it defaults on, and disabling it restores the previous mounted auto-switch suppression.
- Mount-speed trinket swaps now ignore Manual Mode; use Alt + Right-Click on the minimap button to disable only Carrot/Riding Crop swaps while keeping normal auto-switching active.
- Added Alt + Right-Click on the minimap button to toggle only mount-speed trinket swapping; when disabled, an S badge appears on the trinket buttons.
- Added a configurable colour for the S badge.

## 2.0.3 - 2026-02-15
- Fixed manual-slot recovery after mount mode: if another addon equips a speed trinket while mounted, ATS now restores the saved manual trinket on dismount.
- Added a short delayed re-check after dismount to handle addon swap race conditions more reliably.
- Manual restore now skips equip attempts during combat lockdown.
- Auto swapping now pauses while the player is busy (casting/channeling/targeting), preventing repeated failed equip attempts and warning spam while crafting.

## 2.0.2 - 2026-02-07
- Fixed passive-only queue oscillation in the same slot: ATS now keeps the highest-priority ready trinket equipped instead of bouncing between passive entries.

## 2.0.1 - 2026-02-06
- Fixed talent-profile keying so dual-spec switches no longer jump to empty queues or appear to "delete" saved rotations.
- Added safer active spec-group detection across Classic/BCC API variants to keep primary/secondary profiles separated correctly.
- Added profile recovery fallback: when a newly selected profile is empty, ATS now reuses existing non-empty queues (sibling spec or previous active profile).

## 2.0.0 - 2026-01-15
- Updated for Burning Crusade client compatibility (Interface 20505 + cooldown API normalization).
- Fixed trinket button clicks to respect ActionButtonUseKeyDown.
- Improved cooldown tracking to prevent swap oscillation and missing overlays.
- Simplified tooltip option to a single "Show tooltips" checkbox (removed right-click mode).
- Menu settings sliders now render a visible track in the options UI.

## 1.9.1 - 2025-12-30
- Added two queue-set buttons to swap between two saved trinket rotations per talent profile. So if you change gear set you also can quickly change trinket rotation.
- Prevent auto swapping or manual restore attempts while the player is dead or a ghost.

## 1.5 - 2025-09-20
- Minimap button now uses LibDBIcon/LibDataBroker so it can be dragged and remembers its position.
- Falls back to the built-in minimap button if the libraries are missing.

## 1.4 - 2025-09-19
- Added a ready glow that reuses the mounted border whenever an equipped on-use trinket comes off cooldown.
- Added a "Trinket ready glow" toggle and color picker so the effect can be customized or disabled.
- Mount override persistence fixes: the red mounted indicator now survives login/reload and reactivates while mounted.
- Trinket menus now align with the top of the buttons when placed near the top half of the screen and with the bottom when placed near the bottom.
- General polish and small bug fixes around tooltip/menu refresh and cooldown handling while mounted.

## 1.3 - 2025-09-16
- Added talent-based profiles: separate trinket queues per talent build and automatic profile switching on talent change.
- Added menu sorting modes: Queued first (13-only -> 14-only -> both -> others), Name, Item level.
- Menu visuals: queued items now glow with slot colors; removed candidate-only highlight.
- Missing items: show grayed-out in menu; automatically prune missing from queues on login and after talent switch.
- Ctrl-click behavior: toggles only the clicked slot. Auto -> Manual equips the clicked trinket; Manual -> Auto resumes queue logic immediately.
- Global toggles unified (options + minimap): ON sets both slots to auto; OFF sets both to manual. Options checkbox reflects derived state (ON if at least one slot is auto).
- Mounted UX: red glow around both trinket buttons while mounted; per-slot manual badges now reflect only true per-slot state.
- Options layout: moved "Sort by" to second line; renamed to "Queue font size"; increased third-line spacing; Colour settings now four columns.
- Menu sizing: frame width/height adapts to wrapping like before.
- Slash commands: added `/ats clear 13`, `/ats clear 14`, `/ats clear both`; help output reformatted.
- Internal cleanup: split tooltip and talent-profile logic into `Tooltips.lua` and `Profiles.lua`.

## 1.0
- Initial release.
- Out-of-combat automatic trinket switching per-slot based on queue priority.
- Cross-slot coordination when both want the same item.
- Respect usable trinkets near ready, passive trinkets don't block swaps.
- Glow hint in combat when a swap will be possible soon.
- Mount handling: temporarily disable auto switching when mounted and restore after dismount (with settle guard).
- Trinket menu with queue management and cooldown overlays.
- Minimap button, options window, and tooltip controls (hover/right-click modes, tiny/clean tooltips, default anchor).
- Menu configuration: position, wrap at, wrap direction, queue number size.
- Colour customization for slot 13/14, glow, and manual badge.
