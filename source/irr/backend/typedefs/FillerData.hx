package irr.backend.typedefs;

typedef FillerData = {
	?displayColor:String,
	?gasColor:String,
	?liquidColor:String,

	?tintColor:String,
	
	?gurgles:FillerSoundData,
	?creaks:FillerSoundData,
	?belches:FillerSoundData,
	?leaks:FillerSoundData,
	?bursts:FillerSoundData, // "air"

	?gravityMultiplier:Float, // 1
	?stumbleForce:Float, // 0
	?navelLeaks:Bool, // false
	?npcOnPop:String, // ""
	?npcCountOnPop:Array<Int>,
	?npcSpawnLocationOnOverinflate:String,

	?particleType:String,
}
