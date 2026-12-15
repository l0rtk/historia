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
using OpenRA.Primitives;

namespace OpenRA.Platforms.Web
{
	public sealed class WebPlatform : IPlatform
	{
		public IPlatformWindow CreateWindow(
			Size size, WindowMode windowMode, float scaleModifier, int vertexBatchSize, int indexBatchSize, int videoDisplay, GLProfile profile)
		{
			return new WebWindow(scaleModifier);
		}

		public ISoundEngine CreateSound(string device) { return new WebSoundEngine(); }
		public IFont CreateFont(byte[] data) { return new WebFont(data); }
	}

	sealed unsafe class WebCursor : IHardwareCursor
	{
		internal readonly int ID;

		public WebCursor(Size size, byte[] data, int2 hotspot, bool doubled)
		{
			fixed (byte* ptr = data)
				ID = Js.CreateCursor((nint)ptr, size.Width, size.Height, hotspot.X, hotspot.Y, doubled);
		}

		public void Dispose() { Js.DisposeCursor(ID); }
	}

	sealed class WebFont : IFont
	{
		readonly int font;
		public WebFont(byte[] data) { font = Js.FindFont(data.Length); }

		public FontGlyph CreateGlyph(char c, int size, float deviceScale)
		{
			// Header: width, height, left, top, advance as 16 bit integers, followed by one byte of opacity per pixel
			var glyph = Js.DrawGlyph(font, c.ToString(), (int)(size * deviceScale));
			return new FontGlyph
			{
				Size = new Size(BitConverter.ToInt16(glyph, 0), BitConverter.ToInt16(glyph, 2)),
				Offset = new int2(BitConverter.ToInt16(glyph, 4), BitConverter.ToInt16(glyph, 6)),
				Advance = BitConverter.ToInt16(glyph, 8),
				Data = glyph[10..]
			};
		}

		public void Dispose() { }
	}

	sealed class WebWindow : IPlatformWindow
	{
		readonly Dictionary<(int Key, Modifiers Mods), (long Last, int2 Pos, int Count)> taps = [];
		readonly float nativeScale;
		float scaleModifier;
		MouseButton heldButtons;
		int2 lastMousePosition;
		int2? lockedMousePosition;

		public WebWindow(float scaleModifier)
		{
			this.scaleModifier = scaleModifier;
			var w = Js.GetWindow();
			SurfaceSize = new Size((int)w[0], (int)w[1]);
			nativeScale = (float)w[2];
			NativeWindowSize = new Size((int)(SurfaceSize.Width / nativeScale), (int)(SurfaceSize.Height / nativeScale));
			Context = new WebGraphicsContext(this);
			Console.WriteLine($"Using WebGL at {SurfaceSize.Width}x{SurfaceSize.Height}, scale {nativeScale}");
		}

		public IGraphicsContext Context { get; }
		public Size NativeWindowSize { get; }
		public Size EffectiveWindowSize => new((int)(NativeWindowSize.Width / scaleModifier), (int)(NativeWindowSize.Height / scaleModifier));
		public float NativeWindowScale => nativeScale;
		public float EffectiveWindowScale => nativeScale * scaleModifier;
		public Size SurfaceSize { get; }
		public int DisplayCount => 1;
		public int CurrentDisplay => 0;
		public bool HasInputFocus { get; private set; } = true;
		public bool IsSuspended => false;
		public GLProfile GLProfile => GLProfile.Embedded;
		public GLProfile[] SupportedGLProfiles => [GLProfile.Embedded];

		public event Action<float, float, float, float> OnWindowScaleChanged = (_, _, _, _) => { };

		public void SetScaleModifier(float scale)
		{
			var old = EffectiveWindowScale;
			scaleModifier = scale;
			OnWindowScaleChanged(nativeScale, old, nativeScale, EffectiveWindowScale);
		}

		int CountTaps(int key, Modifiers mods, int2 pos, bool down)
		{
			var now = Game.RunTime;
			if (!taps.TryGetValue((key, mods), out var tap))
				tap = (-1000, pos, 0);

			if (!down)
				return Math.Max(1, tap.Count);

			var count = now - tap.Last < 250 && (pos - tap.Pos).Length < 4 ? Math.Min(tap.Count + 1, 3) : 1;
			taps[(key, mods)] = (now, pos, count);
			return count;
		}

