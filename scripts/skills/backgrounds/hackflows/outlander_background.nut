this.outlander_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_outlander";
		this.m.Name = "Outlander";
		this.m.Icon = "ui/backgrounds/background_outlander.png";
		this.m.BackgroundDescription = "Outlanders come from faraway lands that take months or even years to reach by ship. They are hard to read at the best of times, but especially so in combat.";
		this.m.GoodEnding = "%name% the outlander left the %companyname% as mysteriously as he arrived. One day he simply bought passage on a ship bound for distant shores, with a chest full of crowns and a smile no one had ever seen on him before. Months later a parcel came for you, holding a strange carved figure and a letter in a script no scholar can read.";
		this.m.BadEnding = "%name% the outlander left the declining %companyname% and tried to find his way home. He never did. His accent and strange ways made folk suspicious wherever he went, and in %randomtown% a mob took him for a spy. You never learned his true story, and now you never will.";
		this.m.HiringCost = 30;
		this.m.DailyCost = 24;
		this.m.Excluded = [
			"trait.ailing",
			"trait.asthmatic",
			"trait.brute",
			"trait.clubfooted",
			"trait.clumsy",
			"trait.craven",
			"trait.dastard",
			"trait.drunkard",
			"trait.fainthearted",
			"trait.fat",
			"trait.fear_beasts",
			"trait.fear_greenskins",
			"trait.hate_undead",
			"trait.hesitant",
			"trait.insecure",
			"trait.tiny",
		];
		this.m.Titles = [
			"the Outsider",
			"the Outlander",
			"the Outcast",
			"the Stranger",
			"the Foreigner",
			"the Silent",
			"the Unfamiliar"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.TidyMale;
		this.m.HairColors = this.Const.HairColors.Young;
		this.m.Beards = this.Const.Beards.All;
		this.m.Bodies = this.Const.Bodies.Skinny;
		this.m.Names = [
			"Dimitri"
			"Alexander"
			"Maksim"
			"Ivan"
			"Vladislav"
			"Vladimir"
			"Yaroslav"
			"Bogdan"
			"Miroslav"
			"Mihai"
			"Dorin"
			"Irinel"
			"Iskander"
			"Benjamin"
			"Noah"
			"Samuel"
			"Raphael"
			"Jean"
			"Simon"
			"Arthur"
			"Tristan"
			"Gaston"
			"Yves"
			"Brice"
			"Etienne"
			"Louis"
			"Henri"
			"Victor"
			"Luc"
			"Leo"
			"Marcel"
			"Guy"
			"Alexei"
			"Artyom"
			"Igor"
			"Kirill"
			"Lev"
			"Mikhail"
			"Oleg"
			"Rolan"
			"Sacha"
			"Vasili"
			"Viktor"
			"Yuri"
			"Conor"
			"Liam"
			"Cillian"
			"Fionn"
			"Finn"
			"Eoin"
			"Oscar"
			"Aidan"
			"Shane"
			"Cormac"
			"Colm"
			"Lorcan"
		];
		this.m.IsCombatBackground = true;
		this.m.IsNoble = true;
		this.m.Level = this.Math.rand(2, 3);
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{%name%\'s past is shrouded in mystery. There is only one thing for sure; the man is definitely not from here. How or why he ended up in this gods forsaken place, you do not know, and you have the distinct feeling you won\'t be finding out anytime soon.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [0, 6]
			Bravery = [0, 10]
			Stamina = [0, 10]
			MeleeSkill = [13, 7]
			RangedSkill = [0, 13]
			MeleeDefense = [0, 3]
			RangedDefense = [0, 3]
			Initiative = [10, 10]
		};
		return c;
	}

	function onAddEquipment()
	{
		// local items = this.getContainer().getActor().getItems();

		// local weapons = ["noble_sword" "arming_sword"], weights = [1 3];
		// if (::Const.DLC.Wildmen) {
		// 	weapons.extend(["shamshir" "scimitar"]);
		// 	weights.extend([1 3]);
		// }
		// Items.setWeapon(items, Rand.choice(weapons, weights))
		// Items.setArmor(items, "noble_mail_armor");

		local items = this.getContainer().getActor().getItems();


		local r;

		if (this.Const.DLC.Wildmen)
		{
			r = this.Math.rand(1, 4);

			if (r == 1)
			{
				items.equip(this.new("scripts/items/weapons/shamshir"));
			}
			else
			{
				items.equip(this.new("scripts/items/weapons/scimitar"));
			}
		}
		else
		{
			items.equip(this.new("scripts/items/weapons/noble_sword"));
		}

		items.equip(::XBE.armor("noble_mail_armor"));
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.Combat | ::Const.BackgroundType.Noble;
		::XBE.legendsModifiers(this, {Scout = 1, Training = 2, Terrain = "legend_muladi"});
		this.m.PerkTreeDynamicMins.Weapon = 9;
		this.m.PerkTreeDynamic = ::XBE.perkTrees({
			Weapon = ["SwordTree", "CleaverTree", "SpearTree", "BowTree"],
			Defense = ["LightArmorTree", "MediumArmorTree"],
			Traits = ["FastTree", "AgileTree", "DeviousTree", "InspirationalTree", "FitTree"],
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
					"pg.rf_noble"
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
				return _collection.getMin() + 1;

			case "pgc.rf_fighting_style":
				return _collection.getMin() + 1;
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch(_groupID)
		{			

			case "pg.rf_tough":
			case "pg.rf_trained":
				return 1.5;

			case "pg.rf_tactician":
				return 2;

			case "pg.rf_vigorous":
				return 2.5;

			case "pg.special.rf_leadership":
				return 5;

			case "pg.rf_fast":
				return 4;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

