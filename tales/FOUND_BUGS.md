# More Backgrounds and Events — scenario test findings

Checked 2026-11-29 on the working tree (HEAD b903664, after 0.8).

## XBE-1. Speech markers left open in 4 event screens — low, fixed

- Test: `core::XBE-1: XBE events pair their speech markers`.
- A `%SPEECH_ON%` follows another with no `%SPEECH_OFF%` between, or the text ends inside a speech, so the narration
  after it shows as the speaker's words:
  - `hangman_vs_criminal_event.nut` screen B: "...about the local lords.%SPEECH_ON%The laughter and mirth stops...";
  - `gardener_provides_mysterious_herbs_event.nut` A: "%SPEECH_ON%His gaze shifts...";
  - `surgeon_cures_temporary_injury_event.nut` A: "%SPEECH_ON%You return to your other duties...";
  - `dissenter_challenges_player_event.nut` A: the speech before "You take a seat." is never closed.
- `hackflows/rosetta_ru.nut` copies the markers, so the Russian texts have the same.
- Fix: `%SPEECH_OFF%` in those places, in the English and the Russian alike.

## XBE-2. Fletcher's quiver events create a script that doesn't exist — high, fixed

- Tests: `drive::XBE-2: event: fletcher_upgrades_large_quiver_of_arrows`, `…_of_bolts` (vanilla and Legends).
- `fletcher_upgrades_large_quiver_of_arrows_event.nut:45` and `…_of_bolts_event.nut:45` do
  `this.new("scripts/items/ammo/huge_quiver_of_arrows")`; the quivers live under `scripts/items/ammo/hackflows/`.
  `new` gives null, the screen's start throws `the index 'getIcon' does not exist` and the event never ends.
- Broken since `cacb645` moved the quivers; every XBE release has it.
- Fix: `scripts/items/ammo/hackflows/huge_quiver_of_…`.

## XBE-3. The town watchman's scouting event breaks the world map — high, fixed

- Tests: `drive::XBE-3: event: town_watchman_improves_scouting`, `…the watchman's scouting widens the company's vision
  only, kept in a save` (vanilla, Reforged, Legends).
- `town_watchman_improves_scouting_event.nut:42` replaces `::Const.World.TerrainTypeVisionRadiusMult` with a
  17-entry array; vanilla has 19 terrain types, Legends 21. Any lookup of a higher type throws: loading a campaign
  after it dies in `entity_manager.buildRoadAmbushSpots` (`the index '18' does not exist`, then "Corrupt data
  before FoW"); `getVisionRadius` indexes the array by the tile's type too (vanilla `entity/world/player_party.nut:85`). The change is a global, not saved:
  it is lost on reload and carries over into the next campaign of the session.
- Fix: the event sets the `XBE_WatchmanScouting` world flag, saved with the campaign; a `player_party.getVisionRadius`
  hook multiplies by 1.1 while it is set. Only the company's vision grows, and the terrain table is left alone. The bonus
  multiplies with the game's own factors: `VisionRadiusMult` (the lookout sets 1.25,
  vanilla `retinue/followers/lookout_follower.nut:25`), weather and night, terrain, camping (vanilla
  `entity/world/player_party.nut:85`). With the lookout that is ×1.375. Not through `VisionRadiusMult`: the lookout
  assigns it, and Legends' `setFollower` reruns followers without `resetToDefaults` (Legends 19.4.23
  `mod_legends/hooks/retinue/retinue_manager.nut:45-53`), so a lookout hired after the event would wipe a bonus kept there.

## XBE-4. Herbalist cures sickness throws picking the sick bro — medium, fixed

- Test: `drive::XBE-4: event: herbalist_cures_sickness` (vanilla and Legends).
- `herbalist_cures_sickness_event.nut:94`: `this.candidates_SickBro.len()`, a field that doesn't exist; the local is
  `candidates_sickbro`. Every score update with a herbalist and a sick bro throws, so the event never fires.
- Fix: `candidates_sickbro.len()`.

## XBE-5. The huge quivers skip the parent create — high, fixed

