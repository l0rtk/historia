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
using OpenRA.Widgets;

namespace OpenRA.Mods.Common.Widgets
{
	/// <summary>A key moment of a battle. The battle slows to a stop, everything but the place goes dark,
	/// and a card says in a sentence or two what is happening. Covers the whole screen; draws nothing in between.</summary>
	public class HistoriaMomentWidget : Widget
	{
		public readonly int CardWidth = 580;
		public readonly int CardBottom = 80;
		public readonly int Padding = 26;
		public readonly int ButtonHeight = 34;
		public readonly int LineHeight = 26;
		public readonly string TitleFont = "BigBold";
		public readonly string TextFont = "Medium";
		public readonly Color CardColor = Color.FromArgb(0xF2, 0x12, 0x16, 0x19);
		public readonly Color TitleColor = Color.FromArgb(0xF6, 0xF1, 0xE2);
		public readonly Color TextColor = Color.FromArgb(0xD3, 0xD6, 0xD2);
		public readonly Color DotColor = Color.FromArgb(0xC9, 0xA4, 0x5C);

		// Milliseconds
		const int SlowTime = 900;
		const int FadeInTime = 500;
		const int FadeOutTime = 250;

		const int ClearRadius = 110;
		const int DarkRadius = 300;
		const float Darkness = 165;

		enum Stage { Closed, Slowing, Open, Closing }

		readonly World world;
		readonly WorldRenderer worldRenderer;
		readonly HistoriaBridge bridge;

		HistoriaMoment shown;
		Stage stage;
		long since;
		int speed;
		string[] lines = [];

		[ObjectCreator.UseCtor]
		public HistoriaMomentWidget(World world, WorldRenderer worldRenderer)
		{
			this.world = world;
			this.worldRenderer = worldRenderer;
			bridge = world.WorldActor.TraitOrDefault<HistoriaBridge>();
			IgnoreMouseOver = true;
		}

		/// <summary>The speed the viewer chose: while the battle slows to a stop, the world has another one.</summary>
		public int Speed
		{
			get => stage is Stage.Slowing ? speed : world.TimestepOverride;
			set
			{
				if (stage == Stage.Slowing)
					speed = value;
				else
					world.TimestepOverride = value;
			}
		}

		public bool IsOpen => stage == Stage.Open;

		public void Continue()
		{
			if (stage == Stage.Open)
				world.SetPauseState(false);

			Close();
		}

		public void SkipAll()
		{
			bridge.SkipMoments = true;
			Continue();
		}

		void Close()
		{
			bridge.EndMoment();
			Enter(Stage.Closing);
		}

		void Enter(Stage next)
		{
			stage = next;
			since = Game.RunTime;
		}

		public override void Tick()
		{
			if (bridge == null)
				return;

			var elapsed = Game.RunTime - since;
			switch (stage)
			{
				case Stage.Closed:
				case Stage.Closing:
					if (bridge.Moment != null)
					{
						shown = bridge.Moment;
						speed = world.TimestepOverride;
						Layout();
						Enter(Stage.Slowing);
					}
					else if (stage == Stage.Closing && elapsed > FadeOutTime)
						stage = Stage.Closed;

					break;

				case Stage.Slowing:
					// Opening the menu, for one, may stop the battle first
					if (world.Paused)
					{
						world.TimestepOverride = speed;
						Enter(Stage.Open);
						break;
					}

					var normal = speed > 0 ? speed : world.Timestep;
					world.TimestepOverride = (int)(normal * (1 + 4 * Math.Min(1, elapsed / (float)SlowTime)));
					if (elapsed >= SlowTime && !world.PredictedPaused)
						world.SetPauseState(true);

					break;

				case Stage.Open:
					// Resumed from the bar below, or by jumping to a chapter
					if (!world.Paused)
						Close();

					break;
			}
		}

		void Layout()
		{
			var font = Game.Renderer.Fonts[TextFont];
			lines = WidgetUtils.WrapText(shown.Text, CardWidth - 2 * Padding, font).Split('\n');

			var height = Padding + 24 + 16 + lines.Length * LineHeight + 16 + ButtonHeight + Padding - 6;
			var card = Get("CARD");
			card.Bounds.X = (Bounds.Width - CardWidth) / 2;
			card.Bounds.Y = Bounds.Height - CardBottom - height;
			card.Bounds.Width = CardWidth;
			card.Bounds.Height = height;
			foreach (var button in card.Children)
				button.Bounds.Y = height - Padding + 6 - ButtonHeight;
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

		static Color Faded(Color color, float by)
		{
			return Color.FromArgb((int)(color.A * by), color);
		}

		public override void Draw()
		{
			var shade = Shade();
			if (shade <= 0)
				return;

			var spot = worldRenderer.Viewport.WorldToViewPx(worldRenderer.ScreenPxPosition(shown.Position)).ToVector2();
			DrawDark(spot, Color.FromArgb((int)(Darkness * shade), 0, 0, 0));

			var card = Get("CARD").RenderBounds;
			var rise = (int)((1 - shade) * 14);
			WidgetUtils.FillRectWithColor(new Rectangle(card.X, card.Y + rise, card.Width, card.Height), Faded(CardColor, shade));

			var x = card.X + Padding;
			var y = card.Y + rise + Padding;
			DrawText(shown.Title, TitleFont, x, y, TitleColor, shade);
			for (var i = 0; i < lines.Length; i++)
				DrawText(lines[i], TextFont, x, y + 24 + 16 + i * LineHeight, TextColor, shade);

			// How far along the story is
			var dots = new Vector2(x, card.Bottom + rise - Padding + 6 - ButtonHeight / 2);
			for (var i = 0; i < shown.Total; i++)
			{
				var dot = new Vector3(dots.X + i * 15, dots.Y - 4, 0);
				Game.Renderer.RgbaColorRenderer.FillEllipse(dot, dot + new Vector3(8, 8, 0),
					Faded(i < shown.Number ? DotColor : Color.FromArgb(0x55, TextColor), shade));
			}
		}

		static void DrawText(string text, string fontName, int x, int y, Color color, float opacity)
		{
			var font = Game.Renderer.Fonts[fontName];
			font.DrawFadedText(text, new Vector2(x, y - font.TopOffset), color, opacity);
		}

		/// <summary>Darkens the screen but for a soft-edged circle.</summary>
		static void DrawDark(Vector2 centre, Color dark)
		{
			const int Steps = 48;
			var renderer = Game.Renderer.RgbaColorRenderer;
			var clear = Color.FromArgb(0, 0, 0, 0);
			var screen = Game.Renderer.Resolution;
			var beyond = DarkRadius + screen.Width + screen.Height;
			for (var i = 0; i < Steps; i++)
			{
				var (a, b) = (Direction(i), Direction(i + 1));
				Vector3 At(Vector2 direction, float radius) => new(centre + direction * radius, 0);

				// The edge is two bands, so that it starts and ends gently
				const float Middle = (ClearRadius + DarkRadius) / 2f;
				var half = Color.FromArgb(dark.A / 2, dark);
				renderer.FillRect(At(a, ClearRadius), At(b, ClearRadius), At(b, Middle), At(a, Middle), clear, clear, half, half);
				renderer.FillRect(At(a, Middle), At(b, Middle), At(b, DarkRadius), At(a, DarkRadius), half, half, dark, dark);
				renderer.FillRect(At(a, DarkRadius), At(b, DarkRadius), At(b, beyond), At(a, beyond), dark);
			}

			static Vector2 Direction(int step)
			{
				var (sin, cos) = MathF.SinCos(MathF.Tau * step / Steps);
				return new Vector2(cos, sin);
			}
		}
	}
}
