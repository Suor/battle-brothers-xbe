::XBE.mh.hook("scripts/entity/world/settlements/situations/archery_contest_situation", function (q) {
    q.onUpdateDraftList = @(__original) function (_draftList) {
        __original(_draftList);
        _draftList.push("hackflows/arbalester_background");
        _draftList.push("hackflows/arbalester_background");
        _draftList.push("hackflows/arbalester_background");
        _draftList.push("hackflows/arbalester_background");
        _draftList.push("hackflows/arbalester_background");
        _draftList.push("hackflows/arbalester_background");
        _draftList.push("hackflows/arbalester_background");
        _draftList.push("hackflows/arbalester_background");
        _draftList.push("hackflows/arbalester_background");
        _draftList.push("hackflows/arbalester_background");
        _draftList.push("hackflows/arbalester_background");
    }
})

