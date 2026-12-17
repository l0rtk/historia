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
using System.Globalization;
using System.IO;
using System.Linq;
using System.Numerics;
using System.Text;
using System.Text.Json;
using OpenRA.FileFormats;
using OpenRA.Graphics;
using OpenRA.Mods.Common.MapGenerator;
using OpenRA.Mods.Common.Terrain;
using OpenRA.Mods.Common.Traits;
using OpenRA.Primitives;
using OpenRA.Support;

namespace OpenRA.Mods.Common.UtilityCommands
{
	sealed class HistoriaTerrainCommand : IUtilityCommand
	{
		// "--map refresh" drops comments, so the placeholder is recognised by its title.
		const string PlaceholderMarker = "# PLACEHOLDER written by --historia-terrain for testing. The real map.yaml is written by another script.";
		const string PlaceholderTitle = "Historia terrain test (placeholder)";

		string IUtilityCommand.Name => "--historia-terrain";

		bool IUtilityCommand.ValidateArguments(string[] args)
		{
			return args.Length is 3 or 4;
		}

		[Desc("LAYOUT.json OUTPUTFOLDER [DEBUG.png]",
			"Generate the terrain of a Historia map (map.bin, terrain-actors.yaml, crossings.json) from a layout file.")]
		void IUtilityCommand.Run(Utility utility, string[] args)
		{
			// HACK: The engine code assumes that Game.modData is set.
			var modData = Game.ModData = utility.ModData;

			var generator = new Generator(modData, Layout.Load(args[1]));
			generator.Generate();
			var passable = generator.Report();

			Directory.CreateDirectory(args[2]);
			File.WriteAllBytes(Path.Combine(args[2], "map.bin"), generator.Map.SaveBinaryData());
			File.WriteAllText(Path.Combine(args[2], "terrain-actors.yaml"), generator.ActorYaml(0));
			File.WriteAllText(Path.Combine(args[2], "crossings.json"), generator.CrossingsJson());

			// The real map.yaml belongs to another script: only write or refresh our own placeholder.
			var yamlPath = Path.Combine(args[2], "map.yaml");
			if (!File.Exists(yamlPath) || File.ReadLines(yamlPath).Any(line => line == "Title: " + PlaceholderTitle))
			{
				File.WriteAllText(yamlPath, generator.PlaceholderMapYaml());
				Console.WriteLine($"Wrote placeholder {yamlPath}");
			}

			if (args.Length == 4)
			{
				generator.SaveDebugImage(args[3]);
				generator.SaveArtImage(Path.ChangeExtension(args[3], null) + "-art.png");
			}

			Console.WriteLine($"Wrote map.bin, terrain-actors.yaml and crossings.json to {args[2]}");
			if (!passable)
			{
				Console.WriteLine("RESULT: FAILED, see the report above.");
				Environment.Exit(1);
			}

			Console.WriteLine("RESULT: OK");
		}

		sealed class WaterBody
		{
			public string Name;
			public int Width;
			public bool Navigable;
			public List<Vector2> Path;
			public HashSet<int> Protected = [];

			/// <summary>
			/// Distance between the two shore lines. The shore templates cover one to two cells
			/// of water on each bank, so this is wider than the open water asked for.
			/// </summary>
			public int ShoreGap => Width + (Navigable ? 4 : 3);
			public float HalfWidth => ShoreGap / 2f;
		}

		sealed class Lake
		{
			public Vector2 Center;
			public Vector2 Radius;
		}

		sealed class Crossing
		{
			public string Name;
			public string River;
			public Vector2 At;

			/// <summary>Number of middle (BR3) pieces of the long bridge.</summary>
			public int Spans;

			/// <summary>Top-left cell of the north shore piece (BR1 with its filler template).</summary>
			public int Bx, By;
			public readonly List<CPos> BridgeCells = [];

			/// <summary>Top-left cell of the south shore piece (BR2 with its filler template).</summary>
			public int Cx => Bx - Spans - 2;
			public int Cy => By + Spans + 2;
			public int NorthLine => By + 1;
			public int SouthLine => Cy + 2;
			public CPos NorthEnd => new(Bx + 3, By - 1);
			public CPos SouthEnd => new(Cx, Cy + 3);
			public CPos Centre => new(Bx - (Spans + 1) / 2 + 1, By + 1 + (Spans + 1) / 2);
		}

		sealed class Road
		{
			public string Name;
			public List<Vector2> Path;
		}

		sealed class TreeArea
		{
			public string Name;
			public string Along;
			public int Band;
			public float Density;

			/// <summary>Share of the trees, in percent, that are clumps of several: a forest and not scattered trees.</summary>
			public int Clumps;
			public Rectangle Area;
		}

		/// <summary>An outlined piece of the map: open sea, or low ground behind a cliff.</summary>
		sealed class Outline
		{
			public string Name;
			public List<Vector2> Points;

			public bool Contains(Vector2 p)
			{
				var inside = false;
				for (int i = 0, j = Points.Count - 1; i < Points.Count; j = i++)
				{
					var a = Points[i];
					var b = Points[j];
					if (a.Y > p.Y != b.Y > p.Y && p.X < (b.X - a.X) * (p.Y - a.Y) / (b.Y - a.Y) + a.X)
						inside = !inside;
				}

				return inside;
			}
		}

		/// <summary>Boulders scattered along a line (a low ridge) or over an outlined area (broken ground).</summary>
		sealed class RockArea
		{
			public string Name;
			public List<Vector2> Path;
			public Outline Area;
			public float Band;
			public float Density;
		}

		sealed class Layout
		{
			public string Tileset;
			public Size Size;
			public readonly List<Outline> Sea = [];
			public readonly List<Outline> Cliffs = [];
			public readonly List<RockArea> Rocks = [];
			public readonly List<WaterBody> Water = [];
			public readonly List<Lake> Lakes = [];
			public readonly List<Crossing> Crossings = [];
			public readonly List<Road> Roads = [];
			public readonly List<TreeArea> Trees = [];
			public readonly List<Rectangle> KeepClear = [];

			/// <summary>Places that must be reachable from each other on foot, and places that must not be.</summary>
			public readonly List<(string Name, Vector2 At)> Joined = [];
			public readonly List<(string Name, Vector2 At)> Apart = [];
			public string Title;

			// Layout coordinates are cells inside the playable bounds; the map has a one-cell border.
			static Vector2 Point(JsonElement e) => new(e[0].GetSingle() + Border, e[1].GetSingle() + Border);
			static List<Vector2> Points(JsonElement e) => e.EnumerateArray().Select(Point).ToList();
			static Rectangle Area(JsonElement e)
			{
				return Rectangle.FromLTRB(
					e[0][0].GetInt32() + Border, e[0][1].GetInt32() + Border,
					e[1][0].GetInt32() + Border, e[1][1].GetInt32() + Border);
			}

			public static Layout Load(string path)
			{
				using var doc = JsonDocument.Parse(File.ReadAllText(path));
				var root = doc.RootElement;
				var layout = new Layout
				{
					Tileset = root.GetProperty("tileset").GetString(),
					Size = new Size(root.GetProperty("size")[0].GetInt32(), root.GetProperty("size")[1].GetInt32()),
					Title = root.TryGetProperty("title", out var title) ? title.GetString() : "Stalingrad",
				};

				var land = root.GetProperty("land");
				foreach (var e in land.GetProperty("joined").EnumerateArray())
					layout.Joined.Add((e.GetProperty("name").GetString(), Point(e.GetProperty("at"))));

				foreach (var e in land.GetProperty("apart").EnumerateArray())
					layout.Apart.Add((e.GetProperty("name").GetString(), Point(e.GetProperty("at"))));

				foreach (var e in root.GetProperty("water").EnumerateArray())
					layout.Water.Add(new WaterBody
					{
						Name = e.GetProperty("name").GetString(),
						Width = e.GetProperty("width").GetInt32(),
						Navigable = e.TryGetProperty("navigable", out var navigable) && navigable.GetBoolean(),
						Path = Points(e.GetProperty("path")),
					});

				foreach (var e in root.GetProperty("lakes").EnumerateArray())
					layout.Lakes.Add(new Lake
					{
						Center = Point(e.GetProperty("center")),
						Radius = new Vector2(e.GetProperty("radius")[0].GetSingle(), e.GetProperty("radius")[1].GetSingle()),
					});

				foreach (var e in root.GetProperty("crossings").EnumerateArray())
					layout.Crossings.Add(new Crossing
					{
						Name = e.GetProperty("name").GetString(),
						River = e.GetProperty("river").GetString(),
						At = Point(e.GetProperty("at")),
					});

				foreach (var e in root.GetProperty("roads").EnumerateArray())
					layout.Roads.Add(new Road
					{
						Name = e.GetProperty("name").GetString(),
						Path = Points(e.GetProperty("path")),
					});

				foreach (var e in root.GetProperty("trees").EnumerateArray())
					layout.Trees.Add(new TreeArea
					{
						Name = e.GetProperty("name").GetString(),
						Along = e.TryGetProperty("along", out var along) ? along.GetString() : null,
						Band = e.TryGetProperty("band", out var band) ? band.GetInt32() : 0,
						Density = e.GetProperty("density").GetSingle(),
						Clumps = e.TryGetProperty("clumps", out var clumps) ? clumps.GetInt32() : 0,
						Area = e.TryGetProperty("area", out var area) ? Area(area) : Rectangle.Empty,
					});

				foreach (var e in root.GetProperty("keep_clear").EnumerateArray())
					layout.KeepClear.Add(Area(e.GetProperty("area")));

				// What a map without rivers is made of. A layout that has none of these gives the same map as before.
				if (root.TryGetProperty("sea", out var sea))
					foreach (var e in sea.EnumerateArray())
						layout.Sea.Add(new Outline { Name = e.GetProperty("name").GetString(), Points = Points(e.GetProperty("outline")) });

				if (root.TryGetProperty("cliffs", out var cliffs))
					foreach (var e in cliffs.EnumerateArray())
						layout.Cliffs.Add(new Outline { Name = e.GetProperty("name").GetString(), Points = Points(e.GetProperty("outline")) });

				if (root.TryGetProperty("rocks", out var rocks))
					foreach (var e in rocks.EnumerateArray())
						layout.Rocks.Add(new RockArea
						{
							Name = e.GetProperty("name").GetString(),
							Path = e.TryGetProperty("path", out var rockPath) ? Points(rockPath) : null,
							Area = e.TryGetProperty("outline", out var rockOutline) ? new Outline { Points = Points(rockOutline) } : null,
							Band = e.TryGetProperty("band", out var rockBand) ? rockBand.GetSingle() : 1,
							Density = e.GetProperty("density").GetSingle(),
						});

				return layout;
			}
		}