- Tests: `drive::XBE-5: item: ammo/hackflows/huge_quiver_of_arrows`, `…_of_bolts` (vanilla, Reforged, Legends).
- `scripts/items/ammo/hackflows/huge_quiver_of_arrows.nut:3` and `…_of_bolts.nut:3` don't call
  `this.ammo.create()`, so `item.create` never makes `m.Flags` (vanilla `items/item.nut:606`). Everywhere, saving with
  one in the stash or on a bro throws in `item.onSerialize` (vanilla `items/item.nut:711`, `this.m.Flags.onSerialize`):
  `the index 'onSerialize' does not exist`. Under Legends equipping one throws as well: its `item.onEquip`
  (Legends 19.4.23 `mod_legends/hooks/items/item.nut:227`) calls `isRuned()` (:234, :317), which reads
  `getRuneVariant()` = `this.getFlags().getAsInt(…)` (:297-298): `the index 'getAsInt' does not exist`.
  Never seen in play only because XBE-2 kept the quivers from being made.
- Camps and Artifacts has the same in its Endless Quiver of Arrows, Endless Quiver of Bolts and Endless Powder Bag
  (`camps_and_artifacts/scripts/items/ammo/artifact_quiver_of_arrows.nut`, `…_of_bolts.nut`, `artifact_powder_bag.nut`):
  saving throws in vanilla and Legends, equipping throws under Legends (probe, both envs). The imbued ammo goes through
  `artifact_ammo.create()` and is fine.
- Fix: `this.ammo.create();` first in both `create()`.

## XBE-6. Legends' own settlement types get no XBE drafts — medium under Legends, fixed

- Test: `drive[legends]::XBE-6: hiring: XBE drafts in every settlement's list`.
- `hackflows/world/settlements.nut:571` extends `m.DraftList` of the vanilla settlement classes named in
  `::XBE.Data.SettlementDrafts`. Legends' world has `legends_fishing_village`, `legends_lumber_village`,
  `legends_mining_village`, `legends_mountains_fort`, `legends_steppe_village`, `legends_tundra_fort` (seed
  `bbtest-xbe`), which draft from `m.DraftLists[size]` (Legends 19.4.23 zip: `scripts/entity/world/settlements/legends_village.nut:143`,
  `legends_fort.nut:141`). XBE recruits there come only from buildings and attached locations.
- Fix: each size's `m.DraftLists[i]` gets XBE's list of the vanilla twin of that size (`legends_mining_village` of
  size 3 takes `medium_mining_village`'s: vanilla has no large one).

## XBE-7. XBE background tooltips hide Legends' lines — low under Legends, fixed

- Test: `guard[legends]::XBE-7: XBE background tooltips`.
- 34 XBE backgrounds overrode `getTooltip()` with title and description only. Legends adds the attribute ranges and
  "a perk point every N levels" to `character_background.getTooltip` (Legends 19.4.23 zip:
  `mod_legends/hooks/skills/backgrounds/character_background.nut:624-648`), which the override shadowed.
- Fix: the 28 overrides repeating the base are gone; falconer, herbalist, folk hero, lancer, master archer and the
  paladin commander start from `this.character_background.getTooltip()`. Vanilla and Reforged tooltips are the same
  (`guard[vanilla]::`, `guard[reforged]::guard: XBE background tooltips`).

## XBE-8. XBE origins' roster and stash limits don't apply under Legends — medium under Legends, fixed

- Tests: `guard[legends]::XBE-8: origin paladin_commander`, `…treasure_hunters`.
- Legends sizes the roster by the origin's tiers (Legends 19.4.23 zip: `mod_legends/hooks/states/world/asset_manager.nut`
  `getBrothersMax`/`getBrothersMaxInCombat`) and ignores `World.Assets.m.BrothersMax` set in `onInit`
  (`paladin_commander_scenario.nut:140`, `treasure_hunters_scenario.nut:219` before the fix): Champion of Fate got
  6 bros, not 25/16; Treasure Hunters could grow to 25, not 12. Legends recomputes the stash from
  `origin.getStashModifier()`, so Champion of Fate's `resize(capacity - 9)` (`paladin_commander_scenario.nut:60`)
  was lost: 53 slots, not 44.
