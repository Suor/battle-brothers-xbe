local _ = "Rosetta" in getroottable() ? ::Rosetta._ : @(s) s;
this.master_archer_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_master_archer";
		this.m.Name = "Master Archer";
		this.m.Icon = "ui/backgrounds/background_master_archer.png";
		this.m.BackgroundDescription = "Master archers have spent their lives honing their abilities. Though they are extremely talented marksmen, they are incompetent melee fighters.";
		this.m.GoodEnding = "%name% the master archer retired from the %companyname% when his eyes could no longer find a target. He did not fade away quietly: he opened an archery school and trained a new generation of bowmen, some of whom are said to be better than he ever was. %name% only laughs at that, saying he wouldn\'t know, since he can\'t see them shoot.";
		this.m.BadEnding = "As the %companyname% fell apart, %name% the master archer could no longer hide that his eyes had failed him. His old enemies had not forgotten him. An assassin found him in a quiet inn, and %name% heard him coming but could not see where to shoot. They say his last arrow is still lodged in the doorframe, a hand\'s breadth from where the killer stood.";
		this.m.HiringCost = 100;
		this.m.DailyCost = 35;
		this.m.Excluded = [
			"trait.clubfooted",
			"trait.clumsy",
			"trait.fear_beasts",
			"trait.hesitant",
			"trait.impatient",
			"trait.tough",
		];
		this.m.ExcludedTalents = [
			this.Const.Attributes.MeleeDefense,
			this.Const.Attributes.MeleeSkill
		];
		this.m.Titles = [
			"the Master Marksman",
			"Sure-shot",
			"the Sniper",
			"the Headhunter",
			"the Longbowman",
			"the Peerless",
			"the Precise"
		];
		this.m.Faces = this.Const.Faces.SmartMale;
		this.m.Hairs = this.Const.Hair.TidyMale;
		this.m.HairColors = this.Const.HairColors.Old;
		this.m.Beards = this.Const.Beards.All;
		this.m.Bodies = this.Const.Bodies.Skinny;
		this.m.Level = this.Math.rand(3, 5);
		this.m.IsCombatBackground = true;
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function getTooltip()
	{
		local ret = this.character_background.getTooltip();
		if ("Reforged" in getroottable()) {
			ret.push({
				id = 10,
				type = "text",
				icon = "ui/icons/special.png",
				text = ::Reforged.Mod.Tooltips.parseString(_("Has either [Bow Mastery|Perk+perk_mastery_bow] or [Crossbow Mastery|Perk+perk_mastery_crossbow] permanently for free"))
			});
		}
		return ret;
	}

	function onBuildDescription()
	{
		return "{%name% is considered to be one of the most dangerous bowmen to walk the earth. Legends say that once, he slew 20 men at range in as many seconds, and that subdivisions of noble spy networks would be dedicated to tracking his movements. Sadly, as time went on his old age has deteriorated the most important sense for an archer: sight. Suspecting that if he settled down eventually someone would seek to kill him, %name% now seeks to keep his skills sharp out on the battlefield.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [-16, -16]
			Bravery = [4, 4]
			Stamina = [-12, -5]
			MeleeSkill = [-12, -7]
			RangedSkill = [30, 30]
			MeleeDefense = [-5, -5]
			RangedDefense = [5, 8]
			Initiative = [10, 10]
		};
		return c;
	}

	function onAddEquipment()
	{
		local items = this.getContainer().getActor().getItems();
		local r;
		items.equip(this.new("scripts/items/weapons/war_bow"));
		items.equip(this.new("scripts/items/ammo/quiver_of_arrows"));
		r = this.Math.rand(0, 1);

		if (r == 0)
		{
			items.addToBag(this.new("scripts/items/weapons/dagger"));
		}

		r = this.Math.rand(0, 2);

		if (r == 0)
		{
			items.equip(::XBE.armor("ragged_surcoat"));
		}
		else if (r == 1)
		{
			items.equip(::XBE.armor("thick_tunic"));
		}
		else
		{
			items.equip(::XBE.armor("leather_tunic"));
		}

		r = this.Math.rand(0, 1);

		if (r == 0)
		{
			items.equip(::XBE.helmet("hood"));
		}
		else
		{
			items.equip(::XBE.helmet("hunters_hat"));
		}
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.Combat;
		this.m.PerkTreeDynamicMins.Traits = 8;
	}

	function createPerkTreeBlueprint()
	{
		return ::new(::DynamicPerks.Class.PerkTree).init({
			DynamicMap = {
				"pgc.rf_exclusive_1": [],
				"pgc.rf_shared_1": [
					"pg.rf_trained"
				],
				"pgc.rf_weapon": [
					"pg.rf_bow",
					"pg.rf_crossbow",
					"pg.rf_throwing"
				],
				"pgc.rf_armor": [
					"pg.rf_light_armor",
					"pg.rf_medium_armor"
				],
				"pgc.rf_fighting_style": [
					"pg.rf_ranged"
				]
			}
		});
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch(_groupID)
		{
			case "pg.special.rf_marksmanship":
				return -1;

			case "pg.special.rf_leadership":
			case "pg.rf_tough":
				return 0;

			case "pg.rf_vigorous":
				return 0.2;

			case "pg.rf_agile":
				return 3;

			case "pg.rf_fast":
				return 5;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}

	function getPerkGroupCollectionMin( _collection )
	{
		switch (_collection.getID())
		{
			case "pgc.rf_shared_1":
				return _collection.getMin() + 1;

			case "pgc.rf_fighting_style":
				return _collection.getMin() - 1;
		}
	}

	function onBuildPerkTree()
	{
		local perkTree = this.getContainer().getActor().getPerkTree();
		if (perkTree.hasPerk("perk.rf_professional"))
		{
			perkTree.removePerk("perk.rf_professional");
		}
	}

	function onAdded()
	{
		if (this.m.IsNew && ("Reforged" in getroottable()))
		{
			local r = Math.rand(1, 100)
			if (r <= 50){
				this.getContainer().add(::Reforged.new("scripts/skills/perks/perk_mastery_bow", function(o) {
					o.m.IsRefundable = false;
				}));
			}
			else {
				this.getContainer().add(::Reforged.new("scripts/skills/perks/perk_mastery_crossbow", function(o) {
					o.m.IsRefundable = false;
				}));
			}
		}
		return this.character_background.onAdded();
	}
});