		const int Border = 1;
		const int Seed = 19421119;
		const int StubLength = 3;
		const ushort LandTile = 255;

		// Long bridge templates (see BR1, BR2 and BR3 in mods/ra/rules/civilian.yaml).
		const ushort NorthShoreBridge = 235;
		const ushort NorthShoreFiller = 380;
		const ushort MiddleBridge = 241;
		const ushort SouthShoreBridge = 238;
		const ushort SouthShoreFiller = 381;

		static readonly string[] SingleTrees =
		[
			"t01", "t02", "t03", "t05", "t06", "t07", "t08", "t10", "t11", "t12", "t13", "t14", "t15", "t16", "t17"
		];

		static readonly JsonSerializerOptions IndentedJson = new() { WriteIndented = true };

		static readonly string[] TreeClumps = ["tc01", "tc02", "tc03", "tc04", "tc05"];

		// The desert has its own few trees, and its art files their own ending.
		static readonly string[] DesertTrees = ["t04", "t08", "t09"];
		static readonly string[] DesertTreeClumps = ["tc01"];

		static readonly CVec[] Spread4 = [new(1, 0), new(0, 1), new(-1, 0), new(0, -1)];
		static readonly CVec[] Spread8 =
		[
			new(1, 0), new(0, 1), new(-1, 0), new(0, -1), new(1, 1), new(-1, 1), new(-1, -1), new(1, -1)
		];

		sealed class Generator
		{
			public readonly Map Map;

			readonly ModData modData;
			readonly Layout layout;
			readonly ITemplatedTerrainInfo terrainInfo;
			readonly Terraformer terraformer;
			readonly IReadOnlyList<MultiBrush> brushes;
			readonly int width;
			readonly int height;
			readonly List<(string Type, CPos Location)> actors = [];
			readonly List<string> warnings = [];
			readonly Dictionary<string, CVec[]> treeFootprints = [];

			readonly MersenneTwister shoreRandom;
			readonly MersenneTwister tileRandom;
			readonly MersenneTwister roadRandom;
			readonly MersenneTwister debrisRandom;
			readonly MersenneTwister treeRandom;
			readonly MersenneTwister rockRandom;
			readonly bool desert;

			/// <summary>Open water: template 1 in the temperate tile set, 256 in the desert one.</summary>
			readonly ushort waterTile;

			Matrix<bool> water;
			Matrix<bool> treeBlocked;

			public Generator(ModData modData, Layout layout)
			{
				this.modData = modData;
				this.layout = layout;
				width = layout.Size.Width + 2 * Border;
				height = layout.Size.Height + 2 * Border;

				terrainInfo = (ITemplatedTerrainInfo)modData.DefaultTerrainInfo[layout.Tileset];
				Map = new Map(modData, terrainInfo, new Size(width, height));
				var args = new MapGenerationArgs
				{
					Tileset = layout.Tileset,
					Size = new Size(width, height),
					Title = layout.Title,
					Author = "Historia",
				};

				terraformer = new Terraformer(args, Map, modData, [], Symmetry.Mirror.None, 1);
				brushes = MultiBrush.LoadCollection(Map, "Segmented");

				// Separate generators so that a change in one step does not reshuffle the others.
				var random = new MersenneTwister(Seed);
				shoreRandom = new MersenneTwister(random.Next());
				tileRandom = new MersenneTwister(random.Next());
				roadRandom = new MersenneTwister(random.Next());
				debrisRandom = new MersenneTwister(random.Next());
				treeRandom = new MersenneTwister(random.Next());
				rockRandom = new MersenneTwister(random.Next());
				desert = layout.Tileset == "DESERT";
				waterTile = (ushort)(desert ? 256 : 1);
			}

			public void Generate()
			{
				terraformer.InitMap();
				foreach (var mpos in Map.AllCells.MapCoords)
					Map.Tiles[mpos] = terraformer.PickTile(tileRandom, LandTile);

				PlaceCrossings();
				PlanWater();
				PaintShoresAndWater();
				PaintCliffs();
				PaintRoads();
				PaintRocks();
				PaintDebris();
				PlaceTrees();
			}

			bool InMap(int x, int y) => x >= 0 && y >= 0 && x < width && y < height;
			bool InMap(CPos c) => InMap(c.X, c.Y);
			TerrainTile Tile(int x, int y) => Map.Tiles[new MPos(x, y)];
			bool IsPlain(int x, int y) => Tile(x, y).Type == LandTile;
			string TerrainType(int x, int y) => terrainInfo.TerrainTypes[terrainInfo.GetTerrainIndex(Tile(x, y))].Type;

			#region Water plan

			/// <summary>
			/// The long bridge only runs north to south (slanting west), so each crossing gets a
			/// straight east-west stretch of river with a bridge site in its middle.
			/// </summary>
			void PlaceCrossings()
			{
				foreach (var crossing in layout.Crossings)
				{
					var river = layout.Water.First(w => w.Name == crossing.River);
					crossing.Spans = river.ShoreGap - 3;
					crossing.By = (int)Math.Round(crossing.At.Y - river.ShoreGap / 2f) - 1;
					crossing.Bx = (int)Math.Round(crossing.At.X + crossing.Spans / 2f - 0.75f);
				}

				// Two bridges close together on one river need room for the river to get from the
				// west end of one stretch to the east end of the other without running across the
				// land behind a bridge end. Move such a pair apart, east and west.
				foreach (var a in layout.Crossings)
					foreach (var b in layout.Crossings)
					{
						if (a.River != b.River || a.Bx >= b.Bx || Math.Abs(a.At.Y - b.At.Y) > 30)
							continue;

						var river = layout.Water.First(w => w.Name == a.River);
						var needed = a.Spans + river.ShoreGap + 11;
						var missing = needed - (b.Bx - a.Bx);
						if (missing <= 0)
							continue;

						var east = missing / 2;
						a.Bx -= missing - east;
						b.Bx += east;
						Console.WriteLine($"Crossings: {a.Name} moved {missing - east} cells west and {b.Name} {east} cells east of their layout positions to make room.");
					}

				foreach (var crossing in layout.Crossings)
				{
					var river = layout.Water.First(w => w.Name == crossing.River);
					var y = (crossing.NorthLine + crossing.SouthLine) / 2f;
					var west = new Vector2(crossing.Cx - 2 - river.HalfWidth, y);
					var east = new Vector2(crossing.Bx + 7 + river.HalfWidth, y);
					InsertStretch(river, west, east);
				}
			}

			static void InsertStretch(WaterBody river, Vector2 west, Vector2 east)
			{
				const float LeadIn = 13;
				var path = river.Path;
				var centre = (west + east) / 2;
				var radius = (east - west).Length() / 2 + 8;

				// Find the segment closest to the stretch.
				var segment = 0;
				var best = float.MaxValue;
				for (var i = 0; i < path.Count - 1; i++)
				{
					var d = SegmentDistance(centre, path[i], path[i + 1]);
					if (d < best)
					{
						best = d;
						segment = i;
					}
				}

				bool Keep(int i) => i == 0 || i == path.Count - 1 || river.Protected.Contains(i) || (path[i] - centre).Length() > radius;

				var before = Enumerable.Range(0, segment + 1).Where(Keep).ToList();
				var after = Enumerable.Range(segment + 1, path.Count - segment - 1).Where(Keep).ToList();
				var previous = before.Count > 0 ? path[before[^1]] : west;
				var next = after.Count > 0 ? path[after[0]] : east;
				var westFirst = (previous - west).Length() + (next - east).Length() <= (previous - east).Length() + (next - west).Length();

				// The river leaves each end of the stretch straight north or south for a while, so
				// that it does not run across the land right behind a bridge end.
				var westNeighbour = westFirst ? previous : next;
				var eastNeighbour = westFirst ? next : previous;
				var westLead = Math.Abs(westNeighbour.Y - west.Y) > 3 ? Math.Sign(westNeighbour.Y - west.Y) : 0;
				var eastLead = Math.Abs(eastNeighbour.Y - east.Y) > 3 ? Math.Sign(eastNeighbour.Y - east.Y) : 0;
				var stretch = new List<Vector2>();
				if (westLead != 0)
					stretch.Add(west + new Vector2(0, westLead * Math.Min(LeadIn, Math.Abs(westNeighbour.Y - west.Y) - 2)));
				stretch.Add(west);
				stretch.Add(east);
				if (eastLead != 0)
					stretch.Add(east + new Vector2(0, eastLead * Math.Min(LeadIn, Math.Abs(eastNeighbour.Y - east.Y) - 2)));
				if (!westFirst)
					stretch.Reverse();

				var newPath = new List<Vector2>();
				var newProtected = new HashSet<int>();
				foreach (var i in before)
				{
					if (river.Protected.Contains(i))
						newProtected.Add(newPath.Count);
					newPath.Add(path[i]);
				}

				foreach (var p in stretch)
				{
					// A lead-in can coincide with the neighbouring point.
					if (newPath.Count > 0 && (newPath[^1] - p).Length() < 0.5f)
						continue;

					newProtected.Add(newPath.Count);
					newPath.Add(p);
				}

				foreach (var i in after)
				{
					if ((newPath[^1] - path[i]).Length() < 0.5f)
						continue;

					if (river.Protected.Contains(i))
						newProtected.Add(newPath.Count);
					newPath.Add(path[i]);
				}

				river.Path = newPath;
				river.Protected = newProtected;
			}