- Fix: `::XBE.setRosterSize` and `::XBE.shrinkStash` (`hackflows/helpers.nut`): under Legends `RosterTierMax`/
  `RosterTierMaxCombat`, the roster growing to them with reputation as Legends' lone wolf does, and the paladin's
  `StashModifier -= 9`; vanilla's fields otherwise. Treasure Hunters get the reputation tiers of a 100-reputation
  origin, as Legends' manhunters do: the roster first grows at 250, not 500. All four call `this.starting_scenario.onInit()`.
- Not ours: Legends' `getRosterTierCombat` tests `== null` the wrong way round, so an origin leaving
  `RosterTierMaxCombat` null gets `::Math.min(tierMax, null)` (Legends 19.4.23 zip:
  `mod_legends/hooks/scenarios/world/starting_scenario.nut:89`). The game's native reads that null as garbage and
  returns the other argument (`min(9, null) == 9`), so in play the limit is right: 6 in combat for vanilla's early
  access. The engine reads null as 0 and gives 1 bro in combat: an engine divergence, not a bug of the game. Champion of
  Fate and Treasure Hunters set `RosterTierMaxCombat` (`::XBE.setRosterSize`), so they don't depend on either reading;
  Fearsome Foursome and Random Four leave it null, as vanilla's early access does, and do depend on it.

## XBE-9. XBE backgrounds have no Legends background types or camp modifiers — medium under Legends, fixed

- Tests: `legends::XBE-9: XBE backgrounds' Legends types and camp modifiers`, `…an XBE carpenter repairs faster in
  camp`, `legends::guard: XBE backgrounds' Legends BackgroundType and Modifiers, whole`.
- Legends turns the vanilla `Is*` flags into `m.BackgroundType` inside the base `create` (Legends 19.4.23 zip:
  `mod_legends/hooks/skills/backgrounds/character_background.nut:96-116`), before an XBE `create` sets them, so
  every XBE background had `BackgroundType.None`: Legends' checks of `isBackgroundType(Combat/Lowborn/…)` missed them.
  `m.Modifiers` stayed at level 0, so XBE bros added nothing to camp tents, stash, ammo or barter.
- Fix: under Legends an XBE background's `create` calls its `setupLegends()`, which assigns `m.BackgroundType` whole,
  its `Is*` flags' types included, and sets `m.Modifiers` levels, as Legends' own backgrounds do in their `create`.
  Berserker, fletcher, herbalist and master archer get only their flags' types, blacksmith nothing (Legends has its
  own, to be hidden).

## XBE-10. XBE bros start in vanilla armor under Legends — low under Legends, fixed

- Test: `legends::XBE-10: XBE bros start in Legends layered armor`.
- `onAddEquipment` and the origins made armor and helmets with `::new("scripts/items/armor/…")`: under Legends
  these are the unlayered vanilla items, while Legends' own backgrounds go through `pickArmor`/`pickHelmet` (Legends 19.4.23 zip:
  `mod_legends/!config/outfit/~finalize_outfits.nut:68`, `:151`).
- Fix: `::XBE.armor(id)`/`::XBE.helmet(id)` (`hackflows/outfit.nut`): Legends' pickers under Legends, `::new`
  otherwise. Vanilla and Reforged roll the same items as before (`guard: XBE backgrounds' start equipment`). The
  leper's hood keeps `::new`: it sets a vanilla variant.

## XBE-11. The con artist's event was never written — low, fixed

