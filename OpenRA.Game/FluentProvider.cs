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
using System.Collections.Immutable;
using System.Linq;
using System.Text;
using System.Threading;
using OpenRA.FileSystem;

namespace OpenRA
{
	public static class FluentProvider
	{
		// Ensure thread-safety.
		static readonly Lock SyncObject = new();
		static FluentBundle modFluentBundle;
		static FluentBundle mapFluentBundle;

		// Translations for the chosen language: "x.ftl" is overlaid by "x.<language>.ftl" where that file exists.
		static FluentBundle modOverlayBundle;
		static FluentBundle mapOverlayBundle;
		static Manifest lastManifest;
		static IReadOnlyFileSystem lastFileSystem;

		public static string Language => Game.Settings?.Game.Language ?? "en";

		/// <summary>Switches the language and reloads the messages. Widgets that already resolved their text must be recreated.</summary>
		public static void SetLanguage(string language)
		{
			Game.Settings.Game.Language = language;
			Game.Settings.Save();
			if (lastManifest != null)
				Initialize(lastManifest, lastFileSystem);
		}

		static FluentBundle CreateOverlay(Manifest manifest, ImmutableArray<string> files, IReadOnlyFileSystem fileSystem)
		{
			var language = Language;
			if (string.IsNullOrEmpty(language) || language == "en")
				return null;

			var paths = files
				.Where(f => f.EndsWith(".ftl", StringComparison.Ordinal))
				.Select(f => f[..^4] + "." + language + ".ftl")
				.Where(fileSystem.Exists)
				.ToImmutableArray();

			return paths.Length > 0 ? new FluentBundle(manifest.FluentCulture, paths, fileSystem) : null;
		}

		public static void Initialize(Manifest manifest, IReadOnlyFileSystem fileSystem)
		{
			lock (SyncObject)
			{
				lastManifest = manifest;
				lastFileSystem = fileSystem;
				modFluentBundle = new FluentBundle(manifest.FluentCulture, manifest.FluentMessages, fileSystem);
				modOverlayBundle = CreateOverlay(manifest, manifest.FluentMessages, fileSystem);
				mapOverlayBundle = null;
				if (fileSystem is Map map && map.FluentMessageDefinitions != null)
				{
					var files = ImmutableArray<string>.Empty;
					if (map.FluentMessageDefinitions.Value != null)
						files = FieldLoader.GetValue<ImmutableArray<string>>("value", map.FluentMessageDefinitions.Value);

					string text = null;
					if (map.FluentMessageDefinitions.Nodes.Length > 0)
					{
						var builder = new StringBuilder();
						foreach (var node in map.FluentMessageDefinitions.Nodes)
							if (node.Key == "base64")
								builder.Append(Encoding.UTF8.GetString(Convert.FromBase64String(node.Value.Value)));

						text = builder.ToString();
					}

					mapFluentBundle = new FluentBundle(manifest.FluentCulture, files, fileSystem, text);
					mapOverlayBundle = CreateOverlay(manifest, files, fileSystem);
				}
			}
		}

		public static string GetMessage(string key, params object[] args)
		{
			lock (SyncObject)
			{
				// By prioritizing mod-level fluent bundles we prevent maps from overwriting string keys. We do not want to
				// allow maps to change the UI nor any other strings not exposed to the map.
				if (modOverlayBundle != null && modOverlayBundle.TryGetMessage(key, out var translated, args))
					return translated;

				if (modFluentBundle.TryGetMessage(key, out var message, args))
					return message;

				if (mapOverlayBundle != null && mapOverlayBundle.TryGetMessage(key, out translated, args))
					return translated;

				if (mapFluentBundle != null)
					return mapFluentBundle.GetMessage(key, args);

				return key;
			}
		}

		public static bool TryGetMessage(string key, out string message, params object[] args)
		{
			lock (SyncObject)
			{
				// By prioritizing mod-level bundle we prevent maps from overwriting string keys. We do not want to
				// allow maps to change the UI nor any other strings not exposed to the map.
				if (modOverlayBundle != null && modOverlayBundle.TryGetMessage(key, out message, args))
					return true;

				if (modFluentBundle.TryGetMessage(key, out message, args))
					return true;

				if (mapOverlayBundle != null && mapOverlayBundle.TryGetMessage(key, out message, args))
					return true;

				if (mapFluentBundle != null && mapFluentBundle.TryGetMessage(key, out message, args))
					return true;

				return false;
			}
		}

		/// <summary>Should only be used by <see cref="MapPreview"/>.</summary>
		internal static bool TryGetModMessage(string key, out string message, params object[] args)
		{
			lock (SyncObject)
			{
				return modFluentBundle.TryGetMessage(key, out message, args);
			}
		}
	}
}
