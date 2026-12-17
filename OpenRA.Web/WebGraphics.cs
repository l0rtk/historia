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
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using OpenRA.Graphics;
using OpenRA.Primitives;

namespace OpenRA.Platforms.Web
{
	sealed class WebGraphicsContext(WebWindow window) : IGraphicsContext
	{
		public string GLVersion { get; } = Js.GlVersion();

		public IVertexBuffer<T> CreateEmptyVertexBuffer<T>(int size) where T : struct { return new WebVertexBuffer<T>(size); }
		public IVertexBuffer<T> CreateVertexBuffer<T>(T[] data, bool dynamic = true) where T : struct { return new WebVertexBuffer<T>(data, dynamic); }
		public T[] CreateVertices<T>(int size) where T : struct { return new T[size]; }
		public IIndexBuffer CreateIndexBuffer(uint[] indices) { return new WebIndexBuffer(indices); }
		public ITexture CreateTexture() { return new WebTexture(); }
		public IFrameBuffer CreateFrameBuffer(Size s) { return new WebFrameBuffer(s, Color.FromArgb(0)); }
		public IFrameBuffer CreateFrameBuffer(Size s, Color clearColor) { return new WebFrameBuffer(s, clearColor); }
		public IShader CreateShader(IShaderBindings bindings) { return new WebShader(bindings); }

		public void EnableScissor(int x, int y, int width, int height)
		{
			width = Math.Max(width, 0);
			height = Math.Max(height, 0);

			if (window.EffectiveWindowSize != window.SurfaceSize)
			{
				var scale = window.EffectiveWindowScale;
				x = (int)Math.Round(scale * x);
				y = (int)Math.Round(scale * y);
				width = (int)Math.Round(scale * width);
				height = (int)Math.Round(scale * height);
			}

			Js.Scissor(true, x, y, width, height);
		}

		public void DisableScissor() { Js.Scissor(false, 0, 0, 0, 0); }

		// The browser shows the finished frame when we return to it
		public void Present() { }

		public void DrawPrimitives(PrimitiveType pt, int firstVertex, int numVertices)
		{
			var mode = pt switch
			{
				PrimitiveType.PointList => 0,
				PrimitiveType.LineList => 1,
				PrimitiveType.TriangleList => 4,
				_ => throw new NotImplementedException()
			};

			Js.DrawArrays(mode, firstVertex, numVertices);
		}

		public void DrawElements(int numIndices, int offset) { Js.DrawElements(numIndices, offset); }
		public void Clear() { Js.Clear(true); }
		public void EnableDepthBuffer()
		{
			Js.Clear(false);
			Js.DepthTest(true);
		}

		public void DisableDepthBuffer() { Js.DepthTest(false); }
		public void ClearDepthBuffer() { Js.Clear(false); }
		public void SetBlendMode(BlendMode mode) { Js.BlendMode((int)mode); }
		public void SetVSyncEnabled(bool enabled) { }
		public void Dispose() { }
	}

	sealed unsafe class WebVertexBuffer<T> : IVertexBuffer<T> where T : struct
	{
		static readonly int VertexSize = Marshal.SizeOf<T>();
		readonly int id;

		public WebVertexBuffer(int size)
		{
			// WebGL buffers start zeroed
			id = Js.CreateBuffer(false, 0, VertexSize * size, true);
		}

		public WebVertexBuffer(T[] data, bool dynamic)
		{
			fixed (byte* ptr = MemoryMarshal.AsBytes(data.AsSpan()))
				id = Js.CreateBuffer(false, (nint)ptr, VertexSize * data.Length, dynamic);
		}

		public void Bind() { Js.BindBuffer(id); }
		public void SetData(T[] vertices, int length) { Upload(vertices, 0, 0, length, true); }
		public void SetData(ref T[] vertices, int length) { Upload(vertices, 0, 0, length, true); }
		public void SetData(T[] vertices, int offset, int start, int length) { Upload(vertices, offset, start, length, false); }

		void Upload(T[] vertices, int offset, int start, int length, bool replace)
		{
			fixed (byte* ptr = MemoryMarshal.AsBytes(vertices.AsSpan(offset, length)))
				Js.BufferData(id, (nint)ptr, VertexSize * start, VertexSize * length, replace);
		}

		public void Dispose() { Js.DeleteBuffer(id); }
	}

	sealed unsafe class WebIndexBuffer : IIndexBuffer
	{
		readonly int id;

		public WebIndexBuffer(uint[] indices)
		{
			fixed (uint* ptr = indices)
				id = Js.CreateBuffer(true, (nint)ptr, 4 * indices.Length, false);
		}

		public void Bind() { Js.BindBuffer(id); }
		public void Dispose() { Js.DeleteBuffer(id); }
	}

	sealed unsafe class WebTexture : ITexture
	{
		internal readonly int ID = Js.CreateTexture();
		TextureScaleFilter scaleFilter;

		public Size Size { get; private set; }