			static float SegmentDistance(Vector2 p, Vector2 a, Vector2 b)
			{
				var ab = b - a;
				var lengthSquared = ab.LengthSquared();
				var t = lengthSquared > 0 ? Vector2.Dot(p - a, ab) / lengthSquared : 0;
				t = Math.Clamp(t, 0, 1);
				return (p - (a + ab * t)).Length();
			}

			/// <summary>
			/// Distance from a point to a path, which side of the path it is on (negative is left of
			/// the direction of travel), and whether it lies past one of the two ends of the path.
			/// </summary>
			static (float Distance, int Side, bool BeyondEnd) Nearest(Vector2 p, List<Vector2> path)
			{
				var best = (Distance: float.MaxValue, Side: 0, BeyondEnd: false);
				for (var i = 0; i < path.Count - 1; i++)
				{
					var ab = path[i + 1] - path[i];
					var t = Vector2.Dot(p - path[i], ab) / ab.LengthSquared();
					var distance = (p - (path[i] + ab * Math.Clamp(t, 0, 1))).Length();
					if (distance >= best.Distance)
						continue;

					var cross = ab.X * (p.Y - path[i].Y) - ab.Y * (p.X - path[i].X);
					best = (distance, -Math.Sign(cross), (i == 0 && t < 0) || (i == path.Count - 2 && t > 1));
				}

				return best;
			}

			static float PathDistance(Vector2 p, List<Vector2> path)
			{
				var best = float.MaxValue;
				for (var i = 0; i < path.Count - 1; i++)
					best = Math.Min(best, SegmentDistance(p, path[i], path[i + 1]));
				return best;
			}

			void PlanWater()
			{
				// Rivers that reach the edge of the layout continue through the map border.
				foreach (var river in layout.Water)
				{
					var path = river.Path;
					if (NearEdge(path[0]))
						path[0] += (path[0] - path[1]) * (8 / (path[0] - path[1]).Length());
					if (NearEdge(path[^1]))
						path[^1] += (path[^1] - path[^2]) * (8 / (path[^1] - path[^2]).Length());
				}

				SeparateLakes();

				water = new Matrix<bool>(width, height);
				for (var y = 0; y < height; y++)
				{
					for (var x = 0; x < width; x++)
					{
						var p = new Vector2(x + 0.5f, y + 0.5f);
						var wet = layout.Water.Any(w => PathDistance(p, w.Path) < w.HalfWidth) || layout.Sea.Any(s => s.Contains(p));
						foreach (var lake in layout.Lakes)
						{
							var dx = (p.X - lake.Center.X) / lake.Radius.X;
							var dy = (p.Y - lake.Center.Y) / lake.Radius.Y;
							wet |= dx * dx + dy * dy <= 1;
						}

						water[x, y] = wet;
					}
				}

				// Remove slivers that the shore templates cannot follow:
				// land narrower than 4 cells becomes water, then water narrower than 3 becomes land.
				water = Open(water.Map(w => !w), 4).Map(l => !l);
				water = Open(water, 3);

				// Exact straight banks around each bridge.
				foreach (var c in layout.Crossings)
				{
					FillPlan(c.Cx - 1, c.NorthLine, c.Bx + 6, c.SouthLine, true);
					FillPlan(c.Bx - 1, c.NorthLine - 4, c.Bx + 6, c.NorthLine, false);
					FillPlan(c.Cx - 1, c.SouthLine, c.Cx + 6, c.SouthLine + 4, false);
				}
			}

			/// <summary>
			/// Shores need a few cells of land between two bodies of water. Move each lake away
			/// from the rivers and the lakes before it until there is room, and pull back the
			/// loose end of a river that stops too close to a lake.
			/// </summary>
			void SeparateLakes()
			{
				const float MinimumLand = 4.6f;

				static IEnumerable<Vector2> Outline(Lake lake)
				{
					for (var i = 0; i < 32; i++)
					{
						var angle = i * MathF.PI / 16;
						yield return lake.Center + new Vector2(lake.Radius.X * MathF.Cos(angle), lake.Radius.Y * MathF.Sin(angle));
					}
				}

				static Vector2 Closest(Vector2 p, Vector2 a, Vector2 b)
				{
					var ab = b - a;
					var t = ab.LengthSquared() > 0 ? Math.Clamp(Vector2.Dot(p - a, ab) / ab.LengthSquared(), 0, 1) : 0;
					return a + ab * t;
				}

				for (var l = 0; l < layout.Lakes.Count; l++)
				{
					var lake = layout.Lakes[l];

					// A little larger than drawn, so that the shore templates fit around it.
					lake.Radius += new Vector2(0.5f, 0.5f);
					for (var iteration = 0; iteration < 60; iteration++)
					{
						var worst = MinimumLand;
						var away = Vector2.Zero;
						foreach (var p in Outline(lake))
						{
							foreach (var river in layout.Water)
								for (var i = 0; i < river.Path.Count - 1; i++)
								{
									var fromRiver = p - Closest(p, river.Path[i], river.Path[i + 1]);
									var gap = fromRiver.Length() - river.HalfWidth;
									if (gap < worst)
									{
										worst = gap;
										away = Vector2.Normalize(lake.Center - Closest(lake.Center, river.Path[i], river.Path[i + 1]));
									}
								}

							foreach (var other in layout.Lakes.Take(l))
								foreach (var q in Outline(other))
									if ((p - q).Length() < worst)
									{
										worst = (p - q).Length();
										away = Vector2.Normalize(lake.Center - other.Center);
									}
						}

						if (worst >= MinimumLand)
							break;

						lake.Center += away * 0.5f;
					}
				}

				foreach (var river in layout.Water)
				{
					var path = river.Path;
					if (NearEdge(path[^1]))
						continue;

					bool TooClose() => layout.Lakes.Any(lake => Outline(lake).Any(p => (p - path[^1]).Length() - river.HalfWidth < MinimumLand));
					while (TooClose() && (path[^1] - path[^2]).Length() > 2)
						path[^1] += Vector2.Normalize(path[^2] - path[^1]);
				}
			}

			bool NearEdge(Vector2 p)
			{
				return p.X < Border + 1.5f || p.Y < Border + 1.5f || p.X > width - Border - 1.5f || p.Y > height - Border - 1.5f;
			}

			void FillPlan(int left, int top, int right, int bottom, bool value)
			{
				for (var y = top; y < bottom; y++)
					for (var x = left; x < right; x++)
						if (InMap(x, y))
							water[x, y] = value;
			}

			/// <summary>Keep only the cells covered by a size x size window that lies fully inside the input.</summary>
			static Matrix<bool> Open(Matrix<bool> input, int size)
			{
				var output = new Matrix<bool>(input.Size);
				for (var y = 1 - size; y < input.Size.Y; y++)
				{
					for (var x = 1 - size; x < input.Size.X; x++)
					{
						var all = true;
						for (var dy = 0; dy < size && all; dy++)
							for (var dx = 0; dx < size && all; dx++)
								all = input[input.ClampXY(new int2(x + dx, y + dy))];

						if (!all)
							continue;

						for (var dy = 0; dy < size; dy++)
							for (var dx = 0; dx < size; dx++)
								if (input.ContainsXY(x + dx, y + dy))
									output[x + dx, y + dy] = true;
					}
				}

				return output;
			}

			#endregion

			#region Shores and water

			void PaintShoresAndWater()
			{
				// Shore lines follow cell corners and keep the land on their right-hand side.
				var land = water.Map(w => !w);
				var paths = CellLayerUtils.FromMatrixPoints(MatrixUtils.BordersToPoints(land), Map.Tiles).ToList();

				// Cut the shore lines where the bridge shore pieces go, remembering which way the line runs there.
				var cutStarts = new Dictionary<CPos, Direction>();
				var cutEnds = new Dictionary<CPos, Direction>();
				foreach (var c in layout.Crossings)
				{
					var northFrom = new CPos(c.Bx + 5, c.NorthLine);
					var northTo = new CPos(c.Bx, c.NorthLine);
					CutPath(paths, northFrom, northTo, c.Name);
					cutEnds[northFrom] = Direction.L;
					cutStarts[northTo] = Direction.L;

					var southFrom = new CPos(c.Cx, c.SouthLine);
					var southTo = new CPos(c.Cx + 5, c.SouthLine);
					CutPath(paths, southFrom, southTo, c.Name);
					cutEnds[southFrom] = Direction.R;
					cutStarts[southTo] = Direction.R;
				}

				var covered = new Matrix<bool>(width, height);
				var tilings = new List<MultiBrush>();
				var segments = TilingPath.PermittedSegments.FromType(brushes, ["Beach"]);
				foreach (var points in paths.Where(p => p.Length >= 2))
				{
					MultiBrush tiling = null;
					for (var deviation = 1; deviation <= 3 && tiling == null; deviation++)
					{
						TilingPath path;
						if (points[0] == points[^1])
							path = TilingPath.QuickCreate(Map, brushes, points, deviation, "Beach", "Beach");
						else
						{
							path = new TilingPath(Map, points, deviation, "Beach", "Beach", segments);
							if (cutStarts.TryGetValue(points[0], out var startDirection))
								path.Start = new TilingPath.Terminal("Beach", startDirection);

							if (cutEnds.TryGetValue(points[^1], out var endDirection))
								path.End = new TilingPath.Terminal("Beach", endDirection);
							else
								path.SetAutoEndDeviation();

							path.ExtendEdge(4);
						}

						tiling = path.Tile(shoreRandom);
					}

					if (tiling == null)
						throw new InvalidOperationException(
							$"Could not fit shore templates from {points[0]} to {points[^1]} ({points.Length} points)");

					var overlaps = 0;
					foreach (var cvec in tiling.Shape)
					{
						var cell = CPos.Zero + cvec;
						if (!InMap(cell))
							continue;

						if (covered[cell.X, cell.Y])
							overlaps++;
						covered[cell.X, cell.Y] = true;
					}

					if (overlaps > 0)
						warnings.Add($"Shore from {points[0]} to {points[^1]} overlaps another shore on {overlaps} cells");

					tilings.Add(tiling);
					terraformer.PaintTiling(tileRandom, tiling);
				}

				// Everything the shore templates left untouched is open water or land, depending
				// on which side of the nearest laid shore line it is.
				var sides = terraformer.InsideOutside(tilings, Terraformer.Side.In);
				foreach (var mpos in Map.AllCells.MapCoords)
					if (sides[mpos] == Terraformer.Side.Out)
						Map.Tiles[mpos] = terraformer.PickTile(tileRandom, waterTile);

				foreach (var c in layout.Crossings)
					PaintBridge(c);
			}

