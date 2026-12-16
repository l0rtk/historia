#region Copyright & License Information
/*
 * Copyright (c) The OpenRA Developers and Contributors
 * This file is part of OpenRA, which is free software. It is made
 * available to you under the terms of the GNU General Public License
 * as published by the Free Software Foundation, either version 3 of
 * the License, or (at your option) any later version. For more
 * information, see COPYING.
 */
#endregion

using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using OpenRA.Network;
using OpenRA.Primitives;
using OpenRA.Widgets;

namespace OpenRA.Mods.Common.Widgets.Logic
{
	/// <summary>The whole Historia menu: a list of battles, and one page per battle that starts it to watch or to play.</summary>
	public class HistoriaMenuLogic : ChromeLogic
	{
		sealed class Battle
		{
			public readonly string Map = null;
			public readonly string Title = null;
			public readonly string Dates = null;
			public readonly string Intro = null;

			[FieldLoader.Ignore]
			public readonly List<(string Slot, string Label)> Sides = [];

			public Battle(MiniYaml yaml)
			{
				FieldLoader.Load(this, yaml);
				var sides = yaml.NodeWithKeyOrDefault("Sides");
				if (sides != null)
					foreach (var node in sides.Value.Nodes)
						Sides.Add((node.Key, node.Value.Value));
			}
		}

		[FluentReference]
		const string OtherLanguage = "button-historia-other-language";

		/// <summary>Text colour of the chosen option: the skin's highlighted buttons look too much like the others.</summary>
		public static readonly Color Selected = Color.FromArgb(0xC9, 0xA4, 0x5C);

		// Remembered across games, so leaving a battle returns to its page
		static string lastBattle;
		static string difficulty = "easy";

		readonly ModData modData;
		readonly Widget rootMenu;
		readonly Widget listPanel;
		readonly Widget battlePanel;
		readonly List<Battle> battles = [];
		Battle selected;

		[ObjectCreator.UseCtor]
		public HistoriaMenuLogic(Widget widget, ModData modData)
		{
			this.modData = modData;
			rootMenu = widget;
			listPanel = widget.Get("BATTLE_LIST");
			battlePanel = widget.Get("BATTLE_PAGE");

			using (var stream = modData.DefaultFileSystem.Open("ra|historia/battles.yaml"))
				foreach (var node in MiniYaml.FromStream(stream, "battles.yaml"))
					battles.Add(new Battle(node.Value));

			listPanel.IsVisible = () => selected == null && !panelOpen;
			battlePanel.IsVisible = () => selected != null && !panelOpen;

			var list = listPanel.Get<ScrollPanelWidget>("BATTLES");
			var template = list.Get<ScrollItemWidget>("BATTLE_TEMPLATE");
			list.RemoveChildren();
			foreach (var battle in battles)
			{
				var item = ScrollItemWidget.Setup(template, () => false, () => Select(battle));
				item.Get<LabelWidget>("TITLE").GetText = () => FluentProvider.GetMessage(battle.Title);
				item.Get<LabelWidget>("DATES").GetText = () => FluentProvider.GetMessage(battle.Dates);
				list.AddChild(item);
			}

			listPanel.Get<ButtonWidget>("SETTINGS_BUTTON").OnClick = () =>
			{
				panelOpen = true;
				Game.OpenWindow("SETTINGS_PANEL", new WidgetArgs
				{
					{ "onExit", () => panelOpen = false }
				});
			};

			var quit = listPanel.Get<ButtonWidget>("QUIT_BUTTON");
			quit.IsVisible = () => !OperatingSystem.IsBrowser();
			quit.OnClick = Game.Exit;

			var language = listPanel.Get<ButtonWidget>("LANGUAGE_BUTTON");
			var otherLanguage = FluentProvider.GetMessage(OtherLanguage);
			language.GetText = () => otherLanguage;
			language.OnClick = () =>
			{
				FluentProvider.SetLanguage(FluentProvider.Language == "ka" ? "en" : "ka");

				// Every widget resolved its text when it was made, so make the menu again
				Game.RunAfterTick(Game.LoadShellMap);
			};

			battlePanel.Get<ButtonWidget>("BACK_BUTTON").OnClick = () => { selected = null; lastBattle = null; };
			battlePanel.Get<LabelWidget>("BATTLE_TITLE").GetText = () => selected != null ? FluentProvider.GetMessage(selected.Title) : "";
			battlePanel.Get<LabelWidget>("BATTLE_DATES").GetText = () => selected != null ? FluentProvider.GetMessage(selected.Dates) : "";
			battlePanel.Get<ButtonWidget>("WATCH_BUTTON").OnClick = () => Start("watch", null);

			foreach (var (id, index) in new[] { ("PLAY_A_BUTTON", 0), ("PLAY_B_BUTTON", 1) })
			{
				var button = battlePanel.Get<ButtonWidget>(id);
				button.IsVisible = () => selected != null && selected.Sides.Count > index;
				button.GetText = () => selected != null && selected.Sides.Count > index ? FluentProvider.GetMessage(selected.Sides[index].Label) : "";
				button.OnClick = () => Start("play", selected.Sides[index].Slot);
			}

			foreach (var (id, value) in new[] { ("EASY_BUTTON", "easy"), ("NORMAL_BUTTON", "normal") })
			{
				var button = battlePanel.Get<ButtonWidget>(id);
				button.IsHighlighted = () => difficulty == value;
				button.GetColor = () => difficulty == value ? Selected : button.TextColor;
				button.OnClick = () => difficulty = value;
			}

			Game.BeforeGameStart += RemoveShellmapUI;

			var last = battles.FirstOrDefault(b => b.Map == lastBattle);
			if (last != null)
				Select(last);
		}

		bool panelOpen;

		void Select(Battle battle)
		{
			selected = battle;
			lastBattle = battle.Map;

			var intro = battlePanel.Get<LabelWidget>("BATTLE_INTRO");
			var text = WidgetUtils.WrapText(FluentProvider.GetMessage(battle.Intro), intro.Bounds.Width, Game.Renderer.Fonts[intro.Font]);
			intro.GetText = () => text;
		}

		void Start(string mode, string side)
		{
			var map = modData.MapCache.FirstOrDefault(m => m.Status == MapStatus.Available && m.Path != null &&
				Path.GetFileName(m.Path.TrimEnd('/', '\\')) == selected.Map);

			if (map == null)
			{
				Log.Write("debug", $"Historia: no map named '{selected.Map}'");
				return;
			}

			// The joining client is given the first slot. Sides nobody plays are run by the battle's script.
			var orders = new List<Order>();
			if (side == null)
				orders.Add(Order.Command("spectate"));
			else if (side != selected.Sides[0].Slot)
				orders.Add(Order.Command($"slot {side}"));

			foreach (var (slot, _) in selected.Sides)
				if (slot != side)
					orders.Add(Order.Command($"slot_bot {slot} 0 scripted"));

			orders.Add(Order.Command($"option mode {mode}"));
			orders.Add(Order.Command($"option difficulty {difficulty}"));
			orders.Add(Order.Command($"state {Session.ClientState.Ready}"));

			Game.CreateAndStartLocalServer(map.Uid, orders);
		}

		void RemoveShellmapUI()
		{
			rootMenu.Parent?.RemoveChild(rootMenu);
		}

		protected override void Dispose(bool disposing)
		{
			if (disposing)
				Game.BeforeGameStart -= RemoveShellmapUI;

			base.Dispose(disposing);
		}
	}
}
