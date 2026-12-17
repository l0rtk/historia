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
using System.Runtime.InteropServices;
using OpenRA.Graphics;
using OpenRA.Mods.Common.Traits.Render;
using OpenRA.Traits;

namespace OpenRA.Mods.Common.Traits
{
	[TraitLocation(SystemActors.World)]
	[Desc("A trial: hands the battle's units to the web page each frame, which draws them and the ground in 3D.",
		"Does nothing unless the page asked for it (Historia.View3D=True).")]
	public class HistoriaView3DInfo : TraitInfo
	{
		public override object Create(ActorInitializer init) { return new HistoriaView3D(); }
	}

	public class HistoriaView3D : IWorldLoaded, INotifyActorDisposing
	{
		// What look3d.js has a model for. Anything else keeps its sprite, drawn on top.
		enum Model { None, Soldier, SmallGun, Gun, Tank, HeavyTank, House, Palm, Flag, Mine, Plane }

		const int Header = 8;
		const int PerActor = 10;

		static Action<string> start;
		static Action<nint, int> draw;
		static Action stop;

		sealed class Entry
		{
			public Model Model;
			public IFacing Facing;
			public Turreted Turret;
			public float Width, Height;
		}

		readonly Dictionary<uint, Entry> entries = [];
		float[] buffer = new float[Header + PerActor * 256];

		/// <summary>Gives the functions of the web page that draw.</summary>
		public static void Connect(Action<string> start, Action<nint, int> draw, Action stop)
		{
			HistoriaView3D.start = start;
			HistoriaView3D.draw = draw;
			HistoriaView3D.stop = stop;
		}

		void IWorldLoaded.WorldLoaded(World w, WorldRenderer wr)
		{
			if (start == null || w.Type != WorldType.Regular)
				return;

			start(HistoriaBridge.BattleKey(w.Map));
			WorldRenderer.DrawOutside = Draw;
			WorldRenderer.IsDrawnOutside = a => Get(a).Model != Model.None;
		}

		void INotifyActorDisposing.Disposing(Actor self)
		{
			if (WorldRenderer.DrawOutside != Draw)
				return;

			WorldRenderer.DrawOutside = null;
			WorldRenderer.IsDrawnOutside = null;
			stop();
		}

		static Model ModelOf(Actor a)
		{
			if (a.Info.HasTraitInfo<AircraftInfo>())
				return Model.Plane;

			if (a.Info.HasTraitInfo<MineInfo>())
				return Model.Mine;

			var image = a.TraitOrDefault<RenderSprites>()?.GetImage(a);
			if (image == null)
				return Model.None;

			switch (image)
			{
				case "e1": return Model.Soldier;
				case "e3": return Model.SmallGun;
				case "arty": return Model.Gun;
				case "1tnk": case "2tnk": return Model.Tank;
				case "3tnk": case "4tnk": return Model.HeavyTank;
				case "ctflag": return Model.Flag;
			}

			if (image.Length >= 3 && char.IsDigit(image[^1]))
			{
				if (image.StartsWith("tc", StringComparison.Ordinal) || image[0] == 't')
					return Model.Palm;

				if (image[0] == 'v')
					return Model.House;
			}

			return Model.None;
		}

		Entry Get(Actor a)
		{
			if (entries.TryGetValue(a.ActorID, out var e))
				return e;

			var size = a.Info.TraitInfoOrDefault<BuildingInfo>()?.Dimensions ?? new CVec(1, 1);
			return entries[a.ActorID] = new Entry
			{
				Model = a == a.World.WorldActor || a.Disposed ? Model.None : ModelOf(a),
				Facing = a.TraitOrDefault<IFacing>(),
				Turret = a.TraitOrDefault<Turreted>(),
				Width = size.X,
				Height = size.Y,
			};
		}

		static float SideOf(Actor a)
		{
			return a.Owner.NonCombatant ? 2 : a.Owner.InternalName is "Britain" or "USA" or "USSR" ? 0 : 1;
		}

		void Draw(WorldRenderer wr)
		{
			var viewport = wr.Viewport;
			var tile = (float)wr.TileSize.Width;
			var view = Game.Renderer.NativeResolution.ToVector2() / viewport.Zoom;
			var topLeft = viewport.CenterLocation - view / 2;

			// Long shadows reach into the picture from outside it
			var margin = new int2((int)(4 * tile), (int)(4 * tile));
			var count = 0;
			foreach (var a in wr.World.ScreenMap.RenderableActorsInBox(viewport.TopLeft - margin, viewport.BottomRight + margin))
			{
				if (!a.IsInWorld || a.Disposed)
					continue;

				var e = Get(a);
				if (e.Model == Model.None || (a.Info.HasTraitInfo<MobileInfo>() && wr.World.FogObscures(a)))
					continue;

				var at = Header + count * PerActor;
				if (at + PerActor > buffer.Length)
					Array.Resize(ref buffer, buffer.Length * 2);

				var pos = a.CenterPosition;
				var yaw = e.Facing?.Facing.Angle ?? 0;
				buffer[at] = a.ActorID;
				buffer[at + 1] = (float)e.Model;
				buffer[at + 2] = pos.X / 1024f;
				buffer[at + 3] = pos.Y / 1024f;
				buffer[at + 4] = pos.Z / 1024f;
				buffer[at + 5] = yaw * MathF.Tau / 1024;
				buffer[at + 6] = (e.Turret?.WorldOrientation.Yaw.Angle ?? yaw) * MathF.Tau / 1024;
				buffer[at + 7] = SideOf(a);
				buffer[at + 8] = e.Width;
				buffer[at + 9] = e.Height;
				count++;
			}

			buffer[0] = topLeft.X / tile;
			buffer[1] = topLeft.Y / tile;
			buffer[2] = view.X / tile;
			buffer[3] = view.Y / tile;
			buffer[4] = count;

			var pin = GCHandle.Alloc(buffer, GCHandleType.Pinned);
			draw(pin.AddrOfPinnedObject(), Header + count * PerActor);
			pin.Free();
		}
	}
}
