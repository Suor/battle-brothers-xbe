this.arbalester_background <- this.inherit("scripts/skills/backgrounds/character_background", {
	m = {},
	function create()
	{
		this.character_background.create();
		this.m.ID = "background.hackflows_arbalester";
		this.m.Name = "Arbalester";
		this.m.Icon = "ui/backgrounds/background_arbalester.png";
		this.m.BackgroundDescription = "Arbalesters have served as professional crossbowmen at some point in their lives.";
		this.m.GoodEnding = "When the fame of the %companyname% was at its height, %name% the arbalester finally took his leave. Rumor has it that he tracked down the nobleman who had murdered his father and, true to his oath, put a bolt between the man\'s eyes from three hundred paces. He was never caught. These days he keeps a small workshop in %randomtown%, making bows as fine as his father\'s once were.";
		this.m.BadEnding = "%name% the arbalester left the crumbling %companyname% to fulfill the oath he had sworn as a boy. He found the nobleman who had murdered his father, but his hands shook as he took aim and the bolt went wide. The guards dragged him into the courtyard and hanged him from the very battlements he had once refused to stand watch on.";
		this.m.HiringCost = 30;
		this.m.DailyCost = 20;
		this.m.Excluded = [
			"trait.impatient",
			"trait.night_blind",
			"trait.short_sighted",
		];
		this.m.ExcludedTalents = [
			this.Const.Attributes.MeleeSkill,
			this.Const.Attributes.MeleeDefense
		];
		this.m.Titles = [
			"the Arbalester",
			"the Crossbowman",
			"the Sniper",
			"the Precise"
		];
		this.m.Faces = this.Const.Faces.AllMale;
		this.m.Hairs = this.Const.Hair.TidyMale;
		this.m.HairColors = this.Const.HairColors.All;
		this.m.Beards = this.Const.Beards.Tidy;
		this.m.Bodies = this.Const.Bodies.Skinny;
		this.m.IsCombatBackground = true;
		this.m.Level = this.Math.rand(1, 3);
		if ("Legends" in getroottable()) this.setupLegends();
	}

	function onBuildDescription()
	{
		return "{%name%\'s father was a bowyer of significant repute, as far as lowly bowmakers could go. In his youth, %name% never doubted that one day he would take up the craft to continue the family\'s legacy. Sadly, this future was not be. His father was brutally murdered by a nobleman, who upon discovering the superior quality of his order, sought to keep a similar weapon out of his enemy\'s hands. Seeking revenge, %name% took up the crossbow, swearing an oath that one day he would humiliate the offender by ending him with a crossbow bolt between the eyes. He returns your gaze with a fiery expression, stating that he would never fulfill this aim by keeping watch atop fortress battlements. You silently agree.}";
	}

	function onChangeAttributes()
	{
		local c = {
			Hitpoints = [-5, 0]
			Bravery = [0, 0]
			Stamina = [4, 4]
			MeleeSkill = [0, 0]
			RangedSkill = [13, 15]
			MeleeDefense = [0, 0]
			RangedDefense = [0, 3]
			Initiative = [0, 0]
		};
		return c;
	}

	function onAddEquipment()
	{
		local items = this.getContainer().getActor().getItems();
		local r;
		items.equip(this.new("scripts/items/weapons/crossbow"));
		items.equip(this.new("scripts/items/ammo/quiver_of_bolts"));
		r = this.Math.rand(1, 100);

		if (r > 90)
		{
			items.equip(::XBE.armor("leather_lamellar"));
		}
		else if (r > 70)
		{
			items.equip(::XBE.armor("gambeson"));
		}
		else if (r > 40)
		{
			items.equip(::XBE.armor("ragged_surcoat"));
		}
		else
		{
			items.equip(::XBE.armor("padded_surcoat"));
		}

		r = this.Math.rand(1, 100);

		if (r > 75)
		{
			items.equip(::XBE.helmet("feathered_hat"));
		}
		else if (r > 50)
		{
			items.equip(::XBE.helmet("aketon_cap"));
		}
	}

	function setupLegends()
	{
		this.m.BackgroundType = ::Const.BackgroundType.Combat;
		::XBE.legendsModifiers(this, {Ammo = 1, Fletching = 1, Training = 1});
		this.m.PerkTreeDynamic = ::XBE.perkTrees({
			Weapon = ["CrossbowTree", "PolearmTree", "DaggerTree", "ThrowingTree"],
			Defense = ["MediumArmorTree"],
			Traits = ["CalmTree", "FitTree", "AgileTree", "TrainedTree"],
			Enemy = ["OutlawTree"],
			Class = [],
			Profession = [],
			Magic = []
		});
	}

	function createPerkTreeBlueprint()
	{
		return ::new(::DynamicPerks.Class.PerkTree).init({
			DynamicMap = {
				"pgc.rf_exclusive_1": [],
				"pgc.rf_shared_1": [],
				"pgc.rf_weapon": [
					"pg.rf_crossbow"
				],
				"pgc.rf_armor": [],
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
			case "pg.rf_agile":
				return 1.25;

			case "pg.rf_vigorous":
				return 1.5;

			case "pg.rf_polearm":
				return 2;

			default:
				return this.character_background.getPerkGroupMultiplier(_groupID, _perkTree);
		}
	}
});