- Test: `drive::XBE-11: event: con_artist_scams_townsfolk` (vanilla, Reforged, Legends).
- `con_artist_scams_townsfolk_event.nut` was a stub from the original mod (EBM 0.21's `.cnut` is template-sized):
  ID `"event."`, no text, no candidate picked, so `onPrepareVariables` would throw on a null con artist. Disabled by
  `return // Broken` in `onUpdateScore` (5777484).
- Fix: the event written: by day near an allied town, the con artist offers a shell game; 60% the company gains
  150-300 crowns, 40% he is caught (50-100 crowns paid off, minor offense with the town), or the captain declines.
  Russian in `rosetta_ru.nut`.

## XBE-12. Historian and cartographer's famed item throws when a lair faction has no lairs — medium, fixed

- Test: `drive::XBE-12: event: historian_and_cartographer_pinpoint_famed with no lairs to pinpoint`.
- Screen B picks one of six lair factions at random and takes `settlementPool[rand(0, len - 1)]`
  (`historian_and_cartographer_pinpoint_famed_event.nut:54-87` before the fix): a faction with no lairs left throws
  `the index '0' does not exist` and the event never ends. It also fetches all six factions up front, and
  `Barbarians` is null without the Warriors of the North DLC (vanilla `factions/faction_manager.nut:218`), so
  without it the event always threw.
- Fix: `getLairPools()` keeps the factions that exist and have lairs; screen B picks among them, `onUpdateScore`
  scores 0 when there are none.

## XBE-13. Under Legends the bowyer may be a Fletcher too — low under Legends, fixed

- Tests: `drive[legends]::XBE-13: …` (female and male bowyer in both quiver events and arrow recovery, hiring with
  GenderEquality on and off, a female bowyer after the setting is turned off).
- With GenderEquality not "Disabled", Legends' bowyer becomes a female "Fletcher" (Legends 19.4.23
  `mod_legends/hooks/skills/backgrounds/bowyer_background.nut:85-100`): recruits showed two Fletchers, and hers missed
  the quiver events.
- Fix (`hackflows/legends.nut`): with the setting on, `player.setStartValuesEx` drops XBE's fletcher from the draft
  list unless it is the only one; `::XBE.isBackground(bro, "fletcher")` also takes a bowyer of the Female type, decided
  by the bro, so she keeps her events after the setting is turned off. Arrow recovery already took any bowyer and keeps
  its +15 for XBE's fletcher only.

## XBE-14. The carpenter's cart event never fires with Blazing Deserts — medium, fixed

- Test: `drive::XBE-14, XBE-15: event: carpenter_upgrades_cart` (vanilla, Reforged, Legends).
- `carpenter_upgrades_cart_event.nut:54` (before the fix) scores only once `ambition.cart` is done. With Blazing
  Deserts that ambition never comes up (vanilla `ambitions/ambitions/cart_ambition.nut:18`), the cart is bought at the campfire instead
  (`retinue/retinue_manager.nut:161`); Legends turns the ambition off altogether (Legends 19.4.23
  `mod_legends/hooks/ambitions/ambitions/cart_ambition.nut`). So the event fired only for players without the DLC.
- Fix: vanilla's own test of a cart (`events/events/caravan_hand_cart_event.nut:52`): the ambition done or a campfire
  upgrade bought.

## XBE-15. Under Legends the carpenter's cart slots vanish — medium under Legends, fixed

- Test: `drive[legends]::XBE-14, XBE-15: event: carpenter_upgrades_cart`: 18 more slots after the event, 0 after a load.
- `carpenter_upgrades_cart_event.nut:29` resized the stash by 18. Legends recounts the stash from its parts on a load, a
  hire and other occasions (Legends 19.4.23 zip: `mod_legends/config/player_stash.nut` `getSize`, resized by
  `mod_legends/hooks/entity/world/player_party.nut:424`, on hiring from `…/entity/tactical/player.nut:540`), so a resize
  outside them is lost. Its own caravan hand
  event keeps its slots in a world flag that `getSize` adds (`mod_legends/hooks/events/events/caravan_hand_cart_event.nut`).
- Fix: `::XBE.addStash` (`hackflows/helpers.nut`): under Legends the slots go into the `XBE_Stash` world flag, which
  `hackflows/legends.nut` adds to Legends' `getSize`; vanilla's resize otherwise.

## XBE-16. The tailor's masterwork armor event never fires with Beasts & Exploration — low, fixed

