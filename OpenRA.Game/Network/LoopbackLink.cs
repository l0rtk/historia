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

namespace OpenRA.Network
{
	/// <summary>In-process replacement for a TCP connection, for platforms without sockets or threads.</summary>
	public sealed class LoopbackLink
	{
		public readonly Queue<byte[]> ToServer = [];
		public readonly Queue<byte[]> ToClient = [];
		public bool Closed;

		internal static LoopbackLink ConnectToLocalServer()
		{
			return Server.Server.AcceptLoopback();
		}
	}
}