		public void PumpInput(IInputHandler inputHandler)
		{
			// See pollEvents in platform.js for the format
			const int Stride = 7;
			var events = Js.PollEvents();

			// The first entry only holds the current modifier keys
			inputHandler.ModifierKeys((Modifiers)(int)events[4]);
			MouseInput? pendingMotion = null;

			for (var i = Stride; i < events.Length; i += Stride)
			{
				var type = (int)events[i];
				var pos = new int2((int)(events[i + 1] / scaleModifier), (int)(events[i + 2] / scaleModifier));
				var code = (int)events[i + 3];
				var mods = (Modifiers)(int)events[i + 4];
				var unicode = (char)(int)events[i + 5];
				var repeat = events[i + 6] != 0;

				if (type != 0 && pendingMotion != null)
				{
					inputHandler.OnMouseInput(pendingMotion.Value);
					pendingMotion = null;
				}

				switch (type)
				{
					case 0:
					{
						// Movements are merged, so keep the sum of their distances
						var delta = pos - lastMousePosition + (pendingMotion?.Delta ?? int2.Zero);
						lastMousePosition = pos;
						pendingMotion = new MouseInput(MouseInputEvent.Move, heldButtons, lockedMousePosition ?? pos, delta, mods, 0);
						break;
					}

					case 1:
					case 2:
					{
						var down = type == 1;
						var button = code == 0 ? MouseButton.Left : code == 1 ? MouseButton.Middle : code == 2 ? MouseButton.Right : MouseButton.None;
						if (button == MouseButton.None)
						{
							var mouseKey = code == 3 ? Keycode.MOUSE4 : Keycode.MOUSE5;
							SendKey(inputHandler, mouseKey, down, mods, '?', false);
							break;
						}

						if (down)
							heldButtons |= button;
						else
							heldButtons &= ~button;

						inputHandler.OnMouseInput(new MouseInput(down ? MouseInputEvent.Down : MouseInputEvent.Up, button,
							lockedMousePosition ?? pos, int2.Zero, mods, CountTaps(-1 - code, Modifiers.None, pos, down)));
						break;
					}

					case 3:
						inputHandler.OnMouseInput(new MouseInput(MouseInputEvent.Scroll, MouseButton.None, pos, new int2(0, code), mods, 0));
						break;

					case 4:
					case 5:
						SendKey(inputHandler, (Keycode)code, type == 4, mods, (char)code, repeat);
						break;

					case 6:
						inputHandler.OnTextInput(unicode.ToString());
						break;

					case 7:
						HasInputFocus = code != 0;
						break;
				}
			}

			if (pendingMotion != null)
				inputHandler.OnMouseInput(pendingMotion.Value);
		}

		void SendKey(IInputHandler inputHandler, Keycode key, bool down, Modifiers mods, char unicode, bool repeat)
		{
			inputHandler.OnKeyInput(new KeyInput
			{
				Event = down ? KeyInputEvent.Down : KeyInputEvent.Up,
				Key = key,
				Modifiers = mods,
				UnicodeChar = unicode,
				MultiTapCount = CountTaps((int)key, mods, int2.Zero, down),
				IsRepeat = repeat
			});
		}

		public string GetClipboardText() { return Js.GetClipboard(); }
		public bool SetClipboardText(string text)
		{
			Js.SetClipboard(text);
			return true;
		}

		public bool TryOpenUrl(string url)
		{
			Js.OpenUrl(url);
			return true;
		}

		public void GrabWindowMouseFocus() { }
		public void ReleaseWindowMouseFocus() { }
		public void SetRelativeMouseMode(bool mode) { lockedMousePosition = mode ? lastMousePosition : null; }

		public IHardwareCursor CreateHardwareCursor(string name, Size size, byte[] data, int2 hotspot, bool pixelDouble)
		{
			return new WebCursor(size, data, hotspot, pixelDouble);
		}

		public void SetHardwareCursor(IHardwareCursor cursor) { Js.SetCursor(((WebCursor)cursor)?.ID ?? 0); }
		public void SetWindowTitle(string title) { Js.SetTitle(title); }
		public void Dispose() { }
	}

	sealed unsafe class WebSoundSource : ISoundSource
	{
		internal readonly int ID;
		bool disposed;

		public WebSoundSource(byte[] data, int channels, int sampleBits, int sampleRate)
		{
			fixed (byte* ptr = data)
				ID = Js.AddSound((nint)ptr, data.Length, channels, sampleBits, sampleRate);
		}

