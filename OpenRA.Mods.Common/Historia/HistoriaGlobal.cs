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

using OpenRA.Mods.Common.Traits;
using OpenRA.Scripting;

namespace OpenRA.Mods.Common.Scripting
{
	[ScriptGlobal("Historia")]
	public class HistoriaGlobal : ScriptGlobal
	{
		readonly HistoriaBridge bridge;

		public HistoriaGlobal(ScriptContext context)
			: base(context)
		{
			bridge = context.World.WorldActor.TraitOrDefault<HistoriaBridge>();
		}

		[Desc("Shows a value in the Historia interface (date, chapter, caption, events).")]
		public void Set(string key, string value)
		{
			bridge?.Set(key, value);
		}

		[Desc("Reads a value back.")]
		public string Get(string key)
		{
			return bridge?.Get(key) ?? "";
		}

		[Desc("Returns the next command sent by the interface (for example `chapter 3`), or nil.")]
		public string PollCommand()
		{
			return bridge?.PollCommand();
		}

		[Desc("Turns falling snow on or off.")]
		public bool Winter
		{
			get => bridge != null && bridge.Winter;
			set { if (bridge != null) bridge.Winter = value; }
		}

		[Desc("Moves the camera smoothly to a position, unless the viewer has taken the camera over. Pass true to jump.")]
		public void PanCamera(WPos position, bool jump = false)
		{
			bridge?.PanCamera(position, jump);
		}

		[Desc("Stops the battle for a key moment: the camera goes to the position and a card shows the title and text.",
			"Does nothing once the viewer has asked for no more stops.")]
		public void Moment(int number, int total, string title, string text, WPos position)
		{
			bridge?.ShowMoment(new HistoriaMoment(number, total, title, text, position));
		}

		[Desc("Something to read about while the battle is paused, behind a dot on the map. `units` is a comma-separated list",
			"of actor types: the dot is then on one of them in view. Leave it empty for a place.")]
		public void Detail(string title, string number, string text, WPos position, string units)
		{
			bridge?.Details.Add(new HistoriaDetail(title, number, text, position, units.Split(',', System.StringSplitOptions.RemoveEmptyEntries)));
		}

		[Desc("True when the map is running behind the menu.")]
		public bool Shellmap => Context.World.Type == WorldType.Shellmap;

		[Desc("In the browser, opens this battle's quiz over the game after the given number of seconds. Elsewhere it does nothing.")]
		public void Quiz(int wait)
		{
			HistoriaBridge.OpenQuiz(HistoriaBridge.BattleKey(Context.World.Map), wait);
		}

		[Desc("Writes a line to the debug log (the browser console in the web build).")]
		public void Log(string text)
		{
			OpenRA.Log.Write("debug", "historia " + text);
		}

		[Desc("Milliseconds per game tick while the battle runs. 0 restores the normal speed.")]
		public int Timestep
		{
			get => Context.World.TimestepOverride;
			set => Context.World.TimestepOverride = value;
		}
	}
}
