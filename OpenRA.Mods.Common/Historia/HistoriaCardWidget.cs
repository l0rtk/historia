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
	/// <summary>A card with a title and a few sentences about a place, which stays lit while the rest goes dark.
	/// Covers the whole screen. Its child CARD holds the buttons.</summary>
	public abstract class HistoriaCardWidget : Widget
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

		const int ClearRadius = 110;
		const int DarkRadius = 300;
		const float Darkness = 165;

		protected readonly World World;
		protected readonly WorldRenderer WorldRenderer;
		protected readonly HistoriaBridge Bridge;

		string[] lines = [];
		string[] titleLines = [];
		string[] numberLines = [];

		protected HistoriaCardWidget(World world, WorldRenderer worldRenderer)
		{
			World = world;
			WorldRenderer = worldRenderer;
			Bridge = world.WorldActor.TraitOrDefault<HistoriaBridge>();
			IgnoreMouseOver = true;
		}

		/// <summary>Sizes the card for its text, with some space left under it.</summary>
		protected Widget LayOutCard(string title, string text, string number, int below)
		{
			// The close button sits at the end of the title's first line
			string[] Wrap(string s, string font, int less) =>
				s.Length == 0 ? [] : WidgetUtils.WrapText(s, CardWidth - 2 * Padding - less, Game.Renderer.Fonts[font]).Split('\n');
			titleLines = Wrap(title, TitleFont, 44);
			numberLines = Wrap(number, "MediumBold", 0);
			lines = Wrap(text, TextFont, 0);

			var card = Get("CARD");
			var height = Padding + 10 + titleLines.Length * 30 + numberLines.Length * 26 + (numberLines.Length > 0 ? 8 : 0)
				+ lines.Length * LineHeight + below + Padding;
			card.Bounds.X = (Bounds.Width - CardWidth) / 2;
			card.Bounds.Y = Bounds.Height - CardBottom - height;
			card.Bounds.Width = CardWidth;
			card.Bounds.Height = height;
			return card;
		}

		/// <summary>Returns the left edge of the text, and how far below its place the card still is.</summary>
		protected (int X, int Rise) DrawCard(WPos position, float shade)
		{
			var spot = WorldRenderer.Viewport.WorldToViewPx(WorldRenderer.ScreenPxPosition(position)).ToVector2();
			DrawDark(spot, Color.FromArgb((int)(Darkness * shade), 0, 0, 0));

			var card = Get("CARD").RenderBounds;
			var rise = (int)((1 - shade) * 14);
			WidgetUtils.FillRectWithColor(new Rectangle(card.X, card.Y + rise, card.Width, card.Height), Faded(CardColor, shade));

			var x = card.X + Padding;
			var y = card.Y + rise + Padding;
			foreach (var line in titleLines)
			{
				DrawText(line, TitleFont, x, y, TitleColor, shade);
				y += 30;
			}

			y += 10;
			foreach (var line in numberLines)
			{
				DrawText(line, "MediumBold", x, y, DotColor, shade);
				y += 26;
			}

			if (numberLines.Length > 0)
				y += 8;

			for (var i = 0; i < lines.Length; i++)
				DrawText(lines[i], TextFont, x, y + i * LineHeight, TextColor, shade);

			return (x, rise);
		}

		protected static Color Faded(Color color, float by)
		{
			return Color.FromArgb((int)(color.A * by), color);
		}

		protected static void DrawText(string text, string fontName, int x, int y, Color color, float opacity)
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
