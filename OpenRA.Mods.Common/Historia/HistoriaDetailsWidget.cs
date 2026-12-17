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
using OpenRA.Mods.Common.Traits;
using OpenRA.Primitives;

namespace OpenRA.Mods.Common.Widgets
{
	/// <summary>While a battle is paused, dots on places and units; a dot opens a card about it.
	/// Nothing here opens by itself.</summary>
	public class HistoriaDetailsWidget : HistoriaCardWidget
	{
		[FluentReference]
		public readonly string Hint = null;

		[FluentReference]
		public readonly string HintElsewhere = null;

		// Milliseconds
		const int FadeTime = 250;
		const int PulseTime = 1800;

		const int DotRadius = 8;
		const int TouchRadius = 24;

		// A unit's dot keeps this far from the others
		const int Apart = 70;

		readonly HashSet<HistoriaDetail> read = [];
		readonly Dictionary<HistoriaDetail, Actor> units = [];
		readonly List<(HistoriaDetail Detail, int2 At)> dots = [];

		bool active;
		bool followed;
		bool moved;
		long activeSince;

		HistoriaDetail shown;
		WPos shownAt;
		bool open;
		long cardSince;

		[ObjectCreator.UseCtor]
		public HistoriaDetailsWidget(World world, WorldRenderer worldRenderer)
			: base(world, worldRenderer) { }

		public bool IsOpen => active && open;

		public void Close()
		{
			if (!open)
				return;

			open = false;
			cardSince = Game.RunTime;
		}

		void Open(HistoriaDetail detail)
		{
			shown = detail;
			shownAt = PositionOf(detail);
			open = moved = true;
			cardSince = Game.RunTime;
			read.Add(detail);
			Bridge.Focus(shownAt);
			LayOutCard(detail.Text, detail.Number, -8);
		}

		public override void Tick()
		{
			if (Bridge == null || Bridge.Details.Count == 0)
				return;

			// A key moment stops the battle too, but has the screen to itself
			var now = World.Paused && World.PredictedPaused && !World.IsGameOver && Bridge.Moment == null;
			if (now && !active)
			{
				activeSince = Game.RunTime;
				followed = Bridge.AutoCamera;
				moved = false;
			}
			else if (!now && active)
			{
				// Whatever the viewer went to look at, the camera goes back to the battle
				open = false;
				shown = null;
				units.Clear();
				if (moved || (followed && !Bridge.AutoCamera))
					Bridge.EndFocus(followed);
			}

			active = now;
			dots.Clear();
			if (active)
				PlaceDots();
		}

		void PlaceDots()
		{
			foreach (var detail in Bridge.Details)
				if (detail.Units.Length == 0)
				{
					var at = ViewPosition(detail.Position) + new int2(0, 15);
					if (InView(at))
						dots.Add((detail, at));
				}

			foreach (var detail in Bridge.Details)
				if (detail.Units.Length > 0)
				{
					if (!units.TryGetValue(detail, out var unit) || !Suits(unit))
						units[detail] = unit = FindUnit(detail);

					if (unit != null)
						dots.Add((detail, UnitDot(unit)));
				}
		}

		int2 UnitDot(Actor unit)
		{
			return ViewPosition(unit.CenterPosition) - new int2(0, 20);
		}

		bool Suits(Actor unit)
		{
			if (unit == null || unit.IsDead || !unit.IsInWorld || World.FogObscures(unit))
				return false;

			var at = UnitDot(unit);
			return InView(at) && !dots.Exists(d => (d.At - at).LengthSquared < Apart * Apart);
		}

		/// <summary>The unit of these types nearest to the middle of the screen.</summary>
		Actor FindUnit(HistoriaDetail detail)
		{
			var viewport = WorldRenderer.Viewport;
			var middle = new int2(Bounds.Width / 2, Bounds.Height / 2);
			Actor best = null;
			var nearest = int.MaxValue;
			foreach (var unit in World.ScreenMap.RenderableActorsInBox(viewport.TopLeft, viewport.BottomRight))
			{
				if (Array.IndexOf(detail.Units, unit.Info.Name) < 0 || !Suits(unit))
					continue;

				var distance = (UnitDot(unit) - middle).LengthSquared;
				if (distance < nearest)
				{
					nearest = distance;
					best = unit;
				}
			}

			return best;
		}

