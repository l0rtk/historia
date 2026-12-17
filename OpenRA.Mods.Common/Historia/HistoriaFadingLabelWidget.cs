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
using OpenRA.Primitives;

namespace OpenRA.Mods.Common.Widgets
{
	/// <summary>A line that fades away some seconds after its text changes.</summary>
	public class HistoriaFadingLabelWidget : LabelWidget
	{
		public readonly int Milliseconds = 7000;
		public readonly int FadeMilliseconds = 1200;

		string shown;
		long since;

		[ObjectCreator.UseCtor]
		public HistoriaFadingLabelWidget(ModData modData)
			: base(modData) { }

		protected override void DrawInner(string text, SpriteFont font, Color color, int2 position)
		{
			if (text != shown)
			{
				shown = text;
				since = Game.RunTime;
			}

			var opacity = Math.Clamp((Milliseconds - (Game.RunTime - since)) / (float)FadeMilliseconds, 0, 1);
			if (opacity <= 0)
				return;

			font.DrawFadedText(text, position.ToVector2() + Vector2.One, Color.Black, opacity);
			font.DrawFadedText(text, position.ToVector2(), color, opacity);
		}
	}
}
