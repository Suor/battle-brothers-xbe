this.skirmisher_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_skirmisher";
		this.m.Name = "Skirmisher";
		this.m.Icon = "ui/backgrounds/background_skirmisher.png";
		this.m.BackgroundDescription = "Skirmishers are light combatants that specialize in harassing larger groups of heavily armored soldiers. They can do a surprising amount of damage, but are unsuited to direct confrontation.";
		this.m.GoodEnding = "%name% the skirmisher left the %companyname% and trained a band of light fighters of his own, who were soon sought after across the land. Armies once laughed at a few men with javelins. They stopped laughing when his skirmishers began cutting their knights to pieces before they ever reached the battle line.";
		this.m.BadEnding = "%name% the skirmisher left the dying %companyname% and kept selling his throwing arm to anyone who would pay. Skirting the edge of disaster finally caught up with him: in some nameless skirmish he ran out of javelins with a line of heavy horsemen bearing down on him, and there was no shield wall to hide behind.";
		this.m.HiringCost = 330;
		this.m.DailyCost = 10;
		this.m.Excluded = [
			"trait.brave",
			"trait.clubfooted",
			"trait.fat",
			"trait.fearless",
			"trait.hate_undead",
			"trait.loyal",
			"trait.night_blind",
			"trait.short_sighted"
		];
		this.m.ExcludedTalents = [
			this.Const.Attributes.Bravery
		];
		this.m.Titles = [
			"the Skirmisher",
			"the Lightfooted",
			"the Ambusher"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.CommonMale;
		this.m.HairColors = this.Const.HairColors.All;
		this.m.Beards = this.Const.Beards.All;
		this.m.Bodies = this.Const.Bodies.Muscular;
		this.m.IsCombatBackground = true;
		this.m.IsLowborn = true;
		this.m.Level = this.Math.rand(1, 2);
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{%name% the skirmisher is a member of an emerging class of fighters specializing in midranged combat. Armed only with several packs of throwing weapons, and light armor, %name% has dedicated his life to dealing maximum damage to the enemy while skirting the edge of disaster. You ask %name% how he summons the courage to pursue such an aggressive fighting style. He merely shrugs and tells you that becoming a frontliner wasn\'t likely to earn him any heavier defensive gear anyway.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [-5, 0]
			Bravery = [-4, 0]
			Stamina = [6, 8]
			MeleeSkill = [5, 5]
			RangedSkill = [15, 7]
			MeleeDefense = [0, 2]
			RangedDefense = [0, 3]
			Initiative = [10, 10]
		};
		return c;
	}

	function onAddEquipment()
	{
		local items = this.getContainer().getActor().getItems();
		local r;
		r = this.Math.rand(0, 2);

		if (r == 0 && this.Const.DLC.Wildmen)
		{
			items.equip(this.new("scripts/items/weapons/barbarians/heavy_javelin"));
			items.addToBag(this.new("scripts/items/weapons/javelin"));
		}
		else if (r == 1 || r == 0)
		{
			items.equip(this.new("scripts/items/weapons/javelin"));
			items.addToBag(this.new("scripts/items/weapons/javelin"));
		}
		else
		{
			items.equip(this.new("scripts/items/weapons/throwing_axe"));
			items.addToBag(this.new("scripts/items/weapons/throwing_axe"));
		}

		items.equip(this.new("scripts/items/shields/heater_shield"));
		items.equip(::XBE.armor("padded_surcoat"));
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.Combat | ::Const.BackgroundType.Lowborn | ::Const.BackgroundType.Ranger;
		::XBE.legendsModifiers(this, {Ammo = 1, Hunting = 1, Scout = 2});
		this.m.PerkTreeDynamicMins.Weapon = 9;
		this.m.PerkTreeDynamic = ::XBE.perkTrees({
			Weapon = ["ThrowingTree", "SpearTree", "AxeTree", "SlingTree", "ShieldTree"],
			Defense = ["LightArmorTree"],
			Traits = ["FastTree", "AgileTree", "FitTree", "TrainedTree", "ViciousTree"],
			Enemy = ["CivilizationTree"],
			Class = [],
			Profession = [],
			Magic = []
		});
	}

	function createPerkTreeBlueprint()
	{
		return ::new(::DynamicPerks.Class.PerkTree).init({
			DynamicMap = {
				"pgc.rf_exclusive_1": [
					"pg.rf_trapper"
				],
				"pgc.rf_shared_1": [],
				"pgc.rf_weapon": [
					"pg.rf_throwing"
				],
				"pgc.rf_armor": [],
				"pgc.rf_fighting_style": [
					"pg.rf_ranged"
				]
			}
		});
	}

	function getPerkGroupCollectionMin( _collection )
	{
		switch (_collection.getID())
		{
			case "pgc.rf_weapon":
				return _collection.getMin() + 1;

			case "pgc.rf_fighting_style":
				return _collection.getMin() + 1;
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch(_groupID)
		{
			case "pg.rf_agile":
				return 1.25;

			case "pg.rf_fast":
				return 3;

			case "pg.rf_tough":
				return 0.75;

			case "pg.rf_trained":
			case "pg.rf_vigorous":

			case "pg.rf_tactician":
				return 2;

			case "pg.special.rf_back_to_basics":
				return 1.5;

			case "pg.special.rf_leadership":

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

