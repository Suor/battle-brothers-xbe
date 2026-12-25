// The town watchman's scouting: a saved flag, on top of the game's own vision multipliers
::XBE.mh.hook("scripts/entity/world/player_party", function (q) {
    q.getVisionRadius = @(__original) function () {
        local radius = __original();
        return ::World.Flags.get("XBE_WatchmanScouting") ? radius * 1.1 : radius;
    }
});
