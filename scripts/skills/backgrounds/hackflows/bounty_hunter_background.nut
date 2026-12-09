this.bounty_hunter_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_bounty_hunter";
		this.m.Name = "Bounty Hunter";
		this.m.Icon = "ui/backgrounds/background_bounty_hunter.png";
		this.m.BackgroundDescription = "Persistence is key. Bounty hunters are paid good coin to recover any human target, dead or alive.";
		this.m.GoodEnding = "%name% the bounty hunter left the %companyname% as quietly as he had joined it. A few seasons later, wanted posters across the land began to come down one after another. They say he has bagged half the outlaws in the realm and the other half have fled overseas. When you once asked him what he meant to do with all that coin, he only shrugged and said he would do more of the same.";
		this.m.BadEnding = "After the %companyname% fell apart, %name% the bounty hunter went back to chasing heads. One of them was worth more than the rest: an outlaw who had once ridden with the company. %name% caught him, but the man\'s friends caught %name%. His body was hung at a crossroads with his own bounty poster nailed to his chest.";
		this.m.HiringCost = 30;
		this.m.DailyCost = 31;
		this.m.Excluded = [
			"trait.ailing",
			"trait.asthmatic",
			"trait.clubfooted",
			"trait.clumsy",
			"trait.craven",
			"trait.dastard",
			"trait.fear_beasts",
			"trait.fear_greenskins",
			"trait.fear_undead",
			"trait.fragile",
			"trait.hesitant",
			"trait.insecure",
			"trait.irrational",
			"trait.loyal",
			"trait.teamplayer",
		];
		this.m.Titles = [
			"the Hunter",
			"the Bounty Hunter",
			"the Relentless",
			"the Hound",
			"the Dog",
			"the Eagle",
			"the Reaper",
			"the Persistent",
			"the Tracker"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.CommonMale;
		this.m.HairColors = this.Const.HairColors.Young;
		this.m.Beards = this.Const.Beards.All;
		this.m.Bodies = this.Const.Bodies.Skinny;
		this.m.IsCombatBackground = true;
		this.m.Level = this.Math.rand(2, 4);
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{%name%\'s past is a mystery, as even those that have worked with him the past have seldom heard more than a few sentences unrelated to the task at hand. What is abundantly clear though, is that just as beast slayers specialize in eliminating the monstrosities of the world, so too does %name% the bounty hunter hunt monstrosities, specializing particularly in those that hide behind the mask of man. His line of work is already quite similar to a mercenary\'s; forking over the coin for a man like %name% would certainly be worthwhile for any reputable outfit.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [0, 0]
			Bravery = [6, 0]
			Stamina = [4, 2]
			MeleeSkill = [9, 12]
			RangedSkill = [8, 8]
			MeleeDefense = [4, 2]
			RangedDefense = [0, 0]
			Initiative = [8, 10]
		};
		return c;
	}

	function onAddEquipment()
	{
		local items = this.getContainer().getActor().getItems();
		local r;
		items.equip(this.new("scripts/items/tools/reinforced_throwing_net"));
		r = this.Math.rand(0, 1);

		if (r == 0)
		{
			items.addToBag(this.new("scripts/items/weapons/crossbow"));
			items.equip(this.new("scripts/items/ammo/quiver_of_bolts"));
		}
		else if (r == 1)
		{
			items.addToBag(this.new("scripts/items/weapons/rondel_dagger"));
		}

		r = this.Math.rand(0, 2);

		if (r == 0)
		{
			items.equip(this.new("scripts/items/weapons/fighting_axe"));
		}
		else if (r == 1)
		{
			items.equip(this.new("scripts/items/weapons/military_cleaver"));
		}
		else if (r == 2)
		{
			items.equip(this.new("scripts/items/weapons/scramasax"));
		}

		r = this.Math.rand(0, 1);

		if (r == 0)
		{
			items.equip(::XBE.armor("ragged_surcoat"));
		}

		if (r == 1)
		{
			items.equip(::XBE.armor("ragged_dark_surcoat"));
		}
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.Combat | ::Const.BackgroundType.ExpertHunter;
		::XBE.legendsModifiers(this, {Barter = 1, Stash = 1, Injury = 1, Training = 1, Terrain = "legend_bounty_hunter"});
		this.m.PerkTreeDynamicMins.Weapon = 10;
		this.m.PerkTreeDynamic = ::XBE.perkTrees({
			Weapon = ["CrossbowTree", "AxeTree", "CleaverTree", "DaggerTree", "ThrowingTree"],
			Defense = ["LightArmorTree", "MediumArmorTree"],
			Traits = ["ViciousTree", "DeviousTree", "FastTree", "CalmTree"],
			Enemy = ["OutlawTree", "CivilizationTree"],
			Class = ["BeastClassTree"],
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
				return _collection.getMin() + 2;

			case "pgc.rf_fighting_style":
				return _collection.getMin() + 1;
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch(_groupID)
		{
			case "pg.rf_shield":
			case "pg.rf_heavy_armor":
				return 0;

			case "pg.rf_vigorous":
				return 1.25;

			case "pg.rf_light_armor":
				return 1.5;

			case "pg.rf_trained":
				return 2;

			case "pg.rf_fast":
			case "pg.rf_tactician":
				return 3;

			case "pg.rf_vicious":
				return 5;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

