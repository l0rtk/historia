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

using OpenRA.Mods.Common.Traits;
using OpenRA.Widgets;

namespace OpenRA.Mods.Common.Widgets.Logic
{
	/// <summary>The calendar panel of a battle, and the Watch controls (pause, speed, chapters, camera).</summary>
	public class HistoriaHudLogic : ChromeLogic
	{
		[FluentReference]
		const string Pause = "button-historia-pause";

		[FluentReference]
		const string Resume = "button-historia-resume";

		[FluentReference("east", "west", "eastUnits", "westUnits", "battles")]
		const string Lead = "label-historia-lead";

		[FluentReference("eastName", "westName", "east", "west", "eastUnits", "westUnits", "battles")]
		const string LeadNamed = "label-historia-lead-named";

		[ObjectCreator.UseCtor]
		public HistoriaHudLogic(Widget widget, World world)
		{
			var bridge = world.WorldActor.TraitOrDefault<HistoriaBridge>();
			if (bridge == null)
			{
				widget.Visible = false;
				return;
			}

			var panel = widget.Get("PANEL");
			panel.IsVisible = () => bridge.Get("date").Length > 0;
			panel.Get<LabelWidget>("DATE").GetText = () => bridge.Get("date");
			panel.Get<LabelWidget>("CHAPTER").GetText = () => bridge.Get("title");

			Wrapped(panel.Get<LabelWidget>("CAPTION"), () => bridge.Get("caption"));

			// The newest event may take two lines; older ones are cut to fit one
			Wrapped(panel.Get<LabelWidget>("EVENT1"), () => bridge.Get("event1"));
			for (var i = 2; i <= 4; i++)
			{
				var key = "event" + i;
				Fitted(panel.Get<LabelWidget>("EVENT" + i), () => bridge.Get(key), true);
			}

			var hint = widget.Get<LabelWidget>("HINT");
			hint.IsVisible = () => bridge.Get("hint").Length > 0;
			hint.GetText = () => bridge.Get("hint");

			// Pause and speed are for everyone: a local game belongs to whoever sits at it.
			// Chapters and the automatic camera only make sense for someone watching.
			var controls = widget.Get("CONTROLS");
			var watchControls = widget.Get("WATCH_CONTROLS");
			var watching = world.LocalPlayer == null;
			controls.IsVisible = () => bridge.Get("mode").Length > 0;
			watchControls.IsVisible = () => watching && bridge.Get("mode") == "watch";
			if (!watching)
				controls.Bounds.X = (Game.Renderer.Resolution.Width - controls.Bounds.Width) / 2;

			var pauseText = FluentProvider.GetMessage(Pause);
			var resumeText = FluentProvider.GetMessage(Resume);
			var pause = controls.Get<ButtonWidget>("PAUSE_BUTTON");
			pause.GetText = () => world.Paused ? resumeText : pauseText;
			pause.OnClick = () => world.SetPauseState(!world.Paused);

			var speeds = new[]
			{
				("SPEED_SLOW", world.Timestep * 2),
				("SPEED_NORMAL", 0),
				("SPEED_FAST", world.Timestep / 2),
				("SPEED_FASTEST", world.Timestep / 4)
			};

			foreach (var (id, timestep) in speeds)
			{
				var button = controls.Get<ButtonWidget>(id);
				button.IsHighlighted = () => world.TimestepOverride == timestep;
				button.GetColor = () => world.TimestepOverride == timestep ? HistoriaMenuLogic.Selected : button.TextColor;
				button.OnClick = () => world.TimestepOverride = timestep;
			}

			// The territory tint and front line can be switched off
			var front = controls.Get<ButtonWidget>("FRONT_BUTTON");
			var territory = world.WorldActor.TraitOrDefault<HistoriaTerritory>();

			// Who leads: the share of the ground each side holds, its units, and how many battles are going on
			var lead = panel.Get<LabelWidget>("LEAD");
			var barEast = panel.Get("BAR_EAST");
			var barWest = panel.Get("BAR_WEST");
			lead.IsVisible = barEast.IsVisible = barWest.IsVisible = () => territory != null && territory.Visible;
			if (territory != null)
			{
				// A battle may name its sides; the bar takes the colour of the first side's player
				var eastName = territory.EastName != null ? FluentProvider.GetMessage(territory.EastName) : null;
				var westName = territory.WestName != null ? FluentProvider.GetMessage(territory.WestName) : null;
				var eastPlayer = System.Array.Find(world.Players, p => territory.IsEast(p.InternalName));
				if (eastPlayer != null && barEast is ColorBlockWidget block)
					block.GetColor = () => eastPlayer.Color;

				var shown = (-1, -1, -1, -1);
				var text = "";
				lead.GetText = () =>
				{
					var now = (territory.EastShare, territory.EastUnits, territory.WestUnits, territory.Battles);
					if (now != shown)
					{
						shown = now;
						barEast.Bounds.Width = barWest.Bounds.Width * territory.EastShare / 100;
						text = eastName != null && westName != null
							? FluentProvider.GetMessage(LeadNamed,
								"eastName", eastName, "westName", westName,
								"east", territory.EastShare, "west", 100 - territory.EastShare,
								"eastUnits", territory.EastUnits, "westUnits", territory.WestUnits, "battles", territory.Battles)
							: FluentProvider.GetMessage(Lead,
								"east", territory.EastShare, "west", 100 - territory.EastShare,
								"eastUnits", territory.EastUnits, "westUnits", territory.WestUnits, "battles", territory.Battles);
					}

					return text;
				};
			}

			front.IsVisible = () => territory != null;
			if (territory != null)
			{
				front.IsHighlighted = () => territory.Visible;
				front.GetColor = () => territory.Visible ? HistoriaMenuLogic.Selected : front.TextColor;
				front.OnClick = () => territory.Visible = !territory.Visible;
			}

			for (var i = 1; i <= 5; i++)
			{
				var chapter = i.ToStringInvariant();
				var button = watchControls.Get<ButtonWidget>("CHAPTER_" + chapter);
				button.GetText = () => chapter;
				button.IsHighlighted = () => bridge.Get("chapter") == chapter;
				button.GetColor = () => bridge.Get("chapter") == chapter ? HistoriaMenuLogic.Selected : button.TextColor;
				button.OnClick = () =>
				{
					bridge.SendCommand("chapter " + chapter);
					bridge.ResumeAutoCamera();

					// The script reads commands as it ticks
					if (world.Paused)
						world.SetPauseState(false);
				};
			}

			var camera = watchControls.Get<ButtonWidget>("CAMERA_BUTTON");
			camera.IsHighlighted = () => bridge.AutoCamera;
			camera.GetColor = () => bridge.AutoCamera ? HistoriaMenuLogic.Selected : camera.TextColor;
			camera.OnClick = () =>
			{
				if (bridge.AutoCamera)
					bridge.AutoCamera = false;
				else
					bridge.ResumeAutoCamera();
			};
		}

		static void Wrapped(LabelWidget label, System.Func<string> text)
		{
			Fitted(label, text, false);
		}

		static void Fitted(LabelWidget label, System.Func<string> text, bool oneLine)
		{
			var font = Game.Renderer.Fonts[label.Font];
			string raw = null;
			var fitted = "";
			label.GetText = () =>
			{
				var current = text();
				if (current != raw)
				{
					raw = current;
					fitted = oneLine
						? WidgetUtils.TruncateText(current, label.Bounds.Width, font)
						: WidgetUtils.WrapText(current, label.Bounds.Width, font);
				}

				return fitted;
			};
		}
	}
}
