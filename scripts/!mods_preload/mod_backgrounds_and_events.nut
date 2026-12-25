local mod = ::XBE <- {
    ID = "mod_backgrounds_and_events"
    Name = "More Backgrounds and Events"
    Version = "1.1.0"
    Data = {}
};
local mh = mod.mh <- ::Hooks.register(mod.ID, mod.Version, mod.Name);
// The Reforged patch for our backgrounds is built in now
mh.conflictWith("mod_backgrounds_and_events_reforged_patch");

foreach (file in ::IO.enumerateFiles("hackflows/const/")) ::include(file);
foreach (file in ::IO.enumerateFiles("hackflows/hooks/")) ::include(file);
foreach (file in ::IO.enumerateFiles("hackflows/world/")) ::include(file);
::include("hackflows/outfit");
::include("hackflows/helpers");

mh.queue(">mod_background_perks", ">mod_legends", ">mod_sellswords", function () {
    ::include("hackflows/background_perks");
    ::logInfo("xbe: LOADED");

    ::include("hackflows/rosetta_ru");
    if ("Legends" in getroottable()) ::include("hackflows/legends");
    if ("Mod_Sellswords" in getroottable() && "setupBackground" in ::Mod_Sellswords) ::include("hackflows/ssu");

    // // Debug draft lists
    // mh.hookTree("scripts/scenarios/world/starting_scenario", function (q) {
    //     q.onUpdateDraftList = @(__original) function (_list) {
    //         __original(_list);
    //         _list.sort(@(a, b) a <=> b);
    //         ::std.Debug.log("drafts", _list);
    //     }
    // })

    // Show enemies immediately after game load.
    // Contributed by Darxo, refined by Enduriel.
    mh.hook("scripts/states/world_state", function (q) {
        q.onShow = @(__original) function () {
            __original();
            ::World.setPlayerPos(this.getPlayer().getPos())
            ::World.setPlayerVisionRadius(this.getPlayer().getVisionRadius())
        }
    })
})

mh.queue(">mod_msu", function () {
    if (!("MSU" in getroottable())) return;
    mod.msu <- ::MSU.Class.Mod(mod.ID, mod.Version, mod.Name);
    local msd = ::MSU.System.Registry.ModSourceDomain;
    mod.msu.Registry.addModSource(msd.NexusMods,
        "https://www.nexusmods.com/battlebrothers/mods/769");
    mod.msu.Registry.addModSource(msd.GitHubTags, "https://github.com/Suor/battle-brothers-xbe/");
    mod.msu.Registry.setUpdateSource(msd.GitHubTags);
});
