this.locksmith_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_locksmith";
		this.m.Name = "Locksmith";
		this.m.Icon = "ui/backgrounds/background_locksmith.png";
		this.m.BackgroundDescription = "Locksmiths are men handy to have around when brute force isn\'t enough to crack open a door, catacomb, or treasure chest.";
		this.m.GoodEnding = "Having enough of all the fighting, %name% the once-beggar retired from the %companyname%. You know the man made a pretty crown in his time with the mercenary company, yet the other day you saw him out begging again. You asked if he\'d wasted all his money and he laughed. He said he\'d purchased land and was doing just fine. Then he held out his little tin and asked for a crown. You gave him two.";
		this.m.BadEnding = "The fighting life is a rough one, and %name% the once-beggar saw fit to retire from it before it became a deadly one. Unfortunately, he went back to beggaring. Word has it that a nobleman cleaned a city of riff-raff and sent them marching north despite it being winter. Cold and hungry, %name% died on the side of a road, a tin cup frozen to his finger.";
		this.m.HiringCost = 80;
		this.m.DailyCost = 7;
		this.m.Excluded = [
			"trait.bloodthirsty",
			"trait.brute",
			"trait.clubfooted",
			"trait.clumsy",
			"trait.dumb",
			"trait.fat",
			"trait.hate_beasts",
			"trait.hate_greenskins",
			"trait.hate_undead",
			"trait.hesitant",
			"trait.huge",
			"trait.insecure",
			"trait.loyal",
			"trait.night_blind",
			"trait.short_sighted",
			"trait.strong",
			"trait.teamplayer"
		];
		this.m.Titles = [
			"the Keymaster",
			"the Locksmith",
			"the Keymaker",
			"Lightfingered",
			"the Lockpicker",
			"the Nimble"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.TidyMale;
		this.m.HairColors = this.Const.HairColors.All;
		this.m.Beards = this.Const.Beards.Tidy;
		this.m.Bodies = this.Const.Bodies.Skinny;
		this.m.IsLowborn = true;
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{As a locksmith by trade, %name% has always had a knack for breaking open hard to open doors, chests, or vaults to reveal the hidden treasures inside. However, when hard times struck his hometown %name% found a shortage of things worth cracking open. Now he seeks to join a mercenary troop, seeking to use his skills to uncover undiscovered riches hidden away in the wilderness.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [0, 0]
			Bravery = [0, 0]
			Stamina = [0, 0]
			MeleeSkill = [0, 2]
			RangedSkill = [0, 0]
			MeleeDefense = [0, 0]
			RangedDefense = [0, 0]
			Initiative = [4, 4]
		};
		return c;
	}

	function onAddEquipment()
	{
		local items = this.getContainer().getActor().getItems();
		items.equip(::XBE.armor("linen_tunic"));
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.Lowborn;
		this.m.Modifiers.Repair = ::Const.LegendMod.ResourceModifiers.Repair[1];
		this.m.Modifiers.Salvage = ::Const.LegendMod.ResourceModifiers.Salvage[1];
		this.m.Modifiers.Crafting = ::Const.LegendMod.ResourceModifiers.Crafting[1];
		this.m.Modifiers.ToolConsumption = ::Const.LegendMod.ResourceModifiers.ToolConsumption[1];
		this.m.PerkTreeDynamicMins.Defense = 1;
		this.m.PerkTreeDynamic = {
			Weapon = [::Const.Perks.DaggerTree, ::Const.Perks.CrossbowTree, ::Const.Perks.HammerTree, ::Const.Perks.ThrowingTree],
			Defense = [::Const.Perks.ClothArmorTree, ::Const.Perks.LightArmorTree],
			Traits = [::Const.Perks.DeviousTree, ::Const.Perks.IntelligentTree, ::Const.Perks.FastTree, ::Const.Perks.OrganisedTree],
			Enemy = [],
			Class = [::Const.Perks.ConArtistTree],
			Profession = [::Const.Perks.RepairProfessionTree],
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
			case "pgc.rf_armor":
				return _collection.getMin() - 1;
		}
	}

	function getPerkGroupMultiplier( _groupID, _perkTree )
	{
		switch(_groupID)
		{
			case "pg.rf_unstoppable":
				return 1.5;

			case "pg.rf_fast":
			case "pg.special.rf_student":
				return 2;

			case "pg.special.rf_back_to_basics":
				return 3;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

