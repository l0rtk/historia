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
using System.IO;
using System.Linq;
using System.Runtime.InteropServices.JavaScript;
using System.Text;

namespace OpenRA.Platforms.Web
{
	/// <summary>Entry points called by wwwroot/main.js.</summary>
	static partial class Program
	{
		const string Root = "/historia/";
		const string SupportDir = Root + "support/";

		// Player files that are kept in the browser's storage between visits
		static readonly string[] SavedPaths = ["settings.yaml", "hotkeys.yaml", "Saves", "Replays", "maps"];
		static readonly Dictionary<string, DateTime> SavedTimes = [];
		static long lastSave;

		static void Main() { }

		[JSExport]
		internal static void Start([JSMarshalAs<JSType.Array<JSType.String>>] string[] args)
		{
			Unpack(Js.TakeGameData());

			Directory.CreateDirectory(SupportDir);
			foreach (var name in Js.SavedFileNames())
			{
				var path = SupportDir + name;
				Directory.CreateDirectory(Path.GetDirectoryName(path));
				File.WriteAllBytes(path, Js.SavedFile(name));
				SavedTimes[name] = File.GetLastWriteTimeUtc(path);
			}

			// A link on the landing page can open the menu at one battle: "Historia.Open=kursk"
			const string Open = "Historia.Open=";
			var open = args.FirstOrDefault(a => a.StartsWith(Open, StringComparison.Ordinal));
			if (open != null)
				Environment.SetEnvironmentVariable("HISTORIA_OPEN", open[Open.Length..]);

			// "Historia.View3D=True": a trial of drawing a battle in 3D (wwwroot/look3d.js)
			const string View3D = "Historia.View3D=True";
			if (args.Contains(View3D))
				OpenRA.Mods.Common.Traits.HistoriaView3D.Connect(Js.View3DStart, Js.View3DDraw, Js.View3DStop);

			Report(() => Game.InitializeInBrowser(
			[
				"Engine.EngineDir=" + Root,
				"Engine.SupportDir=" + SupportDir,
				"Game.Mod=ra",
				"Game.Platform=Web",
				"Game.FetchNews=False",
				"Game.EnableDiscordService=False",
				"Debug.CheckVersion=False",
				"Debug.SendSystemInformation=False",
				"Debug.SystemInformationVersionPrompt=6",
				.. args.Where(a => a != open && a != View3D)
			]));
		}

		// JavaScript only sees the message of an exception, so print the details here
		static void Report(Action action)
		{
			try
			{
				action();
			}
			catch (Exception e)
			{
				Console.WriteLine(e);
				throw;
			}
		}

		[JSExport]
		internal static void Frame()
		{
			Report(Game.RunBrowserFrame);

			if (Game.RunTime - lastSave > 5000)
				Save();
		}

		[JSExport]
		internal static void Save()
		{
			lastSave = Game.RunTime;
			var found = new HashSet<string>();
			foreach (var saved in SavedPaths)
			{
				var path = SupportDir + saved;
				var files = Directory.Exists(path) ? Directory.GetFiles(path, "*", SearchOption.AllDirectories) : File.Exists(path) ? [path] : [];
				foreach (var file in files)
				{
					var name = file[SupportDir.Length..];
					found.Add(name);

					var time = File.GetLastWriteTimeUtc(file);
					if (SavedTimes.TryGetValue(name, out var last) && last == time)
						continue;

					try
					{
						Js.SaveFile(name, File.ReadAllBytes(file));
						SavedTimes[name] = time;
					}
					catch (IOException)
					{
						// Still being written (e.g. the replay of the current game): try again later
					}
				}
			}

			foreach (var name in SavedTimes.Keys.Where(n => !found.Contains(n)).ToArray())
			{
				Js.DeleteFile(name);
				SavedTimes.Remove(name);
			}
		}

		// Format: repeated [name length, name, data length, data]
		static void Unpack(byte[] pack)
		{
			var position = 0;
			while (position < pack.Length)
			{
				var nameLength = BitConverter.ToInt32(pack, position);
				var path = Root + Encoding.UTF8.GetString(pack, position + 4, nameLength);
				position += 4 + nameLength;

				var length = BitConverter.ToInt32(pack, position);
				Directory.CreateDirectory(Path.GetDirectoryName(path));
				using (var file = File.Create(path))
					file.Write(pack, position + 4, length);

				position += 4 + length;
			}
		}
	}
}
