this.surgeon_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_surgeon";
		this.m.Name = "Surgeon";
		this.m.Icon = "ui/backgrounds/background_surgeon.png";
		this.m.BackgroundDescription = "Capable surgeons are a rare find, and often have their hands full with patching up wounded soldiers and villagers alike. They are used to the sight of blood and have operated in high stress situations, but are below average combatants.";
		this.m.GoodEnding = "Having enough of all the fighting, %name% the once-beggar retired from the %companyname%. You know the man made a pretty crown in his time with the mercenary company, yet the other day you saw him out begging again. You asked if he\'d wasted all his money and he laughed. He said he\'d purchased land and was doing just fine. Then he held out his little tin and asked for a crown. You gave him two.";
		this.m.BadEnding = "The fighting life is a rough one, and %name% the once-beggar saw fit to retire from it before it became a deadly one. Unfortunately, he went back to beggaring. Word has it that a nobleman cleaned a city of riff-raff and sent them marching north despite it being winter. Cold and hungry, %name% died on the side of a road, a tin cup frozen to his finger.";
		this.m.HiringCost = 100;
		this.m.DailyCost = 8;
		this.m.Excluded = [
			"trait.cocky",
			"trait.brute",
			"trait.clumsy",
			"trait.fat",
		];
		this.m.Titles = [
			"the Surgeon",
			"the Doc",
			"the Doctor",
			"the Medic"
		];
		this.m.Faces = this.Const.Faces.SmartMale;
		this.m.Hairs = this.Const.Hair.TidyMale;
		this.m.HairColors = this.Const.HairColors.Young;
		this.m.Beards = this.Const.Beards.All;
		this.m.Bodies = this.Const.Bodies.Skinny;
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{Learned medical men are a treasured rarity in these troubled times. Nonetheless, %name% is one such man, serving for years as a medic for noble armies and saving the lives of countless soldiers. However, when he failed to save an important nobleman\'s son, he was dishonorably discharged. Lacking the resources and assistants to work his previous miracles, %name% now seeks a much humbler life as a medic for a merceary group, stating that he has been due for some real adventure.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [0, 0]
			Bravery = [4, 4]
			Stamina = [0, 0]
			MeleeSkill = [4, 4]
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
		items.equip(::XBE.armor("butcher_apron"));
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.Educated;
		this.m.Modifiers.Meds = ::Const.LegendMod.ResourceModifiers.Meds[3];
		this.m.Modifiers.Healing = ::Const.LegendMod.ResourceModifiers.Healing[3];
		this.m.Modifiers.Injury = ::Const.LegendMod.ResourceModifiers.Injury[3];
		this.m.Modifiers.MedConsumption = ::Const.LegendMod.ResourceModifiers.MedConsumption[2];
		this.m.PerkTreeDynamicMins.Weapon = 7;
		this.m.PerkTreeDynamicMins.Defense = 1;
		this.m.PerkTreeDynamicMins.Traits = 9;
		this.m.PerkTreeDynamic = {
			Weapon = [::Const.Perks.CleaverTree, ::Const.Perks.SwordTree, ::Const.Perks.DaggerTree, ::Const.Perks.CrossbowTree],
			Defense = [::Const.Perks.ClothArmorTree],
			Traits = [::Const.Perks.IntelligentTree, ::Const.Perks.CalmTree, ::Const.Perks.OrganisedTree, ::Const.Perks.TrainedTree],
			Enemy = [],
			Class = [::Const.Perks.HealerClassTree],
			Profession = [::Const.Perks.HealerProfessionTree],
			Magic = []
		};
	}

	function createPerkTreeBlueprint()
	{
		return ::new(::DynamicPerks.Class.PerkTree).init({
			DynamicMap = {
				"pgc.rf_exclusive_1": [
					"pg.rf_knave"
				],
				"pgc.rf_shared_1": [
					"pg.rf_trained"
				],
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
			case "pgc.rf_shared_1":
				return _collection.getMin() + 2;

			case "pgc.rf_weapon":
				return _collection.getMin() - 1;

			case "pgc.rf_armor":
				return _collection.getMin() - 1;

			case "pgc.rf_fighting_style":
				return _collection.getMin() - 1;
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch(_groupID)
		{
			case "pg.special.rf_student":
				return -1;

			case "pg.special.rf_leadership":
				return 1.5;

			case "pg.rf_cleaver":
				return 1.75;

			case "pg.rf_sword":
				return 3;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

