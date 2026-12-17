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

using System.Runtime.InteropServices.JavaScript;

namespace OpenRA.Platforms.Web
{
	/// <summary>Functions implemented in wwwroot/platform.js. Pointers refer to this program's own memory.</summary>
	static partial class Js
	{
		const string M = "platform.js";

		// Window and input
		[JSImport("getWindow", M)]
		[return: JSMarshalAs<JSType.Array<JSType.Number>>]
		internal static partial double[] GetWindow();

		[JSImport("pollEvents", M)]
		[return: JSMarshalAs<JSType.Array<JSType.Number>>]
		internal static partial double[] PollEvents();

		[JSImport("setTitle", M)]
		internal static partial void SetTitle(string title);

		[JSImport("openUrl", M)]
		internal static partial void OpenUrl(string url);

		[JSImport("setClipboard", M)]
		internal static partial void SetClipboard(string text);

		[JSImport("getClipboard", M)]
		internal static partial string GetClipboard();

		[JSImport("createCursor", M)]
		internal static partial int CreateCursor(nint data, int width, int height, int x, int y, bool doubled);

		[JSImport("setCursor", M)]
		internal static partial void SetCursor(int id);

		[JSImport("disposeCursor", M)]
		internal static partial void DisposeCursor(int id);

		// The trial 3D view
		[JSImport("view3dStart", M)]
		internal static partial void View3DStart(string battle);

		[JSImport("view3dDraw", M)]
		internal static partial void View3DDraw(nint data, int count);

		[JSImport("view3dStop", M)]
		internal static partial void View3DStop();

		// Files
		[JSImport("takeGameData", M)]
		[return: JSMarshalAs<JSType.Array<JSType.Number>>]
		internal static partial byte[] TakeGameData();

		[JSImport("savedFileNames", M)]
		[return: JSMarshalAs<JSType.Array<JSType.String>>]
		internal static partial string[] SavedFileNames();

		[JSImport("savedFile", M)]
		[return: JSMarshalAs<JSType.Array<JSType.Number>>]
		internal static partial byte[] SavedFile(string name);

		[JSImport("saveFile", M)]
		internal static partial void SaveFile(string name, [JSMarshalAs<JSType.Array<JSType.Number>>] byte[] data);

		[JSImport("deleteFile", M)]
		internal static partial void DeleteFile(string name);

		// Fonts
		[JSImport("findFont", M)]
		internal static partial int FindFont(int length);

		[JSImport("drawGlyph", M)]
		[return: JSMarshalAs<JSType.Array<JSType.Number>>]
		internal static partial byte[] DrawGlyph(int font, string text, int size);

		// Graphics
		[JSImport("glVersion", M)]
		internal static partial string GlVersion();

		[JSImport("createBuffer", M)]
		internal static partial int CreateBuffer(bool index, nint data, int bytes, bool dynamic);

		[JSImport("bufferData", M)]
		internal static partial void BufferData(int id, nint data, int offset, int bytes, bool replace);

		[JSImport("bindBuffer", M)]
		internal static partial void BindBuffer(int id);

		[JSImport("deleteBuffer", M)]
		internal static partial void DeleteBuffer(int id);

		[JSImport("createTexture", M)]
		internal static partial int CreateTexture();

		[JSImport("textureFilter", M)]
		internal static partial void TextureFilter(int id, bool linear);

		[JSImport("textureData", M)]
		internal static partial void TextureData(int id, nint data, int width, int height);

		[JSImport("textureSubData", M)]
		internal static partial void TextureSubData(int id, nint data, int stride, int x, int y, int width, int height);

		[JSImport("textureFloatData", M)]
		internal static partial void TextureFloatData(int id, nint data, int width, int height);

		[JSImport("textureFromScreen", M)]
		internal static partial void TextureFromScreen(int id, int x, int y, int width, int height);

		[JSImport("readTexture", M)]
		internal static partial void ReadTexture(int id, nint data, int width, int height);

		[JSImport("deleteTexture", M)]
		internal static partial void DeleteTexture(int id);

		[JSImport("createFrameBuffer", M)]
		internal static partial int CreateFrameBuffer(int texture, int width, int height);

		[JSImport("bindFrameBuffer", M)]
		internal static partial void BindFrameBuffer(int id, float r, float g, float b, float a);

		[JSImport("unbindFrameBuffer", M)]
		internal static partial void UnbindFrameBuffer();

		[JSImport("deleteFrameBuffer", M)]
		internal static partial void DeleteFrameBuffer(int id);

		[JSImport("createShader", M)]
		internal static partial int CreateShader(string name, string vertex, string fragment, int stride,
			[JSMarshalAs<JSType.Array<JSType.String>>] string[] attributes, [JSMarshalAs<JSType.Array<JSType.Number>>] int[] layout);

		[JSImport("bindShaderAttributes", M)]
		internal static partial void BindShaderAttributes(int id);

		[JSImport("useShader", M)]
		internal static partial void UseShader(int id);

		[JSImport("shaderTexture", M)]
		internal static partial void ShaderTexture(int id, string name, int texture);

		[JSImport("shaderBool", M)]
		internal static partial void ShaderBool(int id, string name, bool value);

		[JSImport("shaderVec", M)]
		internal static partial void ShaderVec(int id, string name, int length, float x, float y, float z, float w);

		[JSImport("shaderMatrix", M)]
		internal static partial void ShaderMatrix(int id, string name, nint data);

		[JSImport("scissor", M)]
		internal static partial void Scissor(bool enabled, int x, int y, int width, int height);

		[JSImport("drawArrays", M)]
		internal static partial void DrawArrays(int mode, int first, int count);

		[JSImport("drawElements", M)]
		internal static partial void DrawElements(int count, int offset);

		[JSImport("clear", M)]
		internal static partial void Clear(bool color);

		[JSImport("depthTest", M)]
		internal static partial void DepthTest(bool enabled);

		[JSImport("blendMode", M)]
		internal static partial void BlendMode(int mode);

		// Sound
		[JSImport("addSound", M)]
		internal static partial int AddSound(nint data, int bytes, int channels, int bits, int rate);

		[JSImport("deleteSound", M)]
		internal static partial void DeleteSound(int id);

		[JSImport("playSound", M)]
		internal static partial int PlaySound(int sound, bool loop, bool relative, float x, float y, float z, float volume);

		[JSImport("soundComplete", M)]
		internal static partial bool SoundComplete(int id);

		[JSImport("soundPosition", M)]
		internal static partial double SoundPosition(int id);

		[JSImport("soundVolume", M)]
		internal static partial void SoundVolume(int id, float volume);

		[JSImport("soundMove", M)]
		internal static partial void SoundMove(int id, float x, float y, float z);

		[JSImport("soundLoop", M)]
		internal static partial void SoundLoop(int id, bool loop);

		[JSImport("soundPause", M)]
		internal static partial void SoundPause(int id, bool paused);

		[JSImport("soundStop", M)]
		internal static partial void SoundStop(int id);

		[JSImport("masterVolume", M)]
		internal static partial void MasterVolume(float volume);

		[JSImport("listener", M)]
		internal static partial void Listener(float x, float y, float z);
	}
}