- Test: `drive::XBE-16: event: tailor_crafts_masterwork_armor` (vanilla, Reforged, Legends).
- `tailor_crafts_masterwork_armor_event.nut:113` (before the fix) scored 0 with `Const.DLC.Unhold`, leaving the pelts to
  the DLC's taxidermist blueprints (vanilla `crafting/blueprints/direwolf_pelt_upgrade_blueprint.nut`). The event only
  offers a trade one may decline, so it needn't yield to them.
- Fix: the DLC check removed.

## XBE-17. Under Legends XBE's druid isn't a druid to Legends — low under Legends, fixed

- Tests: `guard[legends]::XBE-17: XBE druid's id`, `drive[legends]::XBE-17: Legends' event by an XBE druid: legends.adopt_warbear`;
  vanilla and Reforged keep `background.hackflows_druid` (`guard: XBE druid's id`).
- Legends tells a druid by `background.legend_druid` in its events (adopt a warbear, a houndmaster tames a wolf), camp
  (gathering, hunting), skills (bear bite, unarmed lunge), the alchemist follower and the druid and beast hunter
  origins (Legends 19.4.23, 12 files): ours, `background.hackflows_druid`, got none of it.
- Fix (`hackflows/legends.nut`): under Legends our druid takes Legends' id, as Proper Druid takes ours; Starting Perks
  by Background's chances follow it. No XBE code reads the druid's id. Legends' own druid isn't drafted in towns (only
  its camp encounter and origins add it), so both may serve together; that camp encounter doesn't come while either is
  in the company.

## XBE-18. The locksmith's vault event never fires, and would throw if it did — medium, fixed

- Test: `drive::XBE-18: event: locksmith_unlocks_vault` (vanilla, Reforged, Legends): a bandit lair stormed through
  the world map (`t.battle({location = ...})`), then the event.
- `locksmith_unlocks_vault_event.nut:141` (before the fix) compared `LastLocationDestroyedFaction`, the destroyed
  location's faction id (vanilla `entity/world/entity_manager.nut:356`), with `::Const.Faction.Bandits` (6). The bandits'
  faction is made during world generation and gets a later id (22 on seed `bbtest-xbe`), so the event scored 0 after
  every stormed bandit camp.
- `onPrepareVariables` (:188) read `this.m.locksmith`, the field is `Locksmith`: `the index 'locksmith' does not exist` and the
  event never ends.
- Fix: the destroyed location's faction is looked up and its type compared with `::Const.FactionType.Bandits`;
  `this.m.Locksmith`.

## XBE-19. Treasure Hunters' descriptions repeat each hunter's title — low, fixed

- Test: `origins::XBE-19: origin treasure_hunters: start` (vanilla, Reforged, Legends).
- `treasure_hunters_scenario.nut:141-145` (before the fix) built the descriptions with `getName()` after `setTitle()`:
  "Erland the Brain became known as the Brain", "since the brain needs precious blood in order to flow, Wiedekind the
  Heart became the heart".
- Fix: `%name%`, which `buildDescription` fills with the name alone, as vanilla origins do
  (`scenarios/world/beast_hunters_scenario.nut:43`).

## XBE-20. Under Legends XBE backgrounds get Legends' default perk tree — medium under Legends, fixed

- Tests: `legends::XBE-20: XBE backgrounds' Legends perk trees`, `…XBE bros level up, pick perks of their trees and keep
  them through save and load`.
- Legends builds a bro's tree from `m.PerkTreeDynamic`, or from `m.PerkTreeDynamicBase` when that is null (Legends
  19.4.23 zip: `mod_legends/hooks/skills/backgrounds/character_background.nut:1334`), then fills each category up to
  `m.PerkTreeDynamicMins` (`:49`: 8 weapon, 2 defense, 7 trait trees) at random. XBE backgrounds set none, so every
  XBE bro got the base Sword, Spear, Mace, Medium Armor, Fit, Fast and Agile (`:73`) plus random trees: a surgeon
  without Healer, a crossbowman without Crossbow; class and profession trees only by Legends' small chance (`:1280`).
