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
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using Eluant.ObjectBinding;
using MoonSharp.Interpreter;
using MoonSharp.Interpreter.Interop;
using MoonSharp.Interpreter.Platforms;

namespace Eluant
{
	public class LuaException : Exception
	{
		public LuaException(string message)
			: base(message) { }
		public LuaException(string message, Exception inner)
			: base(message, inner) { }
	}

	public interface IClrObject { object ClrObject { get; } }

	public static class ClrObject
	{
		public static bool TryGetClrObject(this LuaValue value, out object obj)
		{
			if (value is IClrObject clr)
			{
				obj = clr.ClrObject;
				return true;
			}

			obj = null;
			return false;
		}

		public static object GetClrObject(this LuaValue value)
		{
			return value.TryGetClrObject(out var obj) ? obj : throw new ArgumentException("Does not represent a CLR object.", nameof(value));
		}
	}

	public abstract class LuaValue : IDisposable, IEquatable<LuaValue>
	{
		internal abstract DynValue Dyn { get; }

		public virtual void Dispose() { }
		public virtual LuaValue CopyReference() { return this; }
		public virtual bool ToBoolean() { return true; }
		public virtual double? ToNumber() { return null; }
		public virtual bool Equals(LuaValue other) { return other != null && Dyn.Equals(other.Dyn); }
		public override bool Equals(object obj) { return Equals(obj as LuaValue); }
		public override int GetHashCode() { return Dyn.GetHashCode(); }

		public static implicit operator LuaValue(bool v) { return (LuaBoolean)v; }
		public static implicit operator LuaValue(string v) { return v == null ? LuaNil.Instance : new LuaString(v); }
		public static implicit operator LuaValue(double? v) { return v == null ? LuaNil.Instance : new LuaNumber(v.Value); }

		internal static DynValue ToDyn(LuaValue value) { return value == null ? DynValue.Nil : value.Dyn; }

		internal static LuaValue FromDyn(LuaRuntime runtime, DynValue v)
		{
			v = v.ToScalar();
			switch (v.Type)
			{
				case DataType.Nil:
				case DataType.Void:
					return LuaNil.Instance;
				case DataType.Boolean: return v.Boolean;
				case DataType.Number: return new LuaNumber(v.Number);
				case DataType.String: return new LuaString(v.String);
				case DataType.Table: return new LuaTable(runtime, v);
				case DataType.Function:
				case DataType.ClrFunction: return new LuaFunction(runtime, v);
				case DataType.UserData: return new LuaClrObjectReference(v);
				default: throw new LuaException($"Unsupported Lua value type {v.Type}");
			}
		}
	}

	public abstract class LuaValueType : LuaValue { }

	public sealed class LuaNil : LuaValueType
	{
		public static LuaNil Instance { get; } = new();
		internal override DynValue Dyn => DynValue.Nil;
		public override bool ToBoolean() { return false; }
		public override string ToString() { return "nil"; }
	}

	public sealed class LuaBoolean : LuaValueType
	{
		public static LuaBoolean True { get; } = new(true);
		public static LuaBoolean False { get; } = new(false);
		public bool Value { get; }
		LuaBoolean(bool value) { Value = value; }
		internal override DynValue Dyn => Value ? DynValue.True : DynValue.False;
		public override bool ToBoolean() { return Value; }
		public override string ToString() { return Value ? "true" : "false"; }
		public static implicit operator LuaBoolean(bool v) { return v ? True : False; }
	}

	public sealed class LuaNumber : LuaValueType
	{
		public double Value { get; }
		public LuaNumber(double value) { Value = value; }
		internal override DynValue Dyn => DynValue.NewNumber(Value);
		public override double? ToNumber() { return Value; }
		public override string ToString() { return Value.ToString(System.Globalization.CultureInfo.InvariantCulture); }
	}

	public sealed class LuaString : LuaValueType
	{
		public string Value { get; }
		public LuaString(string value) { Value = value; }
		internal override DynValue Dyn => DynValue.NewString(Value);
		public override double? ToNumber() { return Dyn.CastToNumber(); }
		public override string ToString() { return Value; }
	}

	public abstract class LuaClrObjectValue : LuaValueType, IClrObject
	{
		readonly DynValue dyn;
		public object ClrObject { get; }

		protected LuaClrObjectValue(object obj)
		{
			ClrObject = obj;
			dyn = UserData.Create(obj, ClrDescriptor.Instance);
		}

		internal override DynValue Dyn => dyn;
		public override string ToString() { return $"[{ClrObject}]"; }
	}

