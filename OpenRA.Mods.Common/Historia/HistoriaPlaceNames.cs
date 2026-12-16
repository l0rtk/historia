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

using System.Collections.Generic;
using OpenRA.Graphics;
using OpenRA.Mods.Common.Graphics;
using OpenRA.Primitives;
using OpenRA.Traits;

namespace OpenRA.Mods.Common.Traits
{
	[TraitLocation(SystemActors.World)]
	[Desc("Writes real place names on the map, as an atlas does: towns and stations in one style, rivers and lakes in another.")]
	public class HistoriaPlaceNamesInfo : TraitInfo
	{
		[FluentReference(LintDictionaryReference.Keys)]
		[Desc("Towns, stations and other places on land: message key and cell.")]
		public readonly Dictionary<string, CPos> Places = [];

		[FluentReference(LintDictionaryReference.Keys)]
		[Desc("Rivers and lakes: message key and cell.")]
		public readonly Dictionary<string, CPos> Waters = [];

		public readonly string PlaceFont = "Regular";
		public readonly string WaterFont = "MediumBold";
		public readonly Color PlaceColor = Color.FromArgb(0xD8, 0xD2, 0xBC);
		public readonly Color WaterColor = Color.FromArgb(0xA9, 0xCF, 0xEE);

		public override object Create(ActorInitializer init) { return new HistoriaPlaceNames(init.Self, this); }
	}

	public class HistoriaPlaceNames : IRenderAnnotations
	{
		readonly List<(WPos Position, string Text, SpriteFont Font, Color Color, int2 Size)> names = [];

		public HistoriaPlaceNames(Actor self, HistoriaPlaceNamesInfo info)
		{
			var map = self.World.Map;
			var placeFont = Game.Renderer.Fonts[info.PlaceFont];
			var waterFont = Game.Renderer.Fonts[info.WaterFont];
			foreach (var (key, cell) in info.Places)
				Add(map.CenterOfCell(cell), FluentProvider.GetMessage(key), placeFont, info.PlaceColor);

			foreach (var (key, cell) in info.Waters)
				Add(map.CenterOfCell(cell), FluentProvider.GetMessage(key), waterFont, info.WaterColor);
		}

		void Add(WPos position, string text, SpriteFont font, Color color)
		{
			names.Add((position, text, font, color, font.Measure(text)));
		}

		IEnumerable<IRenderable> IRenderAnnotations.RenderAnnotations(Actor self, WorldRenderer wr)
		{
			var view = Game.Renderer.Resolution;
			foreach (var (position, text, font, color, size) in names)
			{
				var centre = wr.Viewport.WorldToViewPx(wr.ScreenPxPosition(position));
				if (centre.X < -size.X || centre.Y < -size.Y || centre.X > view.Width + size.X || centre.Y > view.Height + size.Y)
					continue;

				var corner = new int2(centre.X - size.X / 2, centre.Y - size.Y / 2);
				yield return new UITextRenderable(font, position, corner.ToVector2(), 0, color, Color.Black, Color.Black, text);
			}
		}

		bool IRenderAnnotations.SpatiallyPartitionable => false;
	}
}