		WPos PositionOf(HistoriaDetail detail)
		{
			return detail.Units.Length > 0 && units.TryGetValue(detail, out var unit) && unit != null ? unit.CenterPosition : detail.Position;
		}

		int2 ViewPosition(WPos position)
		{
			return WorldRenderer.Viewport.WorldToViewPx(WorldRenderer.ScreenPxPosition(position));
		}

		/// <summary>On the screen, and not under the date, the small map or the bar.</summary>
		bool InView(int2 at)
		{
			return at.X > 20 && at.X < Bounds.Width - 20 && at.Y > 20 && at.Y < Bounds.Height - 110
				&& !(at.X < 290 && at.Y < 95) && !(at.X > Bounds.Width - 270 && at.Y < 325);
		}

		HistoriaDetail DotAt(int2 at)
		{
			HistoriaDetail best = null;
			var nearest = TouchRadius * TouchRadius;
			foreach (var (detail, dot) in dots)
			{
				var distance = (dot - at).LengthSquared;
				if (distance < nearest)
				{
					nearest = distance;
					best = detail;
				}
			}

			return best;
		}

		public override bool HandleMouseInput(MouseInput mi)
		{
			if (mi.Button != MouseButton.Left)
				return false;

			if (HasMouseFocus && mi.Event == MouseInputEvent.Up)
				return YieldMouseFocus(mi);

			if (!active || mi.Event != MouseInputEvent.Down)
				return HasMouseFocus;

			var onCard = open && Get("CARD").RenderBounds.Contains(mi.Location);
			var dot = onCard ? null : DotAt(mi.Location);
			if (!open && dot == null)
				return false;

			if (dot != null)
				Open(dot);
			else if (!onCard)
				Close();

			TakeMouseFocus(mi);
			return true;
		}

		public override bool HandleKeyPress(KeyInput e)
		{
			if (!IsOpen || e.Key != Keycode.SPACE || e.Event != KeyInputEvent.Down)
				return false;

			Close();
			return true;
		}

		public override void Draw()
		{
			if (!active)
				return;

			var shade = Math.Clamp((Game.RunTime - cardSince) / (float)FadeTime, 0, 1);
			if (!open)
				shade = shown == null ? 0 : 1 - shade;

			if (shade > 0)
				DrawCard(shownAt, shown.Title, shown.Number, shade);

			// With a card open the dots step back, but another one can still be picked
			var appear = Math.Clamp((Game.RunTime - activeSince) / (float)FadeTime, 0, 1);
			var hover = DotAt(Viewport.LastMousePos);
			var card = Get("CARD").RenderBounds;
			foreach (var (detail, at) in dots)
				if (!open || !card.Contains(at))
					DrawDot(at, read.Contains(detail), detail == hover, appear * (1 - 0.45f * shade));

			if (shade < 1)
				DrawHint(FluentProvider.GetMessage(dots.Count > 0 ? Hint : HintElsewhere), appear * (1 - shade));
		}

		void DrawDot(int2 at, bool known, bool hover, float opacity)
		{
			var pulse = Game.RunTime % PulseTime / (float)PulseTime;
			if (!known)
				Disc(at, DotRadius + 14 * pulse, Faded(Color.FromArgb(0x90, DotColor), opacity * (1 - pulse)));

			var radius = hover ? DotRadius + 3 : DotRadius;
			Disc(at, radius + 2, Faded(Color.FromArgb(0xC0, CardColor), opacity));
			Disc(at, radius, Faded(known ? TextColor : DotColor, opacity));
			Disc(at, radius * 0.4f, Faded(known ? CardColor : TitleColor, opacity));
		}

		static void Disc(int2 at, float radius, Color color)
		{
			var corner = new Vector3(radius, radius, 0);
			var centre = new Vector3(at.X, at.Y, 0);
			Game.Renderer.RgbaColorRenderer.FillEllipse(centre - corner, centre + corner, color);
		}

		void DrawHint(string text, float opacity)
		{
			var width = Game.Renderer.Fonts[TextFont].Measure(text).X;
			var (x, y) = ((Bounds.Width - width) / 2, Bounds.Height - CardBottom - 24);
			WidgetUtils.FillRectWithColor(new Rectangle(x - 16, y - 8, width + 32, 34), Faded(Color.FromArgb(0xC8, CardColor), opacity));
			DrawText(text, TextFont, x, y, TitleColor, opacity);
		}
	}
}
