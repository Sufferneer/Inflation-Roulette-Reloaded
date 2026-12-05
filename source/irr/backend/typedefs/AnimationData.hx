package irr.backend.typedefs;

typedef AnimationData = {
	name:String,
	prefix:String,
	?fps:Int,
	?indices:Array<Int>,
	?loop:Bool,
	?soundPaths:Array<String>,
	?autoPitch:Bool,
	?bouncy:Bool
}
