this.herbalist_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_herbalist";
		this.m.Name = "Herbalist";
		this.m.Icon = "ui/backgrounds/background_herbalist.png";
		this.m.BackgroundDescription = "Herbalists are capable of recognizing the medicinal properties of a plethora of plant life. They produce salves and creams that relieve pain and discomfort.";
		this.m.GoodEnding = "Perhaps one of the sharpest men you\'ve ever met, %name% the apprentice was the quickest learner in the %companyname%. With plenty of crowns stored, he retired from fighting to take his talents to the business world. Last you heard he was doing very well for himself across multiple trades. If you ever have a son, this is the man you\'ll send him to for apprenticeship.";
		this.m.BadEnding = "%name% the apprentice was, by far, the quickest learner in the %companyname%. Little surprise then that he was also one of the quickest to recognize its inevitable downfall and leave while he still could. Had he been born in a different time he would have gone on to do great things. Instead, many wars, invasions, and plagues spreading across the land ultimately ensured %name% and many other talented men went to total waste.";
		this.m.HiringCost = 90;
		this.m.DailyCost = 7;
		this.m.Excluded = [
			"trait.hate_undead",
			"trait.dumb",
			"trait.clumsy",
			"trait.asthmatic",
			"trait.brute",
			"trait.bloodthirsty",
			"trait.ailing"
		];
		this.m.Titles = [
			"the Herbalist",
			"the Apothecary",
			"the Naturalist",
			"the Medicine Man",
			"the Healer"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.YoungMale;
		this.m.HairColors = this.Const.HairColors.Young;
		this.m.Beards = this.Const.Beards.All;
		this.m.Bodies = this.Const.Bodies.Skinny;
		this.m.IsOffendedByViolence = true;
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function getTooltip()
	{
		local ret = this.character_background.getTooltip();
		ret.extend([
			{
				id = 13,
				type = "text",
				icon = "ui/icons/xp_received.png",
				text = "[color=" + this.Const.UI.Color.PositiveValue + "]+10%[/color] Experience Gain"
			}
		]);
		return ret;
	}

	function onBuildDescription()
	{
		return "{The natural world hides incredible bounties, if one just knows where to look. %name% is one such man. His father was a soldier purported to survive wounds accrued over a hundred battles. This legend sprouted from the effective healing ointments and disinfecting salves produced by %name%\'s mother. With both his parents having since died of old age, %name% hopes to use the secret remedies passed down to him to spark tales of an invincible mercenary company.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [0, 0]
			Bravery = [-2, 0]
			Stamina = [-2, 0]
			MeleeSkill = [-2, -2]
			RangedSkill = [0, 0]
			MeleeDefense = [0, 0]
			RangedDefense = [0, 0]
			Initiative = [0, 0]
		};
		return c;
	}

	function onAddEquipment()
	{
		local items = this.getContainer().getActor().getItems();
		local r;
		r = this.Math.rand(0, 2);

		if (r == 0)
		{
			items.equip(::XBE.armor("leather_tunic"));
		}
		else if (r == 1)
		{
			items.equip(::XBE.armor("linen_tunic"));
		}
		else if (r == 2)
		{
			items.equip(::XBE.armor("apron"));
		}
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.OffendedByViolence;
		this.m.PerkTreeDynamicMins.Weapon = 7;
		this.m.PerkTreeDynamicMins.Traits = 8;
	}

	function createPerkTreeBlueprint()
	{
		return ::new(::DynamicPerks.Class.PerkTree).init({
			DynamicMap = {
				"pgc.rf_exclusive_1": [],
				"pgc.rf_shared_1": [],
				"pgc.rf_weapon": [],
				"pgc.rf_armor": [],
				"pgc.rf_fighting_style": []
			}
		});
	}

	function getPerkGroupCollectionMin( _collection )
	{
		switch (_collection.getID())
		{
			case "pgc.rf_weapon":
				return _collection.getMin() - 1;

			case "pgc.rf_fighting_style":
				return _collection.getMin() - 1;

			case "pgc.rf_shared_1":
				return _collection.getMin() + 1;
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch(_groupID)
		{
			case "pg.special.rf_leadership":
			case "pg.rf_unstoppable":
			case "pg.rf_vicious":
			case "pg.rf_vigorous":
				return 0.8;

			case "pg.special.rf_gifted":	// was "pg.rf_gifted", which does not exist
				return 5;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

