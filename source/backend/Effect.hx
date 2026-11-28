package backend;

import tjson.TJSON as Json;

class Effect {
	public var id:String = 'nameless';
	public var duration:UInt = 0;
	public var amplifier:UInt = 0;
	public var parameters:Map<String, Dynamic> = [];

	public function new(id:String, duration:Int = 0, amplifier:Int = 0, parameters:Map<String, Dynamic> = null) {
		this.id = id;
		this.duration = duration;
		this.amplifier = amplifier;
		if (parameters != null)
			this.parameters = parameters;
	}

	public function getString(param:String):Null<String> {
		if (!this.parameters.exists(param))
			return null;
		var data:String = cast Std.string(this.parameters.get(param));
		return data;
	}

	public function getInt(param:String):Null<Int> {
		if (!this.parameters.exists(param))
			return null;
		var data:Int = cast Std.int(this.parameters.get(param));
		return data;
	}

	public function getFloat(param:String):Null<Float> {
		if (!this.parameters.exists(param))
			return null;
		var data:Float = cast this.parameters.get(param);
		return data;
	}

	public function getStringArray(param:String):Null<Array<String>> {
		if (!this.parameters.exists(param))
			return null;
		var data:Array<String> = cast this.parameters.get(param);
		return data;
	}

	public function getIntArray(param:String):Null<Array<Int>> {
		if (!this.parameters.exists(param))
			return null;
		var data:Array<Int> = cast this.parameters.get(param);
		return data;
	}

	public function getFloatArray(param:String):Null<Array<Float>> {
		if (!this.parameters.exists(param))
			return null;
		var data:Array<Float> = cast this.parameters.get(param);
		return data;
	}

	public function getRaw(param:String):Null<Dynamic> {
		if (!this.parameters.exists(param))
			return null;
		return this.parameters.get(param);
	}

	public function toString():String {
		return 'Effect(id: ${id}, duration: ${duration}, parameters: ${parameters})';
	}
}
