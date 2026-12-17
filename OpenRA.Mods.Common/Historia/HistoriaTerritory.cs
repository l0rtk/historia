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
using System.Collections.Immutable;
using System.Numerics;
using OpenRA.Primitives;
using OpenRA.Traits;

namespace OpenRA.Mods.Common.Traits
{
	[TraitLocation(SystemActors.World)]
	[Desc("Tints the ground each side holds on the minimap and draws the front line between them, as on a history map.",
		"Who holds what is worked out from where the units stand that the viewer can see.")]
	public class HistoriaTerritoryInfo : TraitInfo
	{
		[Desc("Internal names of the players of one side.")]
		public readonly ImmutableArray<string> East = ["USSR"];

		[Desc("Internal names of the players of the other side.")]
		public readonly ImmutableArray<string> West = ["Germany", "Romania"];

		[FluentReference(optional: true)]
		[Desc("Message keys that name the two sides in the line that says who leads.",
			"Without them the line names the USSR and the Axis, as the first battles do.")]
		public readonly string EastName = null;

		[FluentReference(optional: true)]
		public readonly string WestName = null;

		public readonly Color EastColor = Color.FromArgb(55, 217, 72, 59);
		public readonly Color WestColor = Color.FromArgb(70, 20, 26, 40);
		public readonly Color LineColor = Color.FromArgb(235, 241, 234, 210);
		public readonly Color LineShadow = Color.FromArgb(170, 16, 19, 21);

		[Desc("Side of one square of the grid, in cells.")]
		public readonly int BlockSize = 2;

		[Desc("Ticks between two looks at where the units are.")]
		public readonly int UpdateInterval = 40;

		[Desc("How far a unit's hold on the ground reaches, in cells. Larger gives a smoother line.")]
		public readonly float Reach = 5f;

		[Desc("How fast a unit's hold fades beyond its reach: 1 fades slowly, so that a much larger army",
			"claims the ground behind a smaller one; 2 keeps the ground with whoever stands nearest.")]
		public readonly int Sharpness = 1;

		[Desc("How strongly both sides must press on the same ground for it to be marked as a battle.")]
		public readonly float BattleThreshold = 1.6f;

		[Desc("The most battles marked at once.")]
		public readonly int MaxBattles = 8;

		public readonly Color BattleColor = Color.FromArgb(235, 255, 176, 46);

		public override object Create(ActorInitializer init) { return new HistoriaTerritory(init.Self, this); }
	}

	public class HistoriaTerritory : ITick
	{
		readonly World world;
		readonly HistoriaTerritoryInfo info;
		readonly HashSet<string> east, west;
		readonly int columns, rows;
		readonly float[] field;
		readonly List<(float X, float Y, float Sign)> units = [];
		readonly float[] contact;
		readonly List<(int Column, int Row, float Strength)> battles = [];
		int countdown;
		bool hasField;

		/// <summary>Share of the held ground that the first side holds, 0 to 100.</summary>
		public int EastShare { get; private set; } = 50;

		/// <summary>Units of each side that the viewer knows of.</summary>
		public int EastUnits { get; private set; }
		public int WestUnits { get; private set; }

		/// <summary>Places where both sides are in strength, strongest first.</summary>
		public int Battles => battles.Count;

		/// <summary>The overlay can be switched off from the interface.</summary>
		public bool Visible;

		/// <summary>Message keys naming the two sides, when the battle gives them.</summary>
		public string EastName => info.EastName;
		public string WestName => info.WestName;

		public bool IsEast(string player) => east.Contains(player);

		public HistoriaTerritory(Actor self, HistoriaTerritoryInfo info)
		{
			world = self.World;
			this.info = info;
			east = [.. info.East];
			west = [.. info.West];
			columns = world.Map.MapSize.Width / info.BlockSize + 1;
			rows = world.Map.MapSize.Height / info.BlockSize + 1;
			field = new float[columns * rows];
			contact = new float[columns * rows];
			Visible = world.Type == WorldType.Regular;
		}

		void ITick.Tick(Actor self)
		{
			if (!Visible || --countdown > 0)
				return;

			countdown = info.UpdateInterval;

			// Someone playing only knows of the enemy units they can see
			var viewer = world.RenderPlayer;
			units.Clear();
			foreach (var actor in world.ActorsHavingTrait<Mobile>())
			{
				if (!actor.IsInWorld || actor.IsDead)
					continue;

				var name = actor.Owner.InternalName;
				var sign = east.Contains(name) ? 1f : west.Contains(name) ? -1f : 0f;
				if (sign == 0 || (viewer != null && !actor.CanBeViewedByPlayer(viewer)))
					continue;

				var cell = actor.Location;
				units.Add((cell.X, cell.Y, sign));
			}

			EastUnits = WestUnits = 0;
			foreach (var (_, _, side) in units)
			{
				if (side > 0)
					EastUnits++;
				else
					WestUnits++;
			}

			// Each unit pulls the ground around it towards its side, less with distance. The sign of the sum is the holder.
			var reach = info.Reach * info.Reach;
			var half = info.BlockSize / 2f;
			for (var j = 0; j < rows; j++)
			{
				var y = j * info.BlockSize + half;
				for (var i = 0; i < columns; i++)
				{
					var x = i * info.BlockSize + half;
					var eastSum = 0f;
					var westSum = 0f;
					foreach (var (unitX, unitY, side) in units)
					{
						var dx = unitX - x;
						var dy = unitY - y;
						var far = (dx * dx + dy * dy) / reach;
						var pull = 1 / (1 + (info.Sharpness > 1 ? far * far : far));
						if (side > 0)
							eastSum += pull;
						else
							westSum += pull;
					}

					field[j * columns + i] = eastSum - westSum;
					contact[j * columns + i] = Math.Min(eastSum, westSum);
				}
			}

			hasField = units.Count > 0;

			var eastBlocks = 0;
			var westBlocks = 0;
			foreach (var value in field)
			{
				if (value > 0)
					eastBlocks++;
				else if (value < 0)
					westBlocks++;
			}

			if (eastBlocks + westBlocks > 0)
				EastShare = 100 * eastBlocks / (eastBlocks + westBlocks);

			// A battle is a place where both sides press hard, and harder than anywhere close by
			battles.Clear();
			for (var j = 2; j < rows - 2; j++)
			{
				for (var i = 2; i < columns - 2; i++)
				{
					var strength = contact[j * columns + i];
					if (strength < info.BattleThreshold)
						continue;

					var highest = true;
					for (var dj = -2; dj <= 2 && highest; dj++)
						for (var di = -2; di <= 2; di++)
							if ((di != 0 || dj != 0) && contact[(j + dj) * columns + i + di] > strength)
							{
								highest = false;
								break;
							}

					if (highest)
						battles.Add((i, j, strength));
				}
			}

			battles.Sort((a, b) => b.Strength.CompareTo(a.Strength));
			if (battles.Count > info.MaxBattles)
				battles.RemoveRange(info.MaxBattles, battles.Count - info.MaxBattles);
		}