			/// <summary>A cliff along the edge of each outlined piece of low ground. Nothing on the ground crosses it.</summary>
			void PaintCliffs()
			{
				if (layout.Cliffs.Count == 0)
					return;

				var high = new Matrix<bool>(width, height);
				for (var y = 0; y < height; y++)
					for (var x = 0; x < width; x++)
						high[x, y] = !layout.Cliffs.Any(c => c.Contains(new Vector2(x + 0.5f, y + 0.5f)));

				foreach (var points in CellLayerUtils.FromMatrixPoints(MatrixUtils.BordersToPoints(high), Map.Tiles).Where(p => p.Length >= 2))
				{
					MultiBrush tiling = null;
					for (var deviation = 1; deviation <= 3 && tiling == null; deviation++)
						tiling = TilingPath.QuickCreate(Map, brushes, points, deviation, "Cliff", "Clear").ExtendEdge(4).Tile(shoreRandom);

					if (tiling == null)
						throw new InvalidOperationException(
							$"Could not fit cliff templates from {points[0]} to {points[^1]} ({points.Length} points)");

					terraformer.PaintTiling(tileRandom, tiling);
				}
			}

			/// <summary>
			/// Boulders mark a ridge or broken ground. No two touch, so they never join into a wall:
			/// a ridge in the desert is a low swell that armies walk over.
			/// </summary>
			void PaintRocks()
			{
				if (layout.Rocks.Count == 0)
					return;

				var boulders = terrainInfo.MultiBrushCollections["Obstructions"]
					.Where(b => b.Actors.Length == 0 && b.Tiles.Length == 0 && b.Templates.Length == 1)
					.Select(b => terrainInfo.Templates[b.Templates[0].Type])
					.Where(t => t.Size == new int2(1, 1) && !t.PickAny)
					.Select(t => t.Id)
					.Distinct()
					.Where(id => terrainInfo.TerrainTypes[terrainInfo.GetTerrainIndex(new TerrainTile(id, 0))].Type == "Rock")
					.ToArray();

				foreach (var area in layout.Rocks)
				{
					var cells = new List<CPos>();
					for (var y = Border + 1; y < height - Border - 1; y++)
						for (var x = Border + 1; x < width - Border - 1; x++)
						{
							var p = new Vector2(x + 0.5f, y + 0.5f);
							var inside = area.Path != null ? PathDistance(p, area.Path) < area.Band : area.Area.Contains(p);
							if (inside && IsPlain(x, y) && !InKeepClear(x, y))
								cells.Add(new CPos(x, y));
						}

					var wanted = (int)(cells.Count * area.Density);
					var placed = 0;
					for (var i = 0; i < wanted * 4 && placed < wanted && cells.Count > 0; i++)
					{
						var cell = cells[rockRandom.Next(cells.Count)];
						var free = true;
						for (var dy = -1; dy <= 1 && free; dy++)
							for (var dx = -1; dx <= 1 && free; dx++)
								free = IsPlain(cell.X + dx, cell.Y + dy);

						if (!free)
							continue;

						Map.Tiles[new MPos(cell.X, cell.Y)] = new TerrainTile(boulders[rockRandom.Next(boulders.Length)], 0);
						placed++;
					}

					Console.WriteLine($"Rocks: {area.Name}: {placed} placed ({cells.Count} cells, density {area.Density})");
				}
			}

			static void CutPath(List<CPos[]> paths, CPos from, CPos to, string name)
			{
				var steps = Math.Abs(to.X - from.X) + Math.Abs(to.Y - from.Y);
				var step = new CVec(Math.Sign(to.X - from.X), Math.Sign(to.Y - from.Y));
				for (var p = 0; p < paths.Count; p++)
				{
					var points = paths[p];
					var isLoop = points[0] == points[^1];
					var count = isLoop ? points.Length - 1 : points.Length;
					var i = Array.IndexOf(points, from, 0, count);
					if (i < 0)
						continue;

					for (var s = 1; s <= steps; s++)
					{
						var index = isLoop ? (i + s) % count : i + s;
						if (index >= count || points[index] != from + step * s)
							throw new InvalidOperationException($"The shore at {name} is not straight between {from} and {to}");
					}

					if (isLoop)
					{
						var j = (i + steps) % count;
						paths[p] = Enumerable.Range(0, count - steps + 1).Select(k => points[(j + k) % count]).ToArray();
					}
					else
					{
						paths[p] = points[..(i + 1)];
						paths.Add(points[(i + steps)..]);
					}

					return;
				}

				throw new InvalidOperationException($"No shore passes through {from} at {name}");
			}

			void PaintTemplate(ushort id, int left, int top, List<CPos> bridgeCells)
			{
				var template = terrainInfo.Templates[id];
				for (var i = 0; i < template.Size.X * template.Size.Y; i++)
				{
					if (template[i] == null)
						continue;

					var x = left + i % template.Size.X;
					var y = top + i / template.Size.X;
					Map.Tiles[new MPos(x, y)] = new TerrainTile(id, (byte)i);
					if (TerrainType(x, y) == "Bridge")
						bridgeCells.Add(new CPos(x, y));
				}
			}

			/// <summary>
			/// Paints a long bridge the way the original maps lay it out. LegacyBridgeLayer turns
			/// these templates into BR1, BR2 and BR3 actors (with their huts) when a game starts.
			/// </summary>
			void PaintBridge(Crossing c)
			{
				PaintTemplate(NorthShoreFiller, c.Bx, c.By, c.BridgeCells);
				PaintTemplate(NorthShoreBridge, c.Bx, c.By, c.BridgeCells);
				for (var k = 1; k <= c.Spans; k++)
					PaintTemplate(MiddleBridge, c.Bx - k, c.By + 1 + k, c.BridgeCells);

				PaintTemplate(SouthShoreBridge, c.Cx, c.Cy, c.BridgeCells);
				PaintTemplate(SouthShoreFiller, c.Cx, c.Cy + 2, c.BridgeCells);
			}

			#endregion

			#region Roads

			/// <summary>Chebyshev distance from each cell to the nearest cell that is not plain grass, capped.</summary>
			Matrix<int> Clearance()
			{
				const int Cap = 12;
				var clearance = new Matrix<int>(width, height).Fill(Cap);
				var queue = new Queue<CPos>();
				for (var y = 0; y < height; y++)
					for (var x = 0; x < width; x++)
						if (!IsPlain(x, y) || (treeBlocked != null && treeBlocked[x, y]))
						{
							clearance[x, y] = 0;
							queue.Enqueue(new CPos(x, y));
						}

				while (queue.Count > 0)
				{
					var cell = queue.Dequeue();
					var next = clearance[cell.X, cell.Y] + 1;
					foreach (var d in Spread8)
					{
						var n = cell + d;
						if (InMap(n) && clearance[n.X, n.Y] > next)
						{
							clearance[n.X, n.Y] = next;
							queue.Enqueue(n);
						}
					}
				}

				return clearance;
			}

			/// <summary>Clearance of a cell corner: the smallest clearance of the cells that touch it.</summary>
			int CornerClearance(Matrix<int> clearance, CPos corner)
			{
				var best = int.MaxValue;
				for (var dy = -1; dy <= 0; dy++)
					for (var dx = -1; dx <= 0; dx++)
						if (InMap(corner.X + dx, corner.Y + dy))
							best = Math.Min(best, clearance[corner.X + dx, corner.Y + dy]);
				return best;
			}

			/// <summary>Label the connected areas of plain grass, to tell which bank a road point is on.</summary>
			Matrix<int> LabelPlainLand()
			{
				var labels = new Matrix<int>(width, height).Fill(-1);
				var count = 0;
				for (var y = 0; y < height; y++)
					for (var x = 0; x < width; x++)
					{
						if (labels[x, y] != -1 || !IsPlain(x, y))
							continue;

						var queue = new Queue<CPos>();
						labels[x, y] = count;
						queue.Enqueue(new CPos(x, y));
						while (queue.Count > 0)
						{
							var cell = queue.Dequeue();
							foreach (var d in Spread4)
							{
								var n = cell + d;
								if (InMap(n) && labels[n.X, n.Y] == -1 && IsPlain(n.X, n.Y))
								{
									labels[n.X, n.Y] = count;
									queue.Enqueue(n);
								}
							}
						}

						count++;
					}

				return labels;
			}

