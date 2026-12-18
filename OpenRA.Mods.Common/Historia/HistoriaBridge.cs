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
using System.Numerics;
using OpenRA.Graphics;
using OpenRA.Traits;
using OpenRA.Widgets;

namespace OpenRA.Mods.Common.Traits
{
	[TraitLocation(SystemActors.World)]
	[Desc("Carries state between a battle's Lua script and the Historia interface, and moves the camera for Watch mode.")]
	public class HistoriaBridgeInfo : TraitInfo
	{
		[GrantedConditionReference]
		[Desc("Condition granted to the world actor while the script asks for winter weather. Empty: the battle has none.")]
		public readonly string WinterCondition = "winter";

		[Desc("How quickly the automatic camera follows: the frequency of the spring that pulls it, per second.",
			"It speeds up and slows down smoothly, and never overshoots.")]
		public readonly float CameraEase = 2.4f;

		[Desc("The automatic camera's top speed, in screen widths per second.")]
		public readonly float CameraSpeed = 0.9f;

		public override object Create(ActorInitializer init) { return new HistoriaBridge(init.Self, this); }
	}

	/// <summary>A key moment of a battle: Watch stops for it and shows a card (HistoriaMomentWidget).</summary>
	public sealed record HistoriaMoment(int Number, int Total, string Title, string Text, WPos Position);

	/// <summary>Something to read about while the battle is paused (HistoriaDetailsWidget): a place,
	/// or, when it names unit types, whichever of those units is in view.</summary>
	public sealed record HistoriaDetail(string Title, string Number, string Text, WPos Position, string[] Units);

	public class HistoriaBridge : ITickRender, IWorldLoaded
	{
		/// <summary>In the browser, asks the page to open a battle's quiz over the game, after a wait in seconds.
		/// The page takes links that begin with "historia:" as messages (OpenRA.Web/wwwroot/platform.js).</summary>
		public static void OpenQuiz(string battle, int wait)
		{
			if (OperatingSystem.IsBrowser() && !string.IsNullOrEmpty(battle))
				Game.Renderer.TryOpenUrl($"historia:quiz:{battle}:{FluentProvider.Language}:{wait}");
		}

		/// <summary>In the browser, asks the page to open a battle's reading book over the game.</summary>
		public static void OpenBook(string battle)
		{
			if (OperatingSystem.IsBrowser() && !string.IsNullOrEmpty(battle))
				Game.Renderer.TryOpenUrl($"historia:book:{battle}:{FluentProvider.Language}");
		}

		/// <summary>The folder name of a battle's map, which is also its key in the story.</summary>
		public static string BattleKey(Map map)
		{
			var parts = map.Package.Name.Split(['/', '\\', '|'], StringSplitOptions.RemoveEmptyEntries);
			return parts.Length > 0 ? parts[^1] : "";
		}

		readonly Actor self;
		readonly HistoriaBridgeInfo info;
		readonly Dictionary<string, string> state = [];
		readonly Queue<string> commands = new();

		int winterToken = Actor.InvalidConditionToken;
		WPos? cameraTarget;
		Vector2? lastCamera;
		Vector2 cameraVelocity;
		long lastRender;

		WPos? focus;
		bool autoBeforeFocus;
		bool glide;

		/// <summary>True while the script may move the camera. Turns off when the viewer moves it.</summary>
		public bool AutoCamera = true;

		public readonly List<HistoriaDetail> Details = [];

		/// <summary>The key moment on screen, or null.</summary>
		public HistoriaMoment Moment { get; private set; }

		/// <summary>The viewer asked for no more stops in this battle.</summary>
		public bool SkipMoments;

		public HistoriaBridge(Actor self, HistoriaBridgeInfo info)
		{
			this.self = self;
			this.info = info;
		}

		void IWorldLoaded.WorldLoaded(World w, WorldRenderer wr)
		{
			if (w.Type != WorldType.Regular)
				return;

			// The in-game interface is built by another world trait, so wait until it exists
			Game.RunAfterTick(() =>
			{
				var root = Ui.Root.GetOrNull("WORLD_ROOT");
				if (root != null && Game.IsCurrentWorld(w))
					Game.LoadWidget(w, "HISTORIA_HUD", root, []);
			});
		}

		public string Get(string key)
		{
			return state.TryGetValue(key, out var value) ? value : "";
		}