- Fix: each of the 32 XBE backgrounds Legends doesn't replace sets a hand-made `m.PerkTreeDynamic` in
  `setupLegends()`, next to its Reforged `createPerkTreeBlueprint()`, after the closest Legends backgrounds and its own
  Reforged tree; its Reforged collection mins carry over to `m.PerkTreeDynamicMins` (no counterpart for fighting
  styles). Legends' random fill stays.

## XBE-21. Under Legends its own surgeon doesn't get our surgeon events — low under Legends, fixed

- Tests: `drive[legends]::XBE-21: event by Legends' surgeon: surgeon_cures_temporary_injury`, `…cultist_requests_nose_removal`.
- Legends' surgeon, `background.legend_surgeon`, joins in the Holy War crisis (Legends 19.4.23 zip:
  `mod_legends/hooks/events/events/dlc6/crisis/holywar_crucified_1_event.nut`). Both XBE surgeon events pick the surgeon
  through `::XBE.isBackground(bro, "surgeon")`, which knew only `background.hackflows_surgeon`: with his surgeon alone
  the events scored 0.
- Fix (`hackflows/legends.nut`): his id joins the surgeon's in `::XBE.BackgroundIds`. Ours stays hired, Legends' isn't
  drafted in towns.

## XBE-22. Under Legends the famed item may be a helmet with no script — low under Legends, fixed

- Tests: `drive::XBE-22: event: historian_and_cartographer_pinpoint_famed gives Legends' layered named helmets` and
  `…named armor` (vanilla, Reforged, Legends): the first of `::Const.Items.NamedHelmets` / `NamedArmors` rolled, under
  Legends its stag helmet / sellswords armor: the latter has a vanilla script, but Legends builds it from layers
  (`mod_legends/!config/outfit/armors_named.nut:383`).
- Legends adds `helmets/named/legend_helm_stag_named` and `…legend_helm_swan_named` to `::Const.Items.NamedHelmets`
  (Legends 19.4.23 zip: `mod_legends/!config/items.nut:117`), which have no scripts: they are layered helmets
  (`mod_legends/!config/outfit/helmets_named.nut:642`, `Script = ""`) that only Legends'
  `::Const.World.Common.pickHelmet` builds. Screen B makes the item with `::new("scripts/items/" + …)`
  (`historian_and_cartographer_pinpoint_famed_event.nut:103` before the fix): on one of them the engine logs
  `Failed to create new instance … Script not found` and the lair gets no item. That made `drive[legends]::XBE-12`
  flaky.
- Fix: under Legends named helmets and armor go through Legends' `pickHelmet`/`pickArmor` of
  `convNameToList(list)`, as its own lairs fill their loot (`mod_legends/hooks/entity/world/location.nut:77`):
  `::XBE.namedHelmet`, `::XBE.namedArmor` in `hackflows/outfit.nut`.

## XBE-23. The fletcher's arrows and the locksmith's vault after a battle almost never come — medium, fixed

- Tests: `drive::XBE-23: event: fletcher_recovers_arrows`, `drive::XBE-18, XBE-23: event: locksmith_unlocks_vault`
  (vanilla, Reforged, Legends): scored 10 s after the battle.
- Both scored only within 6 s of the battle (`fletcher_recovers_arrows_event.nut:54`,
  `locksmith_unlocks_vault_event.nut:147` before the fix), while the event manager skips events under 500 for the first
  5 s after one (vanilla `events/event_manager.nut:308`) and checks every 2 game hours: a 1 s window.
- Fix: 20 s and a score of 50 a bro, as vanilla's `optimist_lost_battle_event.nut:75,103`.

## XBE-24. Under Legends the masterwork armors and the leper's hood aren't layered — low under Legends, fixed

- Tests: `drive::XBE-24: event: blacksmith_crafts_masterwork_armor`, `drive::XBE-16, XBE-24: event:
  tailor_crafts_masterwork_armor`, `guard::XBE-24: XBE leper's hood` (vanilla, Reforged, Legends).