			sealed class RoadNode
			{
				public CPos Point;
				public Crossing Crossing;
				public bool AtEdge;
			}

			// Roads keep the paved cells on the left of their direction of travel, so the line
			// that leaves a bridge end and the line that arrives at it differ by one cell.
			static CPos[] Stub(Crossing c, bool north, bool leaving)
			{
				var stub = new CPos[StubLength + 1];
				for (var i = 0; i <= StubLength; i++)
				{
					if (north)
						stub[i] = leaving ? new CPos(c.Bx + 4, c.By - i) : new CPos(c.Bx + 3, c.By - StubLength + i);
					else
						stub[i] = leaving ? new CPos(c.Cx, c.Cy + 3 + i) : new CPos(c.Cx + 1, c.Cy + 3 + StubLength - i);
				}

				return stub;
			}

			void PaintRoads()
			{
				var labels = LabelPlainLand();

				// Loose ends are placed by the terrain alone, so that roads meant to meet still end near each other.
				var clearance = Clearance();
				foreach (var road in layout.Roads)
				{
					var nodes = road.Path.ConvertAll(p =>
					{
						var crossing = layout.Crossings.FirstOrDefault(c => (c.At - p).Length() < 1.5f);
						var node = new RoadNode { Crossing = crossing };
						if (crossing == null)
						{
							node.AtEdge = NearEdge(p);
							node.Point = node.AtEdge ? ToEdge(p) : SnapToClearLand(clearance, p);
						}

						return node;
					});

					var leg = new List<RoadNode>();
					var legIndex = 0;
					foreach (var node in nodes)
					{
						leg.Add(node);
						if (node.Crossing != null && leg.Count > 1)
						{
							PaintRoadLeg($"{road.Name} #{++legIndex}", leg, labels, Clearance());
							leg = [node];
						}
					}

					if (leg.Count > 1)
						PaintRoadLeg($"{road.Name} #{++legIndex}", leg, labels, Clearance());
				}
			}

			CPos ToEdge(Vector2 p)
			{
				var x = (int)Math.Round(p.X);
				var y = (int)Math.Round(p.Y);
				if (p.Y > height - Border - 1.5f)
					return new CPos(x, height);
				if (p.Y < Border + 1.5f)
					return new CPos(x, 0);
				return p.X < Border + 1.5f ? new CPos(0, y) : new CPos(width, y);
			}

			CPos SnapToClearLand(Matrix<int> clearance, Vector2 p)
			{
				var origin = new CPos((int)Math.Round(p.X), (int)Math.Round(p.Y));
				for (var wanted = 6; wanted >= 1; wanted--)
				{
					CPos? best = null;
					var bestDistance = int.MaxValue;
					for (var dy = -12; dy <= 12; dy++)
						for (var dx = -12; dx <= 12; dx++)
						{
							var corner = origin + new CVec(dx, dy);
							var distance = dx * dx + dy * dy;
							if (corner.X < 2 || corner.Y < 2 || corner.X > width - 2 || corner.Y > height - 2 || distance >= bestDistance)
								continue;

							if (CornerClearance(clearance, corner) >= wanted)
							{
								best = corner;
								bestDistance = distance;
							}
						}

					if (best != null)
						return best.Value;
				}

				return origin;
			}

			int Label(Matrix<int> labels, CPos corner)
			{
				for (var radius = 0; radius <= 3; radius++)
					for (var dy = -radius; dy <= radius; dy++)
						for (var dx = -radius; dx <= radius; dx++)
							if (InMap(corner.X + dx, corner.Y + dy) && labels[corner.X + dx, corner.Y + dy] >= 0)
								return labels[corner.X + dx, corner.Y + dy];
				return -1;
			}

			/// <summary>The corner points of one leg of a road, given which end of each bridge it uses.</summary>
			List<CPos> RoadLegPoints(List<RoadNode> leg, bool firstNorth, bool lastNorth, Matrix<int> clearance)
			{
				var first = leg[0];
				var last = leg[^1];
				var points = new List<CPos>();
				if (first.Crossing != null)
					points.AddRange(Stub(first.Crossing, firstNorth, true));
				else
					points.Add(first.Point);

				var endStub = last.Crossing != null ? Stub(last.Crossing, lastNorth, false) : null;
				for (var i = 1; i < leg.Count; i++)
				{
					var target = leg[i].Crossing != null ? endStub[0] : leg[i].Point;
					points.AddRange(Route(clearance, points[^1], target).Skip(1));
				}

				if (endStub != null)
					points.AddRange(endStub.Skip(1));

				// Remove any place where the route doubles back on itself.
				var seen = new Dictionary<CPos, int>();
				var simple = new List<CPos>();
				foreach (var p in points)
				{
					if (seen.TryGetValue(p, out var index))
					{
						for (var i = simple.Count - 1; i > index; i--)
						{
							seen.Remove(simple[i]);
							simple.RemoveAt(i);
						}
					}
					else
					{
						seen[p] = simple.Count;
						simple.Add(p);
					}
				}

				return simple;
			}

			void PaintRoadLeg(string name, List<RoadNode> leg, Matrix<int> labels, Matrix<int> clearance)
			{
				var first = leg[0];
				var last = leg[^1];

				// Decide which end of each bridge this leg uses: the ends must be on the same bank
				// as the rest of the leg, and among those the shortest route wins.
				var freeLabels = leg.Where(n => n.Crossing == null && !n.AtEdge).Select(n => Label(labels, n.Point));
				int HeadLabel(Crossing c, bool north) => Label(labels, north ? new CPos(c.Bx + 3, c.By - 2) : new CPos(c.Cx, c.Cy + 4));
				List<CPos> simple = null;
				var firstNorth = true;
				var lastNorth = true;
				var bestScore = int.MaxValue;
				foreach (var a in first.Crossing != null ? new[] { true, false } : [true])
					foreach (var b in last.Crossing != null ? new[] { true, false } : [true])
					{
						var banks = freeLabels.ToHashSet();
						if (first.Crossing != null)
							banks.Add(HeadLabel(first.Crossing, a));
						if (last.Crossing != null)
							banks.Add(HeadLabel(last.Crossing, b));

						var candidate = RoadLegPoints(leg, a, b, clearance);

						// A river that begins inside the map has both banks in one piece of land, so the banks
						// cannot tell the ends of its bridges apart: a leg that fords the river loses instead.
						var wet = candidate.Count(p => InMap(p) && TerrainType(p.X, p.Y) is "Water" or "River");
						var score = candidate.Count + 100000 * (banks.Count - 1) + 100000 * wet;
						if (score < bestScore)
						{
							bestScore = score;
							simple = candidate;
							firstNorth = a;
							lastNorth = b;
						}
					}

				// Stop short of other roads and shores at loose ends.
				if (first.Crossing == null && !first.AtEdge)
					while (simple.Count > 8 && CornerClearance(clearance, simple[0]) < 3)
						simple.RemoveAt(0);

				if (last.Crossing == null && !last.AtEdge)
					while (simple.Count > 8 && CornerClearance(clearance, simple[^1]) < 3)
						simple.RemoveAt(simple.Count - 1);

				if (simple.Count < 8)
				{
					warnings.Add($"Road {name} is too short to paint");
					return;
				}

				var startType = first.Crossing != null ? "Road.Main" : "Clear";
				var endType = last.Crossing != null ? "Road.Main" : "Clear";
				var segments = TilingPath.PermittedSegments.FromTypes(brushes, [startType], ["Road"], [endType]);
				MultiBrush tiling = null;
				for (var deviation = 2; deviation <= 4 && tiling == null; deviation++)
				{
					var path = new TilingPath(Map, simple.ToArray(), deviation, startType, endType, segments);
					if (first.Crossing != null)
						path.Start = new TilingPath.Terminal(startType, firstNorth ? Direction.U : Direction.D);

					if (last.Crossing != null)
						path.End = new TilingPath.Terminal(endType, lastNorth ? Direction.D : Direction.U);
					else
						path.SetAutoEndDeviation();

					path.ExtendEdge(4);
					tiling = path.Tile(roadRandom);
				}

				if (tiling == null)
				{
					warnings.Add($"Road {name}: could not fit road templates from {simple[0]} to {simple[^1]}");
					return;
				}

				// Road templates carry grass around the paved cells. Where that grass would replace
				// a shore, a bridge or another road, keep what was there.
				var kept = tiling.Shape
					.Select(v => CPos.Zero + v)
					.Where(c => InMap(c) && !IsPlain(c.X, c.Y))
					.ToDictionary(c => c, c => Tile(c.X, c.Y));

				terraformer.PaintTiling(tileRandom, tiling);

				var conflicts = new List<string>();
				foreach (var (cell, tile) in kept)
				{
					if (TerrainType(cell.X, cell.Y) == "Road")
					{
						var before = terrainInfo.TerrainTypes[terrainInfo.GetTerrainIndex(tile)].Type;
						conflicts.Add($"{before} at {cell}");
					}
					else
						Map.Tiles[new MPos(cell.X, cell.Y)] = tile;
				}

				if (conflicts.Count > 0)
					warnings.Add($"Road {name} paved {conflicts.Count} cells that were not plain grass: {string.Join(", ", conflicts)}");
			}

			static readonly CVec[] Compass =
			[
				new(1, 0), new(1, 1), new(0, 1), new(-1, 1), new(-1, 0), new(-1, -1), new(0, -1), new(1, -1)
			];

