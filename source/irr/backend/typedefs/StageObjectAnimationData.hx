package irr.backend.typedefs;

typedef StageObjectAnimationData = {
	name:String,
	prefix:String,
	?fps:Int,
	?indices:Array<Int>,
	?loop:Bool,
	?hideCharacter:String, // Hide this graphic when this character is in the game.
	?showCharacter:String // Show this graphic when this character is in the game.
}