		public void Dispose()
		{
			if (!disposed)
				Js.DeleteSound(ID);

			disposed = true;
		}
	}

	sealed class WebSound(int id, WPos pos, bool relative, ISoundSource source, int frameStarted, float volume) : ISound
	{
		internal readonly int ID = id;
		internal readonly WPos Pos = pos;
		internal readonly bool Relative = relative;
		internal readonly ISoundSource Source = source;
		internal readonly int FrameStarted = frameStarted;

		public float Volume
		{
			get => volume;
			set => Js.SoundVolume(ID, volume = value);
		}

		public float SeekPosition => (float)Js.SoundPosition(ID);
		public bool Complete => Js.SoundComplete(ID);
		public void SetPosition(WPos pos) { Js.SoundMove(ID, pos.X, pos.Y, pos.Z); }
	}

	sealed class WebSoundEngine : ISoundEngine
	{
		const int MaxSounds = 128;
		const int MaxInstancesPerFrame = 3;
		const int GroupDistanceSqr = 2730 * 2730;

		readonly List<WebSound> active = [];
		float volume = 1;

		public bool Dummy => false;
		public SoundDevice[] AvailableDevices() { return [new SoundDevice(null, "Default Output")]; }

		public ISoundSource AddSoundSourceFromMemory(byte[] data, int channels, int sampleBits, int sampleRate)
		{
			return new WebSoundSource(data, channels, sampleBits, sampleRate);
		}

		public ISound Play2D(ISoundSource sound, bool loop, bool relative, WPos pos, float volume, bool attenuateVolume)
		{
			if (sound == null)
				return null;

			active.RemoveAll(s => s.Complete);
			if (active.Count >= MaxSounds)
				return null;

			// Same limits on overlapping sounds as the desktop version
			if (attenuateVolume)
			{
				var instances = active.Count(s => s.Source == sound && s.Relative == relative
					&& Game.LocalTick - s.FrameStarted < 5 && (s.Pos - pos).LengthSquared < GroupDistanceSqr);
				if (instances >= MaxInstancesPerFrame)
					return null;

				volume *= 0.66f * ((256 - active.Count * 0.5f) / 256);
			}

			return Play(((WebSoundSource)sound).ID, sound, loop, relative, pos, volume);
		}

		WebSound Play(int id, ISoundSource source, bool loop, bool relative, WPos pos, float volume)
		{
			var playing = new WebSound(Js.PlaySound(id, loop, relative, pos.X, pos.Y, pos.Z, volume), pos, relative, source, Game.LocalTick, volume);
			active.Add(playing);
			return playing;
		}

		public ISound Play2DStream(Stream stream, int channels, int sampleBits, int sampleRate, bool loop, bool relative, WPos pos, float volume)
		{
			using (stream)
			using (var memory = new MemoryStream())
			{
				stream.CopyTo(memory);
				var source = new WebSoundSource(memory.ToArray(), channels, sampleBits, sampleRate);
				var sound = Play(source.ID, source, loop, relative, pos, volume);

				// The browser keeps the data for as long as it is playing
				source.Dispose();
				return sound;
			}
		}

		public float Volume
		{
			get => volume;
			set => Js.MasterVolume(volume = value);
		}

		public void PauseSound(ISound sound, bool paused)
		{
			if (sound is WebSound s)
				Js.SoundPause(s.ID, paused);
		}

		public void SetAllSoundsPaused(bool paused)
		{
			foreach (var s in active)
				Js.SoundPause(s.ID, paused);
		}

		public void SetSoundVolume(float volume, ISound music, ISound video)
		{
			foreach (var s in active)
				if (s != music && s != video)
					s.Volume = volume;
		}

		public void StopSound(ISound sound)
		{
			if (sound is WebSound s)
				Js.SoundStop(s.ID);
		}

		public void StopAllSounds()
		{
			foreach (var s in active)
				Js.SoundStop(s.ID);

			active.Clear();
		}

		public void SetListenerPosition(WPos position) { Js.Listener(position.X, position.Y, position.Z + 2133); }
		public void SetSoundLooping(bool looping, ISound sound)
		{
			if (sound is WebSound s)
				Js.SoundLoop(s.ID, looping);
		}

		public void SetSoundPosition(ISound sound, WPos position) { sound?.SetPosition(position); }
		public void Dispose() { StopAllSounds(); }
	}
}