			/// <summary>
			/// Cheapest route along cell corners that stays clear of water and other roads.
			/// It moves in 8 directions and pays for every turn, which gives the long straight and
			/// 45 degree runs that the road templates are drawn for. Diagonal moves are returned
			/// as two unit steps, as the tiling code expects.
			/// </summary>
			List<CPos> Route(Matrix<int> clearance, CPos from, CPos to)
			{
				var size = new int2(width + 1, height + 1);
				var cells = size.X * size.Y;
				var cost = new float[cells * 8];
				var parent = new int[cells * 8];
				Array.Fill(cost, float.MaxValue);
				Array.Fill(parent, -1);
				var queue = new System.Collections.Generic.PriorityQueue<int, float>();

				float Heuristic(int x, int y)
				{
					var dx = Math.Abs(x - to.X);
					var dy = Math.Abs(y - to.Y);
					return Math.Max(dx, dy) + 0.4142f * Math.Min(dx, dy);
				}

				float Penalty(int x, int y)
				{
					var c = CornerClearance(clearance, new CPos(x, y));
					return c < 4 ? 40f : c < 5 ? 3f : c < 6 ? 0.5f : 0f;
				}

				for (var d = 0; d < 8; d++)
				{
					var state = (from.Y * size.X + from.X) * 8 + d;
					cost[state] = 0;
					queue.Enqueue(state, Heuristic(from.X, from.Y));
				}

				var end = -1;
				while (queue.TryDequeue(out var state, out var priority))
				{
					var direction = state % 8;
					var x = state / 8 % size.X;
					var y = state / 8 / size.X;
					if (priority > cost[state] + Heuristic(x, y) + 0.001f)
						continue;

					if (x == to.X && y == to.Y)
					{
						end = state;
						break;
					}

					for (var d = 0; d < 8; d++)
					{
						var nx = x + Compass[d].X;
						var ny = y + Compass[d].Y;
						if (nx < 0 || ny < 0 || nx >= size.X || ny >= size.Y)
							continue;

						var turn = Math.Min(Math.Abs(d - direction), 8 - Math.Abs(d - direction));
						if (turn > 2)
							continue;

						var diagonal = d % 2 == 1;
						var step = diagonal ? 1.4142f : 1f;
						var penalty = Penalty(nx, ny);
						if (diagonal)
							penalty = Math.Max(penalty, Penalty(x, ny));

						var newCost = cost[state] + step * (1 + penalty) + turn * 2.5f;
						var next = (ny * size.X + nx) * 8 + d;
						if (newCost < cost[next])
						{
							cost[next] = newCost;
							parent[next] = state;
							queue.Enqueue(next, newCost + Heuristic(nx, ny));
						}
					}
				}

				var route = new List<CPos>();
				for (var state = end; state != -1; state = parent[state])
				{
					var corner = new CPos(state / 8 % size.X, state / 8 / size.X);
					if (route.Count > 0 && route[^1].X != corner.X && route[^1].Y != corner.Y)
						route.Add(new CPos(corner.X, route[^1].Y));

					route.Add(corner);
				}

				route.Reverse();
				return route;
			}

			#endregion

			#region Debris and trees

			bool InKeepClear(int x, int y) => layout.KeepClear.Any(r => r.Contains(x, y));
			bool InPlayableArea(int x, int y) => x >= Border + 1 && y >= Border + 1 && x < width - Border - 1 && y < height - Border - 1;

			void PaintDebris()
			{
				// The single-cell land debris that the tileset lists for the map generators.
				var debris = terrainInfo.MultiBrushCollections["Obstructions"]
					.Where(b => b.Actors.Length == 0 && b.Tiles.Length == 0 && b.Templates.Length == 1)
					.Select(b => terrainInfo.Templates[b.Templates[0].Type])
					.Where(t => t.Size == new int2(1, 1) && !t.PickAny)
					.Select(t => t.Id)
					.Distinct()
					.ToArray();
				if (debris.Length == 0)
					return;

				var clearance = Clearance();
				var attempts = layout.Size.Width * layout.Size.Height / 600;
				for (var i = 0; i < attempts; i++)
				{
					var x = debrisRandom.Next(Border, width - Border);
					var y = debrisRandom.Next(Border, height - Border);
					var id = debris[debrisRandom.Next(debris.Length)];
					if (!InPlayableArea(x, y) || InKeepClear(x, y) || clearance[x, y] < 4)
						continue;

					Map.Tiles[new MPos(x, y)] = new TerrainTile(id, 0);

					// Keep later debris away from this one.
					for (var dy = -3; dy <= 3; dy++)
						for (var dx = -3; dx <= 3; dx++)
							if (InMap(x + dx, y + dy))
								clearance[x + dx, y + dy] = 0;
				}
			}

			CVec[] TreeFootprint(string type)
			{
				if (!treeFootprints.TryGetValue(type, out var footprint))
				{
					var building = Map.Rules.Actors[type].TraitInfo<BuildingInfo>();
					footprint = building.OccupiedTiles(CPos.Zero).Select(c => c - CPos.Zero).ToArray();
					treeFootprints[type] = footprint;
				}

				return footprint;
			}

			/// <summary>
			/// A tree is only placed where every cell around its trunk is plain grass with no
			/// other tree next to it, so trees never join into a wall or block a road or shore.
			/// </summary>
			bool TryPlaceTree(string type, CPos trunk)
			{
				var footprint = TreeFootprint(type);
				var location = trunk - footprint[0];
				foreach (var offset in footprint)
				{
					var cell = location + offset;
					for (var dy = -1; dy <= 1; dy++)
						for (var dx = -1; dx <= 1; dx++)
						{
							var x = cell.X + dx;
							var y = cell.Y + dy;
							if (!InPlayableArea(x, y) || !IsPlain(x, y) || treeBlocked[x, y] || InKeepClear(x, y))
								return false;
						}
				}

				foreach (var offset in footprint)
					treeBlocked[location.X + offset.X, location.Y + offset.Y] = true;

				actors.Add((type, location));
				return true;
			}

			void PlaceTrees()
			{
				treeBlocked = new Matrix<bool>(width, height);
				foreach (var area in layout.Trees)
				{
					var river = area.Along != null ? layout.Water.First(w => w.Name == area.Along) : null;
					var cells = new List<CPos>();
					for (var y = Border; y < height - Border; y++)
						for (var x = Border; x < width - Border; x++)
						{
							if (!IsPlain(x, y) || InKeepClear(x, y))
								continue;

							// Shore templates take about two cells beside the water.
							var inside = river != null
								? PathDistance(new Vector2(x + 0.5f, y + 0.5f), river.Path) < river.HalfWidth + 2 + area.Band
								: area.Area.Contains(x - Border, y - Border) || area.Area.Contains(x, y);
							if (inside)
								cells.Add(new CPos(x, y));
						}

					var wanted = (int)(cells.Count * area.Density);
					var placed = 0;
					for (var i = 0; i < wanted * 3 && placed < wanted && cells.Count > 0; i++)
					{
						var clump = area.Clumps > 0 ? treeRandom.Next(100) < area.Clumps : river != null && treeRandom.Next(8) == 0;
						var types = desert ? (clump ? DesertTreeClumps : DesertTrees) : clump ? TreeClumps : SingleTrees;
						if (TryPlaceTree(types[treeRandom.Next(types.Length)], cells[treeRandom.Next(cells.Count)]))
							placed++;
					}

					Console.WriteLine($"Trees: {area.Name}: {placed} placed ({cells.Count} cells, density {area.Density})");
				}
			}

			#endregion

			#region Checks and output

			HashSet<string> PassableTerrain(params string[] locomotors)
			{
				HashSet<string> result = null;
				foreach (var info in Map.Rules.Actors[SystemActors.World].TraitInfos<LocomotorInfo>())
				{
					if (!locomotors.Contains(info.Name))
						continue;

					var types = info.TerrainSpeeds.Where(kv => kv.Value.Speed > 0).Select(kv => kv.Key).ToHashSet();
					if (result == null)
						result = types;
					else
						result.IntersectWith(types);
				}

				return result ?? [];
			}

			(Matrix<int> Labels, List<int> Sizes) Regions(Func<int, int, bool> passable, CVec[] spread)
			{
				var labels = new Matrix<int>(width, height).Fill(-1);
				var sizes = new List<int>();
				for (var y = Border; y < height - Border; y++)
					for (var x = Border; x < width - Border; x++)
					{
						if (labels[x, y] != -1 || !passable(x, y))
							continue;

						var size = 0;
						var queue = new Queue<CPos>();
						labels[x, y] = sizes.Count;
						queue.Enqueue(new CPos(x, y));
						while (queue.Count > 0)
						{
							var cell = queue.Dequeue();
							size++;
							foreach (var d in spread)
							{
								var n = cell + d;
								if (n.X < Border || n.Y < Border || n.X >= width - Border || n.Y >= height - Border)
									continue;

								if (labels[n.X, n.Y] == -1 && passable(n.X, n.Y))
								{
									labels[n.X, n.Y] = sizes.Count;
									queue.Enqueue(n);
								}
							}
						}

						sizes.Add(size);
					}

				return (labels, sizes);
			}

			int NearestRegion(Matrix<int> labels, Vector2 p)
			{
				var best = -1;
				var bestDistance = float.MaxValue;
				for (var y = Border; y < height - Border; y++)
					for (var x = Border; x < width - Border; x++)
					{
						var d = (new Vector2(x + 0.5f, y + 0.5f) - p).LengthSquared();
						if (labels[x, y] >= 0 && d < bestDistance)
						{
							best = labels[x, y];
							bestDistance = d;
						}
					}

				return best;
			}

