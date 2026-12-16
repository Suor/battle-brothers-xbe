local mod = ::XBE <- {
    ID = "mod_backgrounds_and_events"
    Name = "More Backgrounds and Events"
    Version = 1.0
    Data = {}
};
::mods_registerMod(mod.ID, mod.Version, mod.Name);
// The Reforged patch for our backgrounds is built in now
if ("Hooks" in getroottable())
    ::Hooks.getMod(mod.ID).conflictWith("mod_backgrounds_and_events_reforged_patch");

foreach (file in ::IO.enumerateFiles("hackflows/const/")) ::include(file);
foreach (file in ::IO.enumerateFiles("hackflows/hooks/")) ::include(file);
foreach (file in ::IO.enumerateFiles("hackflows/world/")) ::include(file);
::include("hackflows/outfit");
::include("hackflows/helpers");

::mods_queue(mod.ID, ">mod_background_perks, >mod_legends, >mod_sellswords", function () {
    ::include("hackflows/background_perks");
    ::logInfo("xbe: LOADED");

    ::include("hackflows/rosetta_ru");
    if ("Legends" in getroottable()) ::include("hackflows/legends");
    if ("Mod_Sellswords" in getroottable() && "setupBackground" in ::Mod_Sellswords) ::include("hackflows/ssu");

    // // Debug draft lists
    // ::mods_hookChildren("scenarios/world/starting_scenario", function (cls) {
    //     local original = "onUpdateDraftList" in cls ? cls.onUpdateDraftList : null;
    //     cls.onUpdateDraftList <- function (_list) {
    //         if (original) original(_list);
    //         _list.sort(@(a, b) a <=> b);
    //         ::std.Debug.log("drafts", _list);
    //     }
    // })

    // Show enemies immediately after game load.
    // Contributed by Darxo, refined by Enduriel.
    ::mods_hookExactClass("states/world_state", function (cls) {
        local onShow = cls.onShow;
        cls.onShow = function() {
            onShow();
            ::World.setPlayerPos(this.getPlayer().getPos())
            ::World.setPlayerVisionRadius(this.getPlayer().getVisionRadius())
        }
    })
})

::mods_queue(mod.ID, ">mod_msu", function () {
     if (!("MSU" in getroottable())) return;
    ::include("hackflows/hack_msu");
    ::HackMSU.setup(mod, {
        nexus = "https://www.nexusmods.com/battlebrothers/mods/769"
        github = "https://github.com/Suor/battle-brothers-xbe"
        tagPrefix = ""
    })
});
