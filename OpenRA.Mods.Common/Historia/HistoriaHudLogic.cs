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
			for (var i = 1; i <= 4; i++)
			{
				var key = "event" + i;
				panel.Get<LabelWidget>("EVENT" + i).GetText = () => bridge.Get(key);
			}

			var hint = widget.Get<LabelWidget>("HINT");
			hint.IsVisible = () => bridge.Get("hint").Length > 0;
			hint.GetText = () => bridge.Get("hint");

			// Only someone watching gets the controls: a player's game runs at one speed and cannot jump
			var controls = widget.Get("CONTROLS");
			controls.IsVisible = () => world.LocalPlayer == null && bridge.Get("mode") == "watch";

			var pauseText = FluentProvider.GetMessage(Pause);
			var resumeText = FluentProvider.GetMessage(Resume);
			var pause = controls.Get<ButtonWidget>("PAUSE_BUTTON");
			pause.GetText = () => world.Paused ? resumeText : pauseText;
			pause.OnClick = () => world.SetPauseState(!world.Paused);

			foreach (var (id, timestep) in new[] { ("SPEED_SLOW", world.Timestep * 2), ("SPEED_NORMAL", 0), ("SPEED_FAST", world.Timestep / 2) })
			{
				var button = controls.Get<ButtonWidget>(id);
				button.IsHighlighted = () => world.TimestepOverride == timestep;
				button.GetColor = () => world.TimestepOverride == timestep ? HistoriaMenuLogic.Selected : button.TextColor;
				button.OnClick = () => world.TimestepOverride = timestep;
			}

			for (var i = 1; i <= 5; i++)
			{
				var chapter = i.ToStringInvariant();
				var button = controls.Get<ButtonWidget>("CHAPTER_" + chapter);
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

			var camera = controls.Get<ButtonWidget>("CAMERA_BUTTON");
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
			var font = Game.Renderer.Fonts[label.Font];
			string raw = null;
			string wrapped = "";
			label.GetText = () =>
			{
				var current = text();
				if (current != raw)
				{
					raw = current;
					wrapped = WidgetUtils.WrapText(current, label.Bounds.Width, font);
				}

				return wrapped;
			};
		}
	}
}