			/// <summary>Print the passability report. Returns false if the map does not meet the requirements.</summary>
			public bool Report()
			{
				var ok = true;
				var ground = PassableTerrain("foot", "wheeled", "tracked");
				var naval = PassableTerrain("naval");
				Console.WriteLine();
				Console.WriteLine("=== Passability report (map cells, playable bounds only) ===");
				Console.WriteLine($"Ground terrain (foot, wheeled and tracked): {string.Join(", ", ground.Order())}");

				bool Ground(int x, int y) => ground.Contains(TerrainType(x, y)) && !treeBlocked[x, y];
				bool GroundNoBridges(int x, int y) => Ground(x, y) && TerrainType(x, y) != "Bridge";

				// Units move in 8 directions. Connections are claimed with the stricter 4 directions,
				// separations with all 8, so both statements are on the safe side.
				var (labels, sizes) = Regions(Ground, Spread4);
				var big = sizes.Select((size, id) => (size, id)).Where(r => r.size >= 200).OrderByDescending(r => r.size).ToList();
				var small = sizes.Where(size => size < 200).ToList();
				Console.WriteLine($"Ground regions: {sizes.Count} ({big.Count} large; {small.Count} pockets under 200 cells, " +
					$"{small.Sum()} cells in total, largest {small.DefaultIfEmpty(0).Max()})");
				foreach (var (size, id) in big)
					Console.WriteLine($"  region {id}: {size} cells");

				// The layout names places that armies must be able to walk between, and places cut off from them
				var references = layout.Joined.Concat(layout.Apart).ToArray();
				var referenceRegions = references.Select(r => NearestRegion(labels, r.At)).ToArray();
				for (var i = 0; i < references.Length; i++)
					Console.WriteLine($"  {references[i].Name}: region {referenceRegions[i]}");

				var joined = referenceRegions.Take(layout.Joined.Count).All(r => r == referenceRegions[0]);
				var apart = referenceRegions.Skip(layout.Joined.Count).All(r => r != referenceRegions[0]);
				Console.WriteLine($"Places that must be joined by land are in one region: {YesNo(joined)}");
				Console.WriteLine($"Places that must be cut off from them are in other regions: {YesNo(apart)}");
				ok &= joined && apart;

				var (dryLabels, _) = Regions(GroundNoBridges, Spread8);
				Console.WriteLine("Crossings:");
				foreach (var c in layout.Crossings)
				{
					// Walk from the north end to the south end using only this bridge's cells.
					var allowed = c.BridgeCells.Append(c.NorthEnd).Append(c.SouthEnd).ToHashSet();
					var reached = new HashSet<CPos> { c.NorthEnd };
					var queue = new Queue<CPos>(reached);
					while (queue.Count > 0)
					{
						var cell = queue.Dequeue();
						foreach (var d in Spread8)
							if (allowed.Contains(cell + d) && Ground((cell + d).X, (cell + d).Y) && reached.Add(cell + d))
								queue.Enqueue(cell + d);
					}

					var connects = reached.Contains(c.SouthEnd) && Ground(c.NorthEnd.X, c.NorthEnd.Y);
					var sameRegion = labels[c.NorthEnd.X, c.NorthEnd.Y] == referenceRegions[0] && labels[c.SouthEnd.X, c.SouthEnd.Y] == referenceRegions[0];
					var separated = dryLabels[c.NorthEnd.X, c.NorthEnd.Y] != dryLabels[c.SouthEnd.X, c.SouthEnd.Y];
					Console.WriteLine($"  {c.Name} ({c.River}): long bridge, {c.Spans} middle spans, north end {c.NorthEnd}, centre {c.Centre}, south end {c.SouthEnd}");
					Console.WriteLine($"    bridge connects its two ends: {YesNo(connects)}; both ends in the main land region: {YesNo(sameRegion)}; " +
						$"banks separated when the bridge is ignored: {(separated ? "yes" : "no (see Rivers below)")}");
					ok &= connects && sameRegion;

					// LegacyBridgeLayer joins the pieces of a long bridge through the offsets in the
					// Bridge trait of BR1, BR2 and BR3. Check that each piece finds its neighbour.
					var pieces = new List<(string Actor, CPos Origin)> { ("br1", new CPos(c.Bx, c.By)) };
					for (var k = 1; k <= c.Spans; k++)
						pieces.Add(("br3", new CPos(c.Bx - k, c.By + 1 + k)));

					pieces.Add(("br2", new CPos(c.Cx, c.Cy)));
					var linked = true;
					for (var i = 0; i < pieces.Count - 1; i++)
					{
						var north = Map.Rules.Actors[pieces[i].Actor].TraitInfo<BridgeInfo>();
						var south = Map.Rules.Actors[pieces[i + 1].Actor].TraitInfo<BridgeInfo>();
						var down = pieces[i].Origin + new CVec(north.SouthOffset[0], north.SouthOffset[1]);
						var up = pieces[i + 1].Origin + new CVec(south.NorthOffset[0], south.NorthOffset[1]);
						linked &= Tile(down.X, down.Y).Type == south.Template && Tile(up.X, up.Y).Type == north.Template;
					}

					Console.WriteLine($"    bridge pieces find their neighbours through the BR1/BR3/BR2 offsets: {YesNo(linked)} ({pieces.Count} pieces)");
					ok &= linked;
				}

				// Walk from the left bank of each river towards its right bank without using a
				// bridge and without going around an end of the river. Any cell reached on the far
				// side means there is a gap in the water somewhere along its length.
				Console.WriteLine("Rivers (bridges ignored, 8-direction flood from the left bank across the river):");
				foreach (var river in layout.Water)
				{
					var reach = river.HalfWidth + 3;
					var info = new Matrix<(float Distance, int Side, bool BeyondEnd)>(width, height);
					for (var y = 0; y < height; y++)
						for (var x = 0; x < width; x++)
							info[x, y] = Nearest(new Vector2(x + 0.5f, y + 0.5f), river.Path);

					bool InBand(int x, int y) => GroundNoBridges(x, y) && info[x, y].Distance < reach && !info[x, y].BeyondEnd;
					var reached = new HashSet<CPos>();
					var queue = new Queue<CPos>();
					for (var y = Border; y < height - Border; y++)
						for (var x = Border; x < width - Border; x++)
							if (InBand(x, y) && info[x, y].Side < 0 && info[x, y].Distance >= river.HalfWidth && reached.Add(new CPos(x, y)))
								queue.Enqueue(new CPos(x, y));

					while (queue.Count > 0)
					{
						var cell = queue.Dequeue();
						foreach (var d in Spread8)
						{
							var n = cell + d;
							if (n.X >= Border && n.Y >= Border && n.X < width - Border && n.Y < height - Border && InBand(n.X, n.Y) && reached.Add(n))
								queue.Enqueue(n);
						}
					}

					var across = reached.Where(c => info[c.X, c.Y].Side > 0 && info[c.X, c.Y].Distance >= 2).ToList();
					var crossings = layout.Crossings.Where(c => c.River == river.Name).ToList();
					var around = crossings.Any(c => dryLabels[c.NorthEnd.X, c.NorthEnd.Y] == dryLabels[c.SouthEnd.X, c.SouthEnd.Y]);
					Console.WriteLine($"  {river.Name}: crossings {crossings.Count}; far-bank cells reached without a bridge: {across.Count} " +
						$"{string.Join(" ", across.Take(10))}(searched {reached.Count} cells); " +
						$"an end that stops in the steppe can be walked around: {(around ? "yes" : "no")}");
					ok &= across.Count == 0;
				}

				// The Volga for boats.
				bool Water(int x, int y) => naval.Contains(TerrainType(x, y));
				var (waterLabels, waterSizes) = Regions(Water, Spread4);
				var volga = layout.Water.FirstOrDefault(w => w.Name == "Volga");
				if (volga != null)
				{
					var middle = volga.Path[volga.Path.Count / 2];
					var region = NearestRegion(waterLabels, middle);
					var east = width - Border - 1;
					var north = Enumerable.Range(Border, height - 2 * Border).Where(y => y < middle.Y && waterLabels[east, y] == region).ToList();
					var south = Enumerable.Range(Border, height - 2 * Border).Where(y => y > middle.Y && waterLabels[east, y] == region).ToList();
					Console.WriteLine($"Water regions: {waterSizes.Count}; the Volga is region {region} with {waterSizes[region]} cells");
					Console.WriteLine($"Volga reaches the east edge at its north end: {YesNo(north.Count > 0)} (rows {Range(north)}), " +
						$"and at its south end: {YesNo(south.Count > 0)} (rows {Range(south)})");

					// A 5x5 block of open water must be able to travel the whole length.
					bool Wide(int x, int y)
					{
						for (var dy = -2; dy <= 2; dy++)
							for (var dx = -2; dx <= 2; dx++)
								if (InMap(x + dx, y + dy) && waterLabels[x + dx, y + dy] != region && !(x + dx >= east + 1 && Water(x + dx, y + dy)))
									return false;
						return true;
					}

					var (wideLabels, _) = Regions(Wide, Spread4);
					var wideNorth = north.Select(y => wideLabels[east, y]).Where(l => l >= 0).ToHashSet();
					var wideSouth = south.Select(y => wideLabels[east, y]).Where(l => l >= 0).ToHashSet();
					var navigable = wideNorth.Overlaps(wideSouth);
					Console.WriteLine($"Volga is at least 5 clear water cells wide from end to end: {YesNo(navigable)}");
					ok &= north.Count > 0 && south.Count > 0 && navigable;
				}

				var beach = 0;
				for (var y = Border; y < height - Border; y++)
					for (var x = Border; x < width - Border; x++)
						if (TerrainType(x, y) == "Beach")
							beach++;

				// A clean shore never puts open water directly beside plain grass.
				var rawShore = new List<CPos>();
				for (var y = 1; y < height - 1; y++)
					for (var x = 1; x < width - 1; x++)
						if (Tile(x, y).Type == waterTile && Spread4.Any(d => IsPlain(x + d.X, y + d.Y)))
							rawShore.Add(new CPos(x, y));

				Console.WriteLine($"Open water cells directly beside plain grass (shore gaps): {rawShore.Count} {string.Join(" ", rawShore.Take(20))}");
				ok &= rawShore.Count == 0;

				Console.WriteLine($"Beach cells: {beach}; tree actors: {actors.Count}");
				Console.WriteLine($"Warnings: {warnings.Count}");
				foreach (var warning in warnings)
					Console.WriteLine($"  {warning}");

				return ok;
			}