	public sealed class LuaCustomClrObject : LuaClrObjectValue
	{
		public LuaCustomClrObject(object obj)
			: base(obj) { }
	}

	public abstract class LuaReference : LuaValue
	{
		public LuaRuntime Runtime { get; }
		readonly DynValue dyn;
		internal override DynValue Dyn => dyn;

		internal LuaReference(LuaRuntime runtime, DynValue dyn)
		{
			Runtime = runtime;
			this.dyn = dyn;
		}

		public override string ToString() { return $"[{GetType().Name}]"; }
	}

	public sealed class LuaClrObjectReference : LuaReference, IClrObject
	{
		internal LuaClrObjectReference(DynValue dyn)
			: base(null, dyn) { }
		public object ClrObject => Dyn.UserData.Object;
	}

	public sealed class LuaFunction : LuaReference
	{
		internal LuaFunction(LuaRuntime runtime, DynValue dyn)
			: base(runtime, dyn) { }

		public LuaVararg Call(params LuaValue[] args) { return Call((IList<LuaValue>)args); }

		public LuaVararg Call(IList<LuaValue> args)
		{
			var dynArgs = new DynValue[args.Count];
			for (var i = 0; i < dynArgs.Length; i++)
				dynArgs[i] = ToDyn(args[i]);

			return Runtime.Guard(() => Runtime.Script.Call(Dyn, dynArgs));
		}
	}

	public class LuaTable : LuaReference, IDictionary<LuaValue, LuaValue>
	{
		internal LuaTable(LuaRuntime runtime, DynValue dyn)
			: base(runtime, dyn) { }

		Table Table => Dyn.Table;

		public LuaValue this[LuaValue key]
		{
			get => FromDyn(Runtime, Table.Get(ToDyn(key)));
			set => Table.Set(ToDyn(key), ToDyn(value));
		}

		IEnumerable<TablePair> Pairs => Table.Pairs.Where(p => !p.Value.IsNil());
		public int Count => Pairs.Count();
		public bool IsReadOnly => false;
		public ICollection<LuaValue> Keys => Pairs.Select(p => FromDyn(Runtime, p.Key)).ToList();
		public ICollection<LuaValue> Values => Pairs.Select(p => FromDyn(Runtime, p.Value)).ToList();

		public void Add(LuaValue key, LuaValue value)
		{
			if (ContainsKey(key))
				throw new ArgumentException("Table already contains key.", nameof(key));

			this[key] = value;
		}

		public bool ContainsKey(LuaValue key) { return !Table.Get(ToDyn(key)).IsNil(); }
		public bool Remove(LuaValue key) { return Table.Remove(ToDyn(key)); }

		public bool TryGetValue(LuaValue key, out LuaValue value)
		{
			value = this[key];
			return value is not LuaNil;
		}

		public IEnumerator<KeyValuePair<LuaValue, LuaValue>> GetEnumerator()
		{
			return Pairs
				.Select(p => new KeyValuePair<LuaValue, LuaValue>(FromDyn(Runtime, p.Key), FromDyn(Runtime, p.Value)))
				.ToList().GetEnumerator();
		}

		IEnumerator IEnumerable.GetEnumerator() { return GetEnumerator(); }
		public void Clear() { Table.Clear(); }
		void ICollection<KeyValuePair<LuaValue, LuaValue>>.Add(KeyValuePair<LuaValue, LuaValue> item) { Add(item.Key, item.Value); }
		public bool Contains(KeyValuePair<LuaValue, LuaValue> item) { return TryGetValue(item.Key, out var v) && v.Equals(item.Value); }
		public void CopyTo(KeyValuePair<LuaValue, LuaValue>[] array, int arrayIndex) { this.ToList().CopyTo(array, arrayIndex); }
		public bool Remove(KeyValuePair<LuaValue, LuaValue> item) { return Contains(item) && Remove(item.Key); }
	}

	public sealed class LuaGlobalsTable : LuaTable
	{
		internal LuaGlobalsTable(LuaRuntime runtime, DynValue dyn)
			: base(runtime, dyn) { }
	}

	public sealed class LuaVararg : IList<LuaValue>, IDisposable
	{
		readonly List<LuaValue> values;

		public LuaVararg(IEnumerable<LuaValue> values, bool takeOwnership)
		{
			this.values = values.ToList();
		}

		public int Count => values.Count;
		public bool IsReadOnly => true;

		public LuaValue this[int index]
		{
			get => index < values.Count ? values[index] : LuaNil.Instance;
			set => throw new NotSupportedException();
		}

