this.con_artist_scams_townsfolk_event <- this.inherit("scripts/events/event", {
	m = {
		ConArtist = null,
		Town = null
	},
	function create()
	{
		this.m.ID = "event.hackflows_con_artist_scams_townsfolk";
		this.m.Title = "At %townname%";
		this.m.Cooldown = 25.0 * this.World.getTime().SecondsPerDay;
		this.m.Screens.push({
			ID = "A",
			Text = "[img]gfx/ui/events/event_92.png[/img][M] While the company rests in %townname%, %conartist% sidles up to you with a grin you have long learned not to trust. %SPEECH_ON%Captain, these townsfolk are ripe for the picking. Three cups, one pea, and a crowd with more coin than sense. Give me an afternoon and I\'ll fill our coffers.%SPEECH_OFF% He rattles a set of battered wooden cups. You have seen him at it around the campfire: the pea is never where you think it is.",
			Image = "",
			List = [],
			Characters = [],
			Options = [
				{
					Text = "Go on, fleece them.",
					function getResult( _event )
					{
						return this.Math.rand(1, 100) <= 60 ? "B" : "C";
					}

				},
				{
					Text = "Not here. We need these people.",
					function getResult( _event )
					{
						return "D";
					}

				}
			],
			function start( _event )
			{
				this.Characters.push(_event.m.ConArtist.getImagePath());
			}

		});
		this.m.Screens.push({
			ID = "B",
			Text = "[img]gfx/ui/events/event_92.png[/img][M] By evening %conartist% returns, his purse fat and his grin wider than ever. %SPEECH_ON%Took a merchant for half his week\'s earnings, and a pair of guards for their wages besides. Not a soul the wiser.%SPEECH_OFF% He drops a jingling pouch into your hands.",
			Image = "",
			List = [],
			Characters = [],
			Options = [
				{
					Text = "Easy money.",
					function getResult( _event )
					{
						return 0;
					}

				}
			],
			function start( _event )
			{
				this.Characters.push(_event.m.ConArtist.getImagePath());
				local money = this.Math.rand(150, 300);
				this.World.Assets.addMoney(money);
				this.List.push({
					id = 10,
					icon = "ui/icons/asset_money.png",
					text = "You gain [color=" + this.Const.UI.Color.PositiveEventValue + "]" + money + "[/color] Crowns"
				});
				_event.m.ConArtist.improveMood(1.0, "Fleeced some townsfolk");

				if (_event.m.ConArtist.getMoodState() >= this.Const.MoodState.Neutral)
				{
					this.List.push({
						id = 10,
						icon = this.Const.MoodStateIcon[_event.m.ConArtist.getMoodState()],
						text = _event.m.ConArtist.getName() + this.Const.MoodStateEvent[_event.m.ConArtist.getMoodState()]
					});
				}
			}

		});
		this.m.Screens.push({
			ID = "C",
			Text = "[img]gfx/ui/events/event_92.png[/img][M] It doesn\'t take long for the shouting to start. You find %conartist% pinned against a wall by a burly miller, an angry crowd at his back and the cups trampled into the mud. A pea rolls out of the con artist\'s sleeve for all to see. You pay off the loudest of the swindled to keep the peace, but %townname% won\'t soon forget the name of the %companyname%.",
			Image = "",
			List = [],
			Characters = [],
			Options = [
				{
					Text = "Damn it.",
					function getResult( _event )
					{
						return 0;
					}

				}
			],
			function start( _event )
			{
				this.Characters.push(_event.m.ConArtist.getImagePath());
				local money = this.Math.min(this.World.Assets.getMoney(), this.Math.rand(50, 100));
				this.World.Assets.addMoney(-money);
				this.List.push({
					id = 10,
					icon = "ui/icons/asset_money.png",
					text = "You lose [color=" + this.Const.UI.Color.NegativeEventValue + "]" + money + "[/color] Crowns"
				});

				if (_event.m.Town.isSouthern())
				{
					_event.m.Town.getOwner().addPlayerRelation(this.Const.World.Assets.RelationMinorOffense, "One of your men swindled the townsfolk");
				}
				else
				{
					_event.m.Town.getFactionOfType(this.Const.FactionType.Settlement).addPlayerRelation(this.Const.World.Assets.RelationMinorOffense, "One of your men swindled the townsfolk");
				}

				_event.m.ConArtist.worsenMood(1.0, "Got caught swindling");

				if (_event.m.ConArtist.getMoodState() < this.Const.MoodState.Neutral)
				{
					this.List.push({
						id = 10,
						icon = this.Const.MoodStateIcon[_event.m.ConArtist.getMoodState()],
						text = _event.m.ConArtist.getName() + this.Const.MoodStateEvent[_event.m.ConArtist.getMoodState()]
					});
				}
			}

		});
		this.m.Screens.push({
			ID = "D",
			Text = "[img]gfx/ui/events/event_92.png[/img][M] %conartist% sighs and tucks the cups away. %SPEECH_ON%Your loss, captain. Honest coin is slow coin.%SPEECH_OFF%",
			Image = "",
			List = [],
			Characters = [],
			Options = [
				{
					Text = "Back to work.",
					function getResult( _event )
					{
						return 0;
					}

				}
			],
			function start( _event )
			{
				this.Characters.push(_event.m.ConArtist.getImagePath());
			}

		});
	}

	function onUpdateScore()
	{
		if (!this.World.getTime().IsDaytime)
		{
			return;
		}

		local brothers = this.World.getPlayerRoster().getAll();

		if (brothers.len() < 2)
		{
			return;
		}

		local candidates = [];

		foreach( bro in brothers )
		{
			if (bro.getBackground().getID() == "background.hackflows_con_artist" && !bro.getSkills().hasSkill("trait.player"))
			{
				candidates.push(bro);
			}
		}

		if (candidates.len() == 0)
		{
			return;
		}

		local town;
		local playerTile = this.World.State.getPlayer().getTile();

		foreach( t in this.World.EntityManager.getSettlements() )
		{
			if (!t.isMilitary() && t.getTile().getDistanceTo(playerTile) <= 3 && t.isAlliedWithPlayer())
			{
				town = t;
				break;
			}
		}

		if (town == null)
		{
			return;
		}

		this.m.ConArtist = candidates[this.Math.rand(0, candidates.len() - 1)];
		this.m.Town = town;
		this.m.Score = candidates.len() * 10;
	}

	function onPrepare()
	{
	}

	function onPrepareVariables( _vars )
	{
		_vars.push([
			"conartist",
			this.m.ConArtist.getNameOnly()
		]);
		_vars.push([
			"townname",
			this.m.Town.getNameOnly()
		]);
	}

	function onClear()
	{
		this.m.ConArtist = null;
		this.m.Town = null;
	}

});

