this.locksmith_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_locksmith";
		this.m.Name = "Locksmith";
		this.m.Icon = "ui/backgrounds/background_locksmith.png";
		this.m.BackgroundDescription = "Locksmiths are men handy to have around when brute force isn\'t enough to crack open a door, catacomb, or treasure chest.";
		this.m.GoodEnding = "%name% the locksmith left the %companyname% with a fortune from all the vaults and chests he cracked open on its behalf. Now he makes locks instead of breaking them, and his are said to be the only ones no thief can pick. Noble houses pay any price for them, though some wonder whether %name% keeps a spare key for himself.";
		this.m.BadEnding = "%name% the locksmith left the declining %companyname% to hunt for treasure on his own. He found an ancient vault deep in the wilds and set to work on its door. The traps beyond it were older and cleverer than any lock he had known. No one knows exactly what happened, but the door has stayed shut ever since.";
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
		::XBE.legendsModifiers(this, {Repair = 1, Salvage = 1, Crafting = 1, ToolConsumption = 1});
		this.m.PerkTreeDynamicMins.Defense = 1;
		this.m.PerkTreeDynamic = ::XBE.perkTrees({
			Weapon = ["DaggerTree", "CrossbowTree", "HammerTree", "ThrowingTree"],
			Defense = ["ClothArmorTree", "LightArmorTree"],
			Traits = ["DeviousTree", "IntelligentTree", "FastTree", "OrganisedTree"],
			Enemy = [],
			Class = ["ConArtistTree"],
			Profession = ["RepairProfessionTree"],
			Magic = []
		});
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