- `blacksmith_crafts_masterwork_armor_event.nut:68`, `tailor_crafts_masterwork_armor_event.nut:88` and
  `leper_background.nut:103` (before the fix) made vanilla's items with `::new`, which Legends doesn't layer.
- Fix: `::XBE.masterwork` builds the armor with Legends' `pickArmor` and puts the maker's name and the fatigue on its
  priciest named layer, as Legends' own `legend_blacksmith_craft_armor.nut:89-92` does: only named parts keep them in a
  save. Under Legends the hood is its patched hood of variant 1, the look of vanilla's hood of 38.

## XBE-25. The cartographer's event throws once every lair of the kind it rolled is known — medium, fixed

- Test: `drive::XBE-25: event: cartographer_discovers_location with one lair or none left unknown` (vanilla, Reforged,
  Legends).
- Screens B–D (`cartographer_discovers_location_event.nut` before the fix) picked
  `undiscoveredDestinations[Math.rand(0, len - 1)]` with no check for an empty list: `the index '0' does not exist`
  and the event never ends. With a 5-day cooldown the known lairs pile up; a faction missing without its DLC threw too.
- Fix: the event scores only with lairs left unknown and rolls among the screens that have some.

## XBE-26. The blacksmith's masterwork loses its description on a load — low, fixed

- Test: `drive::XBE-24, XBE-26: event: blacksmith_crafts_masterwork_armor` (vanilla, Reforged, Legends): saved and
  loaded before the check.
- The event set `m.Description`, which no item writes to a save (vanilla `items/item.nut:704`): after a load the
  armor tells of plain golden scale armor.
- Fix: `::XBE.describe` keeps the text in the item's flags, which a save keeps, and a hook on `onDeserialize` puts it
  back. Under Legends it goes to the named layer, with the name, also as the line it adds to the whole armor's tooltip.

## XBE-27. Under Legends the paladin's chestplate and helm aren't layered — low under Legends, fixed

- Test: `guard::XBE-27: XBE paladin's chestplate and helm` (vanilla, Reforged, Legends): numbers, effects, tooltip lines,
  after a load.
- The Paladin Commander origin equipped vanilla's scripts (`paladin_commander_scenario.nut:55-56` before the fix),
  which Legends can't take apart or upgrade.
- Fix: under Legends they are Legends' sets of a gambeson with the chestplate as its plate layer and a mail coif with
  the helm as its helm layer, to vanilla's 380/−28 and 350/−18; the layer holds vanilla's script and passes it the events; `hackflows/legends.nut` registers them for
  `::XBE.armor()`/`::XBE.helmet()`. Legends doesn't pass its layers `onMovementFinished`, which the chestplate needs:
  a hook passes it unless Legends' armor has its own.

## XBE-28. Under Legends a second Paladin Commander campaign of a session has 9 stash slots less — low under Legends, fixed

- Test: `origins::XBE-28: origin paladin_commander: a second campaign keeps its stash` (Legends 19 and 20).
- `::XBE.shrinkStash` subtracted 9 from the origin's `StashModifier`, and the game keeps one origin object for the
  session: each new campaign of it from the main menu lost 9 more slots.
- Fix: it sets the modifier to -9.

## XBE-29. With Hardened our falconer pays for releasing a falcon — low, fixed

- Test: `hooks::our falconer releases a falcon for free and sees 16 tiles, others pay` (Hardened).
- Hardened replaces `release_falcon_skill.onUse` with its own and loads after us, so both our refund
  and the 16 tiles were gone, while the falconer's tooltip promises them.
- Fix: wrap `onUse` after Hardened instead of replacing it.

## Fixed since 0.8 (fail on the 0.8 zip)

- The hangman vs criminal event threw `the index 'candidates_town_watchman' does not exist` whenever a hangman was in
  the company at night (8d4ce85).
- With MSU, `hackflows/hack_msu.nut:66` threw at load (`RegistrySystem` missing): queued after `msu`, not `mod_msu`
  (54d9174).