		public void Dispose() { }
		public bool Contains(LuaValue item) { return values.Contains(item); }
		public void CopyTo(LuaValue[] array, int arrayIndex) { values.CopyTo(array, arrayIndex); }
		public int IndexOf(LuaValue item) { return values.IndexOf(item); }
		public IEnumerator<LuaValue> GetEnumerator() { return values.GetEnumerator(); }
		IEnumerator IEnumerable.GetEnumerator() { return GetEnumerator(); }
		public void Add(LuaValue item) { throw new NotSupportedException(); }
		public void Clear() { throw new NotSupportedException(); }
		public void Insert(int index, LuaValue item) { throw new NotSupportedException(); }
		public bool Remove(LuaValue item) { throw new NotSupportedException(); }
		public void RemoveAt(int index) { throw new NotSupportedException(); }
	}

	public class LuaRuntime : IDisposable
	{
		internal readonly Script Script;
		public LuaGlobalsTable Globals { get; }

		static LuaRuntime()
		{
			// Scripts have no access to files or the console, which browsers don't support anyway
			Script.GlobalOptions.Platform = new LimitedPlatformAccessor();
		}

		public LuaRuntime()
		{
			Script = new Script(CoreModules.Preset_HardSandbox | CoreModules.ErrorHandling);
			Script.Globals.OwnerScript.Options.DebugPrint = Console.WriteLine;
			Globals = new LuaGlobalsTable(this, DynValue.NewTable(Script.Globals));
			Runtimes.Add(Script, this);

			// Lua 5.1 has this as a global, later versions moved it.
			if (Script.Globals.Get("unpack").IsNil())
				Script.Globals.Set("unpack", Script.Globals.Get("table").Table.Get("unpack"));
		}

		static readonly System.Runtime.CompilerServices.ConditionalWeakTable<Script, LuaRuntime> Runtimes = [];
		internal static LuaRuntime For(Script script) { return Runtimes.TryGetValue(script, out var runtime) ? runtime : null; }

		internal LuaVararg Guard(Func<DynValue> run)
		{
			try
			{
				return ToVararg(run());
			}
			catch (InterpreterException e)
			{
				throw new LuaException(e.DecoratedMessage ?? e.Message, e);
			}
		}

		LuaVararg ToVararg(DynValue result)
		{
			if (result.Type == DataType.Void)
				return new LuaVararg([], true);

			var values = result.Type == DataType.Tuple ? result.Tuple : [result];
			return new LuaVararg(values.Select(v => LuaValue.FromDyn(this, v)), true);
		}

		public LuaVararg DoString(string str) { return DoBuffer(str, null); }
		public LuaVararg DoBuffer(string str, string name) { return Guard(() => Script.DoString(str, null, name)); }
		public LuaTable CreateTable() { return new LuaTable(this, DynValue.NewTable(Script)); }

		public LuaFunction CreateFunctionFromDelegate(Delegate d)
		{
			Func<LuaVararg, object> invoke;
			if (d is Func<LuaVararg, LuaValue> direct)
				invoke = direct;
			else
			{
				var parameters = d.Method.GetParameters();
				invoke = args => d.DynamicInvoke(parameters.Select((p, i) => Convert(args[i], p.ParameterType)).ToArray());
			}

			return new LuaFunction(this, DynValue.NewCallback((_, args) =>
			{
				var luaArgs = new LuaVararg(args.GetArray().Select(a => LuaValue.FromDyn(this, a)), true);
				return Wrap(() => invoke(luaArgs) is LuaValue v ? v.Dyn : DynValue.Void);
			}));
		}

		static object Convert(LuaValue value, Type type)
		{
			if (type.IsInstanceOfType(value))
				return value;
			if (type == typeof(string))
				return value is LuaNil ? null : value.ToString();
			if (type == typeof(bool))
				return value.ToBoolean();

			return System.Convert.ChangeType(value.ToNumber() ?? 0, type);
		}

		/// <summary>Turns errors thrown by the game into Lua errors, so scripts see them with the right line number.</summary>
		internal static DynValue Wrap(Func<DynValue> run)
		{
			try
			{
				return run();
			}
			catch (InterpreterException)
			{
				throw;
			}
			catch (Exception e)
			{
				while (e is TargetInvocationException && e.InnerException != null)
					e = e.InnerException;

				if (e is InterpreterException)
					throw e;

				if (e is not LuaException)
					Console.WriteLine(e);

				throw new ScriptRuntimeException(e.Message);
			}
		}

		public void Dispose() { GC.SuppressFinalize(this); }
	}

	public sealed class MemoryConstrainedLuaRuntime : LuaRuntime
	{
		public long MemoryUse => 0;
		public long MaxMemoryUse { get; set; }
	}

