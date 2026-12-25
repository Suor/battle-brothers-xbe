// Hardened replaces onUse, so wrap it after that
::XBE.mh.queue(">mod_hardened", function () {
    ::XBE.mh.hook("scripts/skills/actives/release_falcon_skill", function (q) {
        // TODO: fix tooltip and make true 0 AP
        q.onUse = @(__original) function (_user, _targetTile) {
            local falconer = getContainer().hasSkill("background.hackflows_falconer");
            if (falconer) Tactical.queryTilesInRange(
                _user.getTile(), 1, 16, false, [], onQueryTile, _user.getFaction());
            local ret = __original(_user, _targetTile);
            if (falconer) _user.setActionPoints(_user.getActionPoints() + m.ActionPointCost);
            return ret;
        }
    })
})
