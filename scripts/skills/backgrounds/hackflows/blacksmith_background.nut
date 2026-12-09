this.blacksmith_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_blacksmith";
		this.m.Name = "Blacksmith";
		this.m.Icon = "ui/backgrounds/background_blacksmith.png";
		this.m.BackgroundDescription = "The endurance and precision needed to forge weapons of war gives blacksmiths a head start in becoming combat ready.";
		this.m.GoodEnding = "Having had his fill of battle, %name% the blacksmith retired from the %companyname% and opened a forge in %randomtown%. Word of the masterworks he made for the company spread far, and now knights wait months for one of his blades. He still mends the arms of passing sellswords for free, as long as they can tell him a good story about the %companyname%.";
		this.m.BadEnding = "%name% the blacksmith left the declining %companyname% and went back to his anvil. Times were hard and he took any work he could get, even forging blades for a band of brigands. When the lord\'s men stormed their camp, they found the smith among them and hanged him alongside the rest, his own swords piled beneath the gallows.";
		this.m.HiringCost = 1000;
		this.m.DailyCost = 11;
		this.m.Excluded = [
			"trait.ailing",
			"trait.asthmatic",
			"trait.bleeder",
			"trait.clumsy",
			"trait.dumb",
			"trait.fainthearted",
			"trait.fragile",
			"trait.hesitant",
			"trait.irrational",
			"trait.tiny",
		];
		this.m.Titles = [
			"the Smith",
			"the Smithy",
			"the Blacksmith",
			"the Metalworker",
			"the Forgemaster",
			"the Swordmaker",
			"the Crafter",
			"the Hammerer",
			"the Furnacemaster",
			"the Metalcaster"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.CommonMale;
		this.m.HairColors = this.Const.HairColors.All;
		this.m.Beards = this.Const.Beards.All;
		this.m.Bodies = this.Const.Bodies.Muscular;
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{%name%’s father was a smith, and that man’s father before him as well, so naturally, he was quick to pick up the trade. | When his father passed at a young age, %name% was forced to start providing for the family, taking up smithing to keep mouths fed. | %name%’s family sword was a priceless heirloom passed down from generations, but after it disappeared in a break-in, %name% turned to smithing to forge a new blade for his family to take pride in.} {But when a local nobleman was unhappy with a dagger he commissioned, he sent his men to put the smith’s shop to the torch. | Filled with wanderlust, he set out to join a mercenary company, determined not to wither away in the shop he’s spent his whole life in. | Yet when his father rose from the grave and the rest of the cemetery with him, %name% vowed to put his hammer to a more righteous cause.}  {He tells you he can forge a blade so sharp it can cut through stone. You don’t know about that, but a blacksmith of his experience would be a fit for any company. | The man’s muscled arms are proof enough that he’s no stranger to the hammer - perhaps you can help him put it to a new use. | It’s doubtful the man has swung a sword in his life. But he has a soldier’s build, and with the proper training, you think you can mold him into a true fighter. | While he may not be a fearsome warrior, a smith like him is always handy to have around. You just hope he’s as good at striking foes as he is at striking nails. | He figured a band a of mercenaries would suit him, and while he’s no swordmaster, the might of his hammer arm suggests he might be right.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [4, 4]
			Bravery = [0, 0]
			Stamina = [4, 4]
			MeleeSkill = [2, 2]
			RangedSkill = [0, 0]
			MeleeDefense = [0, 0]
			RangedDefense = [0, 0]
			Initiative = [0, 0]
		};
		return c;
	}

	function onSetAppearance()
	{
		local actor = this.getContainer().getActor();
		local dirt = actor.getSprite("dirt");
		dirt.Visible = true;
	}

	function onAddEquipment()
	{
		local items = this.getContainer().getActor().getItems();
		local r;
		r = this.Math.rand(0, 6);

		if (r == 0)
		{
			items.equip(this.new("scripts/items/weapons/polehammer"));
		}
		else if (r == 1)
		{
			items.equip(this.new("scripts/items/weapons/warbrand"));
		}
		else if (r == 2)
		{
			items.equip(this.new("scripts/items/weapons/arming_sword"));
		}
		else if (r == 3)
		{
			items.equip(this.new("scripts/items/weapons/winged_mace"));
		}
		else
		{
			items.equip(this.new("scripts/items/weapons/warhammer"));
		}

		r = this.Math.rand(0, 1);

		if (r == 0)
		{
			items.equip(::XBE.armor("mail_hauberk"));
		}
		else if (r == 1)
		{
			items.equip(::XBE.armor("mail_shirt"));
		}

		r = this.Math.rand(0, 2);

		if (r == 0)
		{
			items.equip(::XBE.helmet("kettle_hat"));
		}
		else if (r == 1)
		{
			items.equip(::XBE.helmet("closed_flat_top_helmet"));
		}
		else if (r == 2)
		{
			items.equip(::XBE.helmet("padded_kettle_hat"));
		}
	}

	function setupLegends()
	{
		this.m.PerkTreeDynamicMins.Traits = 8;
	}

	function createPerkTreeBlueprint()
	{
		return ::new(::DynamicPerks.Class.PerkTree).init({
			DynamicMap = {
				"pgc.rf_exclusive_1": [
					"pg.rf_laborer"
				],
				"pgc.rf_shared_1": [],
				"pgc.rf_weapon": [
					"pg.rf_hammer"
				],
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
				return _collection.getMin() + 1;
		}
	}
});

