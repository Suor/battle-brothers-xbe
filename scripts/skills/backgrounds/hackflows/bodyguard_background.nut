this.bodyguard_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_bodyguard";
		this.m.Name = "Bodyguard";
		this.m.Icon = "ui/backgrounds/background_bodyguard.png";
		this.m.BackgroundDescription = "Bodyguards are burly men that specialize in keeping people of interest from being killed.";
		this.m.GoodEnding = "Having enough of all the fighting, %name% the once-beggar retired from the %companyname%. You know the man made a pretty crown in his time with the mercenary company, yet the other day you saw him out begging again. You asked if he\'d wasted all his money and he laughed. He said he\'d purchased land and was doing just fine. Then he held out his little tin and asked for a crown. You gave him two.";
		this.m.BadEnding = "The fighting life is a rough one, and %name% the once-beggar saw fit to retire from it before it became a deadly one. Unfortunately, he went back to beggaring. Word has it that a nobleman cleaned a city of riff-raff and sent them marching north despite it being winter. Cold and hungry, %name% died on the side of a road, a tin cup frozen to his finger.";
		this.m.HiringCost = 30;
		this.m.DailyCost = 18;
		this.m.Excluded = [
			"trait.fear_beasts",
			"trait.fear_greenskins",
			"trait.fear_undead",
			"trait.bloodthirsty",
			"trait.craven",
			"trait.dastard",
			"trait.disloyal",
			"trait.fragile",
			"trait.hesitant",
			"trait.impatient",
			"trait.insecure",
		];
		this.m.ExcludedTalents = [
			this.Const.Attributes.Initiative
		];
		this.m.Titles = [
			"the Bodyguard",
			"the Shield",
			"the Meatshield",
			"the Giant",
			"the Enforcer",
			"the Guard",
			"the Watchdog",
			"the Sentry",
			"the Invincible",
			"the Impenetrable",
			"the Steadfast",
			"the Stalwart",
			"the Impregnable"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.CommonMale;
		this.m.HairColors = this.Const.HairColors.All;
		this.m.Beards = this.Const.Beards.All;
		this.m.Bodies = this.Const.Bodies.Muscular;
		this.m.IsCombatBackground = true;
		this.m.Level = this.Math.rand(2, 5);
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{The illegitimate son of a hedge knight, %name% was disowned by his father early in life for failing to inherit his \'killer\'s disposition\'. What %name% did inherit, however, was his father\'s towering physical build. He attracted the attention of a local lord after hearing news of a bear of a man singlehandedly repelling a bandit attack, and was hired on as a personal bodyguard. %name% served him faithfully for many years, until the lord eventually passed peacefully of old age. Because the lord lacked an heir, the succession struggle was messy, and soon %name% turned to mercenary work, in search of other great men to shield from evil.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [8, 8]
			Bravery = [5, 5]
			Stamina = [5, 5]
			MeleeSkill = [2, 2]
			RangedSkill = [-4, -4]
			MeleeDefense = [13, 15]
			RangedDefense = [6, 9]
			Initiative = [-15, -15]
		};
		return c;
	}

	function onAddEquipment()
	{
		local items = this.getContainer().getActor().getItems();
		local r;
		r = this.Math.rand(1, 100);

		if (r > 95)
		{
			items.equip(this.new("scripts/items/shields/named/named_full_metal_heater_shield"));
		}
		else if (r > 90)
		{
			items.equip(this.new("scripts/items/shields/named/named_golden_round_shield"));
		}
		else if (r > 45)
		{
			items.equip(this.new("scripts/items/shields/heater_shield"));
		}
		else
		{
			items.equip(this.new("scripts/items/shields/kite_shield"));
		}

		items.addToBag(this.new("scripts/items/accessory/bandage_item"));
		r = this.Math.rand(0, 1);

		if (r == 0)
		{
			items.equip(::XBE.armor("heraldic_mail"));
		}
		else if (r == 1)
		{
			items.equip(::XBE.armor("reinforced_mail_hauberk"));
		}

		r = this.Math.rand(0, 2);

		if (r == 0)
		{
			items.equip(::XBE.helmet("flat_top_with_mail"));
		}
		else if (r == 1)
		{
			items.equip(::XBE.helmet("kettle_hat_with_mail"));
		}
		else if (r == 2)
		{
			items.equip(::XBE.helmet("kettle_hat"));
		}

		items.equip(this.new("scripts/items/weapons/winged_mace"));
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.Combat;
		this.m.Modifiers.ArmorParts = ::Const.LegendMod.ResourceModifiers.ArmorParts[1];
		this.m.Modifiers.Training = ::Const.LegendMod.ResourceModifiers.Training[2];
		this.m.PerkTreeDynamicMins.Weapon = 9;
		this.m.PerkTreeDynamicMins.Defense = 3;
		this.m.PerkTreeDynamic = {
			Weapon = [::Const.Perks.ShieldTree, ::Const.Perks.MaceTree, ::Const.Perks.SwordTree, ::Const.Perks.SpearTree],
			Defense = [::Const.Perks.HeavyArmorTree, ::Const.Perks.MediumArmorTree],
			Traits = [::Const.Perks.SturdyTree, ::Const.Perks.IndestructibleTree, ::Const.Perks.LargeTree, ::Const.Perks.TrainedTree, ::Const.Perks.CalmTree],
			Enemy = [::Const.Perks.CivilizationTree, ::Const.Perks.OutlawTree],
			Class = [],
			Profession = [],
			Magic = []
		};
	}

	function createPerkTreeBlueprint()
	{
		return ::new(::DynamicPerks.Class.PerkTree).init({
			DynamicMap = {
				"pgc.rf_exclusive_1": [],
				"pgc.rf_shared_1": [
					"pg.rf_trained"
				],
				"pgc.rf_weapon": [],
				"pgc.rf_armor": [],
				"pgc.rf_fighting_style": [
					"pg.rf_shield"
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

			case "pgc.rf_armor":
				return _collection.getMin() + 1;

			case "pgc.rf_fighting_style":
				return _collection.getMin() + 1;
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		if (::Reforged.Skills.getPerkGroupMultiplier_MeleeOnly(_groupID, _perkTree) == 0)
			return 0;

		switch(_groupID)
		{
			case "pg.special.rf_professional":
				return -1;

			case "pg.rf_fast":
			case "pg.rf_vicious":
				return 0;

			case "pg.rf_agile":
			case "pg.rf_tactician":
				return 2;

			case "pg.rf_tough":
				return 3;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