			static string YesNo(bool value) => value ? "yes" : "NO";
			static string Range(List<int> values) => values.Count == 0 ? "none" : $"{values.Min()}-{values.Max()}";

			public string ActorYaml(int indent)
			{
				var tabs = new string('\t', indent);
				var sb = new StringBuilder();
				for (var i = 0; i < actors.Count; i++)
				{
					sb.Append(CultureInfo.InvariantCulture, $"{tabs}T{i}: {actors[i].Type}\n");
					sb.Append(CultureInfo.InvariantCulture, $"{tabs}\tOwner: Neutral\n");
					sb.Append(CultureInfo.InvariantCulture, $"{tabs}\tLocation: {actors[i].Location.X},{actors[i].Location.Y}\n");
				}

				return sb.ToString();
			}

			public string CrossingsJson()
			{
				static int[] Cell(CPos c) => [c.X, c.Y];
				var crossings = layout.Crossings.ConvertAll(c => new Dictionary<string, object>
				{
					["name"] = c.Name,
					["river"] = c.River,
					["type"] = "long bridge",
					["north"] = Cell(c.NorthEnd),
					["centre"] = Cell(c.Centre),
					["south"] = Cell(c.SouthEnd),
					["bridge_cells"] = c.BridgeCells.OrderBy(b => b.Y).ThenBy(b => b.X).Select(Cell).ToArray(),
				});

				var root = new Dictionary<string, object>
				{
					["comment"] = "Map cell coordinates (the one-cell border is included). Ground units cross from north over centre to south; " +
						"north and south are the land cells at the two ends of the bridge, centre and bridge_cells are on the bridge.",
					["crossings"] = crossings,
				};

				return JsonSerializer.Serialize(root, IndentedJson) + "\n";
			}

			public string PlaceholderMapYaml()
			{
				// Spawns on open ground west of the Don and between the Don and the Volga.
				var spawns = new[] { new Vector2(20 + Border, 60 + Border), new Vector2(100 + Border, 90 + Border) }
					.Select(p => SnapToClearLand(Clearance(), p))
					.ToArray();

				var sb = new StringBuilder();
				sb.Append(PlaceholderMarker + "\n");
				sb.Append("MapFormat: 12\n\nRequiresMod: ra\n\nTitle: " + PlaceholderTitle + "\n\nAuthor: Historia\n\n");
				sb.Append(CultureInfo.InvariantCulture, $"Tileset: {layout.Tileset}\n\nMapSize: {width},{height}\n\n");
				sb.Append(CultureInfo.InvariantCulture, $"Bounds: {Border},{Border},{layout.Size.Width},{layout.Size.Height}\n\n");
				sb.Append("Visibility: Lobby\n\nCategories: Conquest\n\n");
				sb.Append("Players:\n");
				sb.Append("\tPlayerReference@Neutral:\n\t\tName: Neutral\n\t\tOwnsWorld: True\n\t\tNonCombatant: True\n\t\tFaction: allies\n");
				sb.Append("\tPlayerReference@Creeps:\n\t\tName: Creeps\n\t\tNonCombatant: True\n\t\tFaction: Random\n\t\tEnemies: Multi0, Multi1\n");
				sb.Append("\tPlayerReference@Multi0:\n\t\tName: Multi0\n\t\tPlayable: True\n\t\tFaction: Random\n\t\tEnemies: Creeps\n");
				sb.Append("\tPlayerReference@Multi1:\n\t\tName: Multi1\n\t\tPlayable: True\n\t\tFaction: Random\n\t\tEnemies: Creeps\n");
				sb.Append("\nActors:\n");
				for (var i = 0; i < spawns.Length; i++)
					sb.Append(CultureInfo.InvariantCulture, $"\tSpawn{i}: mpspawn\n\t\tOwner: Neutral\n\t\tLocation: {spawns[i].X},{spawns[i].Y}\n");

				sb.Append(ActorYaml(1));
				return sb.ToString();
			}

			/// <summary>A picture with 4 pixels per cell, coloured by terrain type, with trees and the plan outline.</summary>
			public void SaveDebugImage(string path)
			{
				const int Scale = 4;
				var colors = new Dictionary<string, Color>
				{
					["Clear"] = Color.FromArgb(120, 150, 80),
					["Water"] = Color.FromArgb(50, 90, 170),
					["Beach"] = Color.FromArgb(225, 205, 140),
					["Rock"] = Color.FromArgb(90, 80, 70),
					["Road"] = Color.FromArgb(170, 160, 150),
					["Bridge"] = Color.FromArgb(230, 60, 60),
					["River"] = Color.FromArgb(20, 200, 220),
					["Rough"] = Color.FromArgb(150, 130, 90),
				};

				var data = new byte[width * Scale * height * Scale * 4];
				for (var y = 0; y < height; y++)
					for (var x = 0; x < width; x++)
					{
						var type = TerrainType(x, y);
						var color = treeBlocked[x, y] ? Color.FromArgb(20, 70, 20) : colors.GetValueOrDefault(type, Color.Magenta);
						if (type == "Clear" && Tile(x, y).Type != LandTile && !treeBlocked[x, y])
							color = Color.FromArgb(140, 165, 100);

						for (var py = 0; py < Scale; py++)
							for (var px = 0; px < Scale; px++)
							{
								var i = ((y * Scale + py) * width * Scale + x * Scale + px) * 4;
								data[i] = color.R;
								data[i + 1] = color.G;
								data[i + 2] = color.B;
								data[i + 3] = 255;
							}
					}

				new Png(data, SpriteFrameType.Rgba32, width * Scale, height * Scale).Save(path);
				Console.WriteLine($"Wrote debug image {path}");
			}

			/// <summary>
			/// A picture of the map drawn with the real terrain templates and tree sprites
			/// (24 pixels per cell), to judge how the shores, roads and bridges join.
			/// </summary>
			public void SaveArtImage(string path)
			{
				const int CellSize = 24;
				var imageWidth = width * CellSize;
				var imageHeight = height * CellSize;
				var data = new byte[imageWidth * imageHeight * 4];
				var fileSystem = modData.DefaultFileSystem;
				ImmutablePalette palette;
				using (var stream = fileSystem.Open(layout.Tileset.ToLowerInvariant() + ".pal"))
					palette = new ImmutablePalette(stream, [0], []);

				var frameCache = new Dictionary<string, ISpriteFrame[]>();
				ISpriteFrame[] Frames(string filename)
				{
					if (!frameCache.TryGetValue(filename, out var frames))
					{
						frames = fileSystem.Exists(filename) ? FrameLoader.GetFrames(fileSystem, filename, modData.SpriteLoaders, out _) : null;
						frameCache[filename] = frames;
					}

					return frames;
				}

				void Blit(ISpriteFrame frame, int left, int top, bool sprite)
				{
					if (frame == null || frame.Data == null || frame.Type != SpriteFrameType.Indexed8)
						return;

					for (var y = 0; y < frame.Size.Height; y++)
						for (var x = 0; x < frame.Size.Width; x++)
						{
							var px = left + x;
							var py = top + y;
							var index = frame.Data[y * frame.Size.Width + x];
							if (px < 0 || py < 0 || px >= imageWidth || py >= imageHeight || (sprite && index == 0))
								continue;

							var i = (py * imageWidth + px) * 4;
							if (sprite && index == 4)
							{
								// Shadow
								data[i] /= 2;
								data[i + 1] /= 2;
								data[i + 2] /= 2;
								continue;
							}

							var color = palette.GetColor(index);
							data[i] = color.R;
							data[i + 1] = color.G;
							data[i + 2] = color.B;
							data[i + 3] = 255;
						}
				}

				var missing = new List<string>();
				for (var y = 0; y < height; y++)
					for (var x = 0; x < width; x++)
					{
						var tile = Tile(x, y);
						var template = (DefaultTerrainTemplateInfo)terrainInfo.Templates[tile.Type];
						var frames = Frames(template.Images[0]);
						if (frames == null || tile.Index >= frames.Length)
							continue;

						var frame = frames[tile.Index];
						if (frame.Data == null || frame.Size.Width == 0)
							missing.Add($"{tile.Type}.{tile.Index} at {x},{y}");

						Blit(
							frame,
							x * CellSize + (CellSize - frame.Size.Width) / 2 + (int)frame.Offset.X,
							y * CellSize + (CellSize - frame.Size.Height) / 2 + (int)frame.Offset.Y,
							false);
					}

				foreach (var (type, location) in actors.OrderBy(a => a.Location.Y))
				{
					var frames = Frames(type + (desert ? ".des" : ".tem"));
					if (frames == null || frames.Length == 0)
						continue;

					var frame = frames[0];
					Blit(
						frame,
						location.X * CellSize + (frame.FrameSize.Width - frame.Size.Width) / 2 + (int)frame.Offset.X,
						location.Y * CellSize + (frame.FrameSize.Height - frame.Size.Height) / 2 + (int)frame.Offset.Y,
						true);
				}

				new Png(data, SpriteFrameType.Rgba32, imageWidth, imageHeight).Save(path);
				Console.WriteLine($"Wrote art image {path}");
				Console.WriteLine($"Tiles without art: {missing.Count} {string.Join("; ", missing.Take(40))}");
			}

			#endregion
		}
	}
}
