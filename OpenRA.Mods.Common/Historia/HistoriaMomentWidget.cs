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
using System.Numerics;
using OpenRA.Graphics;
using OpenRA.Mods.Common.Traits;
using OpenRA.Primitives;

namespace OpenRA.Mods.Common.Widgets
{
	/// <summary>A key moment of a battle. The battle slows to a stop, everything but the place goes dark,
	/// and a card says in a sentence or two what is happening. Covers the whole screen; draws nothing in between.</summary>
	public class HistoriaMomentWidget : HistoriaCardWidget
	{
		// Milliseconds
		const int SlowTime = 900;
		const int FadeInTime = 500;
		const int FadeOutTime = 250;

		enum Stage { Closed, Slowing, Open, Closing }

		HistoriaMoment shown;
		Stage stage;
		long since;
		int speed;

		[ObjectCreator.UseCtor]
		public HistoriaMomentWidget(World world, WorldRenderer worldRenderer)
			: base(world, worldRenderer) { }

		/// <summary>The speed the viewer chose: while the battle slows to a stop, the world has another one.</summary>
		public int Speed
		{
			get => stage is Stage.Slowing ? speed : World.TimestepOverride;
			set
			{
				if (stage == Stage.Slowing)
					speed = value;
				else
					World.TimestepOverride = value;
			}
		}

		public bool IsOpen => stage == Stage.Open;

		public void Continue()
		{
			if (stage == Stage.Open)
				World.SetPauseState(false);

			Close();
		}

		public void SkipAll()
		{
			Bridge.SkipMoments = true;
			Continue();
		}

		void Close()
		{
			Bridge.EndMoment();
			Enter(Stage.Closing);
		}

		void Enter(Stage next)
		{
			stage = next;
			since = Game.RunTime;
		}

		public override void Tick()
		{
			if (Bridge == null)
				return;

			var elapsed = Game.RunTime - since;
			switch (stage)
			{
				case Stage.Closed:
				case Stage.Closing:
					if (Bridge.Moment != null)
					{
						shown = Bridge.Moment;
						speed = World.TimestepOverride;
						Layout();
						Enter(Stage.Slowing);
					}
					else if (stage == Stage.Closing && elapsed > FadeOutTime)
						stage = Stage.Closed;

					break;

				case Stage.Slowing:
					// Opening the menu, for one, may stop the battle first
					if (World.Paused)
					{
						World.TimestepOverride = speed;
						Enter(Stage.Open);
						break;
					}

					var normal = speed > 0 ? speed : World.Timestep;
					World.TimestepOverride = (int)(normal * (1 + 4 * Math.Min(1, elapsed / (float)SlowTime)));
					if (elapsed >= SlowTime && !World.PredictedPaused)
						World.SetPauseState(true);

					break;

				case Stage.Open:
					// Resumed from the bar below, or by jumping to a chapter
					if (!World.Paused)
						Close();

					break;
			}
		}

		void Layout()
		{
			var card = LayOutCard(shown.Text, "", 16 + ButtonHeight - 6);
			foreach (var button in card.Children)
				button.Bounds.Y = card.Bounds.Height - Padding + 6 - ButtonHeight;
		}

		public override bool HandleKeyPress(KeyInput e)
		{
			if (!IsOpen || e.Key != Keycode.SPACE || e.Event != KeyInputEvent.Down)
				return false;

			if (!e.IsRepeat)
				Continue();

			return true;
		}

		float Shade()
		{
			var elapsed = Game.RunTime - since;
			var t = stage switch
			{
				Stage.Slowing => Math.Clamp((elapsed - SlowTime + FadeInTime) / (float)FadeInTime, 0, 1),
				Stage.Open => 1,
				Stage.Closing => 1 - Math.Clamp(elapsed / (float)FadeOutTime, 0, 1),
				_ => 0
			};

			return t * t * (3 - 2 * t);
		}

		public override void Draw()
		{
			var shade = Shade();
			if (shade <= 0)
				return;

			var (x, rise) = DrawCard(shown.Position, shown.Title, "", shade);

			// How far along the story is
			var dots = new Vector2(x, Get("CARD").RenderBounds.Bottom + rise - Padding + 6 - ButtonHeight / 2);
			for (var i = 0; i < shown.Total; i++)
			{
				var dot = new Vector3(dots.X + i * 15, dots.Y - 4, 0);
				Game.Renderer.RgbaColorRenderer.FillEllipse(dot, dot + new Vector3(8, 8, 0),
					Faded(i < shown.Number ? DotColor : Color.FromArgb(0x55, TextColor), shade));
			}
		}
	}
}
