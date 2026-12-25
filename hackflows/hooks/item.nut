::XBE.mh.hook("scripts/items/item", function (q) {
    q.onDeserialize = @(__original) function (_in) {
        __original(_in);
        if (m.Flags.has("XBE_Description")) ::XBE.describe(this, m.Flags.get("XBE_Description"));
    }
})