	/// <summary>Maps Lua operations on game objects to the ILua*Binding interfaces they implement.</summary>
	sealed class ClrDescriptor : IUserDataDescriptor
	{
		public static readonly ClrDescriptor Instance = new();
		public string Name => "ClrObject";
		public Type Type => typeof(object);

		public DynValue Index(Script script, object obj, DynValue index, bool isDirectIndexing)
		{
			if (obj is not ILuaTableBinding table)
				throw new ScriptRuntimeException($"attempt to index a {obj.GetType().Name} value");

			var runtime = LuaRuntime.For(script);
			return LuaRuntime.Wrap(() => LuaValue.ToDyn(table[runtime, LuaValue.FromDyn(runtime, index)]));
		}

		public bool SetIndex(Script script, object obj, DynValue index, DynValue value, bool isDirectIndexing)
		{
			if (obj is not ILuaTableBinding table)
				return false;

			var runtime = LuaRuntime.For(script);
			LuaRuntime.Wrap(() =>
			{
				table[runtime, LuaValue.FromDyn(runtime, index)] = LuaValue.FromDyn(runtime, value);
				return DynValue.Void;
			});

			return true;
		}

		public string AsString(object obj)
		{
			return obj is ILuaToStringBinding s ? s.ToString(null).ToString() : obj?.ToString();
		}

		public DynValue MetaIndex(Script script, object obj, string metaname)
		{
			var runtime = LuaRuntime.For(script);
			switch (metaname)
			{
				case "__add": return obj is ILuaAdditionBinding add ? Binary(runtime, add.Add) : null;
				case "__sub": return obj is ILuaSubtractionBinding sub ? Binary(runtime, sub.Subtract) : null;
				case "__mul": return obj is ILuaMultiplicationBinding mul ? Binary(runtime, mul.Multiply) : null;
				case "__div": return obj is ILuaDivisionBinding div ? Binary(runtime, div.Divide) : null;
				case "__eq": return obj is ILuaEqualityBinding eq ? Binary(runtime, eq.Equals) : null;
				case "__lt": return obj is ILuaLessThanBinding lt ? Binary(runtime, lt.LessThan) : null;
				case "__le": return obj is ILuaLessThanOrEqualToBinding le ? Binary(runtime, le.LessThanOrEqualTo) : null;
				case "__unm": return obj is ILuaUnaryMinusBinding unm ? DynValue.NewCallback((_, _) => LuaRuntime.Wrap(() => unm.Minus(runtime).Dyn)) : null;
				case "__tostring":
					return obj is ILuaToStringBinding str ? DynValue.NewCallback((_, _) => LuaRuntime.Wrap(() => str.ToString(runtime).Dyn)) : null;
				default: return null;
			}
		}

		static DynValue Binary(LuaRuntime runtime, Func<LuaRuntime, LuaValue, LuaValue, LuaValue> op)
		{
			return DynValue.NewCallback((_, args) =>
				LuaRuntime.Wrap(() => op(runtime, LuaValue.FromDyn(runtime, args[0]), LuaValue.FromDyn(runtime, args[1])).Dyn));
		}

		public bool IsTypeCompatible(Type type, object obj) { return type.IsInstanceOfType(obj); }
	}
}

namespace Eluant.ObjectBinding
{
	public interface ILuaTableBinding { LuaValue this[LuaRuntime runtime, LuaValue key] { get; set; } }
	public interface ILuaToStringBinding { LuaValue ToString(LuaRuntime runtime); }
	public interface ILuaAdditionBinding { LuaValue Add(LuaRuntime runtime, LuaValue left, LuaValue right); }
	public interface ILuaSubtractionBinding { LuaValue Subtract(LuaRuntime runtime, LuaValue left, LuaValue right); }
	public interface ILuaMultiplicationBinding { LuaValue Multiply(LuaRuntime runtime, LuaValue left, LuaValue right); }
	public interface ILuaDivisionBinding { LuaValue Divide(LuaRuntime runtime, LuaValue left, LuaValue right); }
	public interface ILuaUnaryMinusBinding { LuaValue Minus(LuaRuntime runtime); }
	public interface ILuaEqualityBinding { LuaValue Equals(LuaRuntime runtime, LuaValue left, LuaValue right); }
	public interface ILuaLessThanBinding { LuaValue LessThan(LuaRuntime runtime, LuaValue left, LuaValue right); }
	public interface ILuaLessThanOrEqualToBinding { LuaValue LessThanOrEqualTo(LuaRuntime runtime, LuaValue left, LuaValue right); }
}