		/// <summary>The field at the centre of a half-square, blended from the four squares around it.</summary>
		float Blend(int halfColumn, int halfRow)
		{
			var u = Math.Clamp(halfColumn / 2f - 0.25f, 0, columns - 1.001f);
			var v = Math.Clamp(halfRow / 2f - 0.25f, 0, rows - 1.001f);
			var i = (int)u;
			var j = (int)v;
			var fx = u - i;
			var fy = v - j;
			var upper = field[j * columns + i] * (1 - fx) + field[j * columns + i + 1] * fx;
			var lower = field[(j + 1) * columns + i] * (1 - fx) + field[(j + 1) * columns + i + 1] * fx;
			return upper * (1 - fy) + lower * fy;
		}

		/// <summary>Draws the overlay on the minimap. toPixel turns a map position in cells into a screen position.</summary>
		public void DrawOnRadar(Func<float, float, Vector3> toPixel)
		{
			if (!Visible || !hasField)
				return;

			var renderer = Game.Renderer.RgbaColorRenderer;
			var half = info.BlockSize / 2f;

			// The tint: drawn at half-square steps from the blended field so that its edge follows the line,
			// one rectangle for each run held by the same side
			var last = columns * 2 - 1;
			for (var j = 0; j < rows * 2; j++)
			{
				var start = 0;
				while (start <= last)
				{
					var side = Math.Sign(Blend(start, j));
					var end = start;
					while (end < last && Math.Sign(Blend(end + 1, j)) == side)
						end++;

					if (side != 0)
						renderer.FillRect(toPixel(start * half, j * half), toPixel((end + 1) * half, (j + 1) * half),
							side > 0 ? info.EastColor : info.WestColor);

					start = end + 1;
				}
			}

			// The front line: where the sum changes sign between the centres of neighbouring squares
			Span<Vector3> points = stackalloc Vector3[4];
			for (var pass = 0; pass < 2; pass++)
			{
				for (var j = 0; j < rows - 1; j++)
				{
					for (var i = 0; i < columns - 1; i++)
					{
						var a = field[j * columns + i];
						var b = field[j * columns + i + 1];
						var c = field[(j + 1) * columns + i + 1];
						var d = field[(j + 1) * columns + i];
						var x0 = (i + 0.5f) * info.BlockSize;
						var y0 = (j + 0.5f) * info.BlockSize;
						var count = 0;
						if (a > 0 != b > 0)
							points[count++] = toPixel(x0 + info.BlockSize * a / (a - b), y0);
						if (b > 0 != c > 0)
							points[count++] = toPixel(x0 + info.BlockSize, y0 + info.BlockSize * b / (b - c));
						if (d > 0 != c > 0)
							points[count++] = toPixel(x0 + info.BlockSize * d / (d - c), y0 + info.BlockSize);
						if (a > 0 != d > 0)
							points[count++] = toPixel(x0, y0 + info.BlockSize * a / (a - d));

						for (var k = 0; k + 1 < count; k += 2)
							renderer.DrawLine(points[k], points[k + 1], pass == 0 ? 4 : 2, pass == 0 ? info.LineShadow : info.LineColor);
					}
				}
			}

			// Battles: a small ring that breathes, so the eye finds the fighting
			var pulse = (float)(Game.RunTime % 1400) / 1400;
			var radius = 5 + 3 * pulse;
			var ring = Color.FromArgb((int)(info.BattleColor.A * (1 - 0.6f * pulse)), info.BattleColor);
			const int Sides = 16;
			foreach (var (column, row, _) in battles)
			{
				var centre = toPixel((column + 0.5f) * info.BlockSize, (row + 0.5f) * info.BlockSize);
				for (var k = 0; k < Sides; k++)
				{
					var a0 = MathF.Tau * k / Sides;
					var a1 = MathF.Tau * (k + 1) / Sides;
					renderer.DrawLine(
						centre + new Vector3(radius * MathF.Cos(a0), radius * MathF.Sin(a0), 0),
						centre + new Vector3(radius * MathF.Cos(a1), radius * MathF.Sin(a1), 0),
						2, ring);
				}
			}
		}
	}
}