		public TextureScaleFilter ScaleFilter
		{
			get => scaleFilter;
			set
			{
				if (scaleFilter == value)
					return;

				scaleFilter = value;
				Js.TextureFilter(ID, value == TextureScaleFilter.Linear);
			}
		}

		static void CheckSize(int width, int height)
		{
			if (!Exts.IsPowerOf2(width) || !Exts.IsPowerOf2(height))
				throw new InvalidDataException($"Non-power-of-two array {width}x{height}");
		}

		public void SetEmpty(int width, int height)
		{
			CheckSize(width, height);
			Size = new Size(width, height);
			Js.TextureData(ID, 0, width, height);
		}

		public void SetData(byte[] colors, int width, int height)
		{
			CheckSize(width, height);
			Size = new Size(width, height);
			fixed (byte* ptr = colors)
				Js.TextureData(ID, (nint)ptr, width, height);
		}

		public void SetSubData(byte[] colors, int xoffset, int yoffset, int width, int height)
		{
			fixed (byte* ptr = colors)
				Js.TextureSubData(ID, (nint)ptr, Size.Width, xoffset, yoffset, width, height);
		}

		public void SetFloatData(float[] data, int width, int height)
		{
			CheckSize(width, height);
			Size = new Size(width, height);
			fixed (float* ptr = data)
				Js.TextureFloatData(ID, (nint)ptr, width, height);
		}

		public void SetDataFromReadBuffer(Rectangle rect)
		{
			CheckSize(rect.Width, rect.Height);
			Js.TextureFromScreen(ID, rect.X, rect.Y, rect.Width, rect.Height);
		}

		public byte[] GetData()
		{
			var data = new byte[4 * Size.Width * Size.Height];
			fixed (byte* ptr = data)
				Js.ReadTexture(ID, (nint)ptr, Size.Width, Size.Height);

			return data;
		}

		public void Dispose() { Js.DeleteTexture(ID); }
	}

	sealed class WebFrameBuffer : IFrameBuffer
	{
		readonly WebTexture texture = new();
		readonly Color clearColor;
		readonly int id;
		bool scissored;

		public WebFrameBuffer(Size size, Color clearColor)
		{
			this.clearColor = clearColor;
			texture.SetEmpty(size.Width, size.Height);
			id = Js.CreateFrameBuffer(texture.ID, size.Width, size.Height);
		}

		public ITexture Texture => texture;
		public void Bind() { Js.BindFrameBuffer(id, clearColor.R, clearColor.G, clearColor.B, clearColor.A); }

		public void Unbind()
		{
			if (scissored)
				throw new InvalidOperationException("Attempting to unbind FrameBuffer with an active scissor region.");

			Js.UnbindFrameBuffer();
		}

		public void EnableScissor(Rectangle rect)
		{
			Js.Scissor(true, rect.X, rect.Y, Math.Max(rect.Width, 0), Math.Max(rect.Height, 0));
			scissored = true;
		}

		public void DisableScissor()
		{
			Js.Scissor(false, 0, 0, 0, 0);
			scissored = false;
		}

		public void Dispose()
		{
			Js.DeleteFrameBuffer(id);
			texture.Dispose();
		}
	}

	sealed unsafe class WebShader : IShader
	{
		readonly int id;

		public WebShader(IShaderBindings bindings)
		{
			id = Js.CreateShader(
				bindings.VertexShaderName + "/" + bindings.FragmentShaderName,
				bindings.VertexShaderCode, bindings.FragmentShaderCode, bindings.Stride,
				bindings.Attributes.Select(a => a.Name).ToArray(),
				bindings.Attributes.SelectMany(a => new[] { (int)a.Type, a.Components, a.Offset }).ToArray());
		}

		public void Bind() { Js.BindShaderAttributes(id); }
		public void PrepareRender() { Js.UseShader(id); }

		public void SetTexture(string param, ITexture texture)
		{
			if (texture != null)
				Js.ShaderTexture(id, param, ((WebTexture)texture).ID);
		}

		public void SetBool(string name, bool value) { Js.ShaderBool(id, name, value); }
		public void SetVec(string name, float x) { Js.ShaderVec(id, name, 1, x, 0, 0, 0); }
		public void SetVec(string name, float x, float y) { Js.ShaderVec(id, name, 2, x, y, 0, 0); }
		public void SetVec(string name, float x, float y, float z) { Js.ShaderVec(id, name, 3, x, y, z, 0); }

		public void SetVec(string name, ReadOnlyMemory<float> vec, int length)
		{
			var v = vec.Span;
			Js.ShaderVec(id, name, length, v[0], length > 1 ? v[1] : 0, length > 2 ? v[2] : 0, length > 3 ? v[3] : 0);
		}

		public void SetMatrix(string param, float[] mtx)
		{
			if (mtx.Length != 16)
				throw new InvalidDataException("Invalid 4x4 matrix");

			fixed (float* ptr = mtx)
				Js.ShaderMatrix(id, param, (nint)ptr);
		}
	}
}
