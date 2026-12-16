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

namespace OpenRA.Mods.Common.Traits.Render
{
	[Desc("Writes the actor's tooltip name above it, in the current language. Historia uses it to label landmarks.")]
	public class WithNameLabelInfo : WithDecorationBaseInfo, Requires<TooltipInfo>
	{
		public readonly string Font = "Bold";

		[Desc("Text colour when not using the player colour.")]
		public readonly Color Color = Color.FromArgb(0xF1, 0xEA, 0xD2);

		[Desc("Use the colour of the current owner.")]
		public readonly bool UsePlayerColor = false;

		public override object Create(ActorInitializer init) { return new WithNameLabel(init.Self, this); }

		public override void RulesetLoaded(Ruleset rules, ActorInfo ai)
		{
			if (!Game.ModData.GetOrCreate<Fonts>().FontList.ContainsKey(Font))
				throw new YamlException($"Font '{Font}' is not listed in the mod.yaml's Fonts section");

			base.RulesetLoaded(rules, ai);
		}
	}

	public class WithNameLabel : WithDecorationBase<WithNameLabelInfo>, INotifyOwnerChanged
	{
		readonly SpriteFont font;
		readonly string text;
		Color color;

		public WithNameLabel(Actor self, WithNameLabelInfo info)
			: base(self, info)
		{
			font = Game.Renderer.Fonts[info.Font];
			text = FluentProvider.GetMessage(self.Info.TraitInfo<TooltipInfo>().Name);
			color = info.UsePlayerColor ? self.OwnerColor() : info.Color;
		}

		protected override IEnumerable<IRenderable> RenderDecoration(Actor self, WorldRenderer wr, int2 screenPos)
		{
			if (IsTraitDisabled || self.IsDead || !self.IsInWorld || !ShouldRender(self))
				return [];

			var size = font.Measure(text);
			var position = new int2(screenPos.X - size.X / 2, screenPos.Y - size.Y - 2);
			return
			[
				new UITextRenderable(font, self.CenterPosition, position.ToVector2(), 0, color, Color.Black, Color.Black, text)
			];
		}

		void INotifyOwnerChanged.OnOwnerChanged(Actor self, Player oldOwner, Player newOwner)
		{
			if (Info.UsePlayerColor)
				color = self.OwnerColor();
		}
	}
}
