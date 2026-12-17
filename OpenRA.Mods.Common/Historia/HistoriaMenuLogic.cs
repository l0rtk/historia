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
using System.Globalization;
using System.IO;
using System.Linq;
using OpenRA.Mods.Common.Traits;
using OpenRA.Network;
using OpenRA.Primitives;
using OpenRA.Widgets;

namespace OpenRA.Mods.Common.Widgets.Logic
{
	/// <summary>The whole Historia menu: the story as a list of chapters, and one page per chapter that tells its part
	/// and, when its battle is built, starts it to watch or to play.</summary>
	public class HistoriaMenuLogic : ChromeLogic
	{
		sealed class Battle
		{
			[FieldLoader.Ignore]
			public readonly string Key;

			public readonly string Map = null;
			public readonly string Title = null;
			public readonly string Dates = null;
			public readonly string Intro = null;

			[FieldLoader.Ignore]
			public readonly List<(string Slot, string Label)> Sides = [];

			public Battle(string key, MiniYaml yaml)
			{
				Key = key;
				FieldLoader.Load(this, yaml);
				var sides = yaml.NodeWithKeyOrDefault("Sides");
				if (sides != null)
					foreach (var node in sides.Value.Nodes)
						Sides.Add((node.Key, node.Value.Value));
			}
		}

		[FluentReference]
		const string OtherLanguage = "button-historia-other-language";

		/// <summary>Play button texts that only the chapter list (battles.yaml) names: listed here so the rules checker knows them.</summary>
		[FluentReference]
		public const string PlayBritain = "button-historia-play-britain";

		/// <summary>Text colour of the chosen option: the skin's highlighted buttons look too much like the others.</summary>
		public static readonly Color Selected = Color.FromArgb(0xC9, 0xA4, 0x5C);

		/// <summary>Title colour of a chapter whose battle is not built yet.</summary>
		static readonly Color Soon = Color.FromArgb(0x9A, 0xA0, 0xA6);

		// Remembered across games, so leaving a battle returns to its page
		static string lastBattle = Environment.GetEnvironmentVariable("HISTORIA_OPEN");
		static string difficulty = "easy";

		readonly ModData modData;
		readonly Widget rootMenu;
		readonly Widget listPanel;
		readonly Widget battlePanel;
		readonly List<Battle> battles = [];
		readonly FluentBundle story;
		readonly FluentBundle storyOverlay;
		Battle selected;