		public void Set(string key, string value)
		{
			state[key] = value ?? "";
		}

		/// <summary>Called by the interface. The script picks commands up with <see cref="PollCommand"/>.</summary>
		public void SendCommand(string command)
		{
			commands.Enqueue(command);
		}

		public string PollCommand()
		{
			return commands.Count > 0 ? commands.Dequeue() : null;
		}

		public bool Winter
		{
			get => winterToken != Actor.InvalidConditionToken;
			set
			{
				// A battle without winter weather has no such condition
				if (value == Winter || string.IsNullOrEmpty(info.WinterCondition))
					return;

				if (value)
					winterToken = self.GrantCondition(info.WinterCondition);
				else
					winterToken = self.RevokeCondition(winterToken);
			}
		}

		public void PanCamera(WPos target, bool jump)
		{
			cameraTarget = target;
			if (jump)
			{
				lastCamera = null;
				glide = false;
			}
		}

		/// <summary>Opens a key moment, and takes the camera there even when the viewer had moved it.</summary>
		public void ShowMoment(HistoriaMoment moment)
		{
			if (SkipMoments)
				return;

			Moment = moment;
			Focus(moment.Position);
		}

		/// <summary>Takes the camera to a place, until <see cref="EndFocus"/>.</summary>
		public void Focus(WPos position)
		{
			if (focus == null)
				autoBeforeFocus = AutoCamera;

			focus = position;
			AutoCamera = true;
			glide = true;
		}

		public void EndFocus(bool follow)
		{
			focus = null;
			AutoCamera = follow;
			glide = true;
		}

		/// <summary>Closes the key moment. The camera goes back to the battle, or stays if the viewer has it.</summary>
		public void EndMoment()
		{
			Moment = null;
			EndFocus(AutoCamera && autoBeforeFocus);
		}

		public void ResumeAutoCamera()
		{
			AutoCamera = autoBeforeFocus = true;
			lastCamera = null;
			glide = false;
		}

		void ITickRender.TickRender(WorldRenderer wr, Actor self)
		{
			var now = Game.RunTime;
			var elapsed = Math.Min(now - lastRender, 100) / 1000f;
			lastRender = now;

			if (cameraTarget == null && focus == null)
				return;

			var viewport = wr.Viewport;
			var current = viewport.CenterLocation;

			// Start from where the picture is now, wherever the viewer left it
			if (glide)
			{
				lastCamera = current;
				glide = false;
				cameraVelocity = Vector2.Zero;
			}

			// The viewer scrolled since the last frame: leave the camera to them
			if (AutoCamera && lastCamera != null && Vector2.DistanceSquared(current, lastCamera.Value) > 4)
			{
				// Behind the menu the script places the camera itself, every tick
				if (self.World.Type == WorldType.Regular)
					Log.Write("debug", $"historia camera: left to the viewer at {current}, was at {lastCamera.Value}");
				AutoCamera = false;
			}

			if (!AutoCamera)
				return;

			var target = wr.ScreenPxPosition(focus ?? cameraTarget.Value).ToVector2();

			// A key moment sits above the middle, clear of its card
			if (focus != null)
				target += new Vector2(0, viewport.ViewportSize.Height * 0.1f);

			var next = target;
			if (lastCamera == null)
				cameraVelocity = Vector2.Zero;
			else
			{
				// A critically damped spring, in small steps: it starts gently, stops gently and does not swing past.
				// The target itself moves in steps (the script sets it every few ticks); the spring smooths them out.
				var w = info.CameraEase;
				var top = info.CameraSpeed * viewport.ViewportSize.Width / viewport.Zoom;
				next = current;
				for (var left = elapsed; left > 0; left -= 1 / 120f)
				{
					var h = Math.Min(left, 1 / 120f);
					cameraVelocity += (w * w * (target - next) - 2 * w * cameraVelocity) * h;
					if (cameraVelocity.Length() > top)
						cameraVelocity *= top / cameraVelocity.Length();

					next += cameraVelocity * h;
				}
			}

			viewport.Scroll((next - current) * viewport.Zoom, false);
			lastCamera = viewport.CenterLocation;

			// Held at the edge of the map: no speed builds up against it
			if (Vector2.DistanceSquared(lastCamera.Value, next) > 1)
				cameraVelocity = Vector2.Zero;
		}
	}
}