		[ObjectCreator.UseCtor]
		public HistoriaMenuLogic(Widget widget, ModData modData)
		{
			this.modData = modData;
			rootMenu = widget;
			listPanel = widget.Get("BATTLE_LIST");
			battlePanel = widget.Get("BATTLE_PAGE");

			// The story's text lives beside the chapter list and not in the mod's message files:
			// there it would have to be named in a layout to pass the rules checker
			var files = modData.DefaultFileSystem;
			story = new FluentBundle(modData.Manifest.FluentCulture, ["ra|historia/story.ftl"], files);
			var overlay = $"ra|historia/story.{FluentProvider.Language}.ftl";
			if (FluentProvider.Language != "en" && files.Exists(overlay))
				storyOverlay = new FluentBundle(modData.Manifest.FluentCulture, [overlay], files);

			using (var stream = modData.DefaultFileSystem.Open("ra|historia/battles.yaml"))
				foreach (var node in MiniYaml.FromStream(stream, "battles.yaml"))
					battles.Add(new Battle(node.Key, node.Value));

			listPanel.IsVisible = () => selected == null && !panelOpen;
			battlePanel.IsVisible = () => selected != null && !panelOpen;

			// The whole story on one board: two columns of chapter cards, read down the left and then down the right
			var list = listPanel.Get("BATTLES");
			var template = list.Get<ButtonWidget>("BATTLE_TEMPLATE");
			list.RemoveChildren();
			var rows = (battles.Count + 1) / 2;
			for (var i = 0; i < battles.Count; i++)
			{
				var battle = battles[i];
				var item = template.Clone();
				item.Bounds.X = i / rows * (template.Bounds.Width + 20);
				item.Bounds.Y = i % rows * (template.Bounds.Height + 6);
				item.OnClick = () => Select(battle);

				var number = (i + 1).ToString(NumberFormatInfo.InvariantInfo);
				var title = Text(battle.Title);
				var dates = Text(battle.Dates);
				var built = battle.Map != null;
				var titleLabel = item.Get<LabelWidget>("TITLE");
				var numberLabel = item.Get<LabelWidget>("NUMBER");
				numberLabel.GetText = () => number;
				item.Get<ImageWidget>("THUMB").GetImageName = () => "thumb-" + battle.Key;
				titleLabel.GetText = () => title;
				item.Get<LabelWidget>("DATES").GetText = () => dates;
				item.Get("STRIPE").IsVisible = () => built;
				item.Get("READY").IsVisible = () => built;
				item.Get("SOON").IsVisible = () => !built;
				if (!built)
				{
					titleLabel.GetColor = () => Soon;
					numberLabel.GetColor = () => Soon;
				}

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
			battlePanel.Get<LabelWidget>("BATTLE_NUMBER").GetText = () => selectedNumber;
			battlePanel.Get<ImageWidget>("BATTLE_ART").GetImageName = () => "banner-" + (selected ?? battles[0]).Key;
			battlePanel.Get<LabelWidget>("BATTLE_TITLE").GetText = () => selectedTitle;
			battlePanel.Get<LabelWidget>("BATTLE_DATES").GetText = () => selectedDates;

			var watch = battlePanel.Get<ButtonWidget>("WATCH_BUTTON");
			watch.OnClick = () => Start("watch", null);
			watch.IsVisible = () => selected?.Map != null;
			battlePanel.Get("BATTLE_SOON").IsVisible = () => selected != null && selected.Map == null;
			foreach (var id in new[] { "DIFFICULTY_LABEL", "EASY_BUTTON", "NORMAL_BUTTON" })
				battlePanel.Get(id).IsVisible = () => selected?.Map != null;

			// The quiz can be taken at any time, not only after a battle. It is drawn by the web page.
			var quiz = battlePanel.Get<ButtonWidget>("QUIZ_BUTTON");
			quiz.IsVisible = () => selected?.Map != null && OperatingSystem.IsBrowser();
			quiz.OnClick = () => HistoriaBridge.OpenQuiz(selected.Map, 0);

			// The reading book is drawn by the web page too
			var read = battlePanel.Get<ButtonWidget>("BOOK_BUTTON");
			read.IsVisible = quiz.IsVisible;
			read.OnClick = () => HistoriaBridge.OpenBook(selected.Map);

			// The story reads on from chapter to chapter
			foreach (var (id, step) in new[] { ("PREVIOUS_BUTTON", -1), ("NEXT_BUTTON", 1) })
			{
				var button = battlePanel.Get<ButtonWidget>(id);
				button.IsVisible = () => selected != null && battles.IndexOf(selected) + step >= 0 && battles.IndexOf(selected) + step < battles.Count;
				button.OnClick = () => Select(battles[battles.IndexOf(selected) + step]);
			}

			foreach (var (id, index) in new[] { ("PLAY_A_BUTTON", 0), ("PLAY_B_BUTTON", 1) })
			{
				var button = battlePanel.Get<ButtonWidget>(id);
				button.IsVisible = () => selected != null && selected.Sides.Count > index;
				button.GetText = () => selected != null && selected.Sides.Count > index ? Text(selected.Sides[index].Label) : "";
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

			var last = battles.FirstOrDefault(b => b.Key == lastBattle);
			if (last != null)
				Select(last);
		}

		// Play button texts that only the chapter list (battles.yaml) names
		[FluentReference]
		public const string PlayAsUsa = "button-historia-play-usa";

		bool panelOpen;

		string selectedNumber = "";
		string selectedTitle = "";
		string selectedDates = "";

		/// <summary>A text of the story, in the current language; keys that are not the story's own are ordinary messages.</summary>
		string Text(string key)
		{
			if (storyOverlay != null && storyOverlay.TryGetMessage(key, out var translated))
				return translated;

			return story.TryGetMessage(key, out var text) ? text : FluentProvider.GetMessage(key);
		}

		void Select(Battle battle)
		{
			selected = battle;
			lastBattle = battle.Key;
			selectedNumber = $"{battles.IndexOf(battle) + 1} / {battles.Count}";
			selectedTitle = Text(battle.Title);
			selectedDates = Text(battle.Dates);

			var intro = battlePanel.Get<LabelWidget>("BATTLE_INTRO");
			var text = WidgetUtils.WrapText(Text(battle.Intro), intro.Bounds.Width, Game.Renderer.Fonts[intro.Font]);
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
