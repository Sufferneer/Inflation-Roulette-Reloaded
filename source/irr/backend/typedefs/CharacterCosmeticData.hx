package irr.backend.typedefs;

typedef CharacterCosmeticData = {
	spriteSheets:Array<String>,
	animations:Array<CharacterAnimationData>,
	?belchThreshold:Int,
	?leakThreshold:Int,
	?navelLeakThreshold:Int,
	?gurgleThreshold:Int,
	?creakThreshold:Int,
	?voicePitch:Float,
	?antialiasing:Bool,
	?disablePopping:Bool,
	?disableNpcSpawning:Bool,
	?poppingVelocityMultiplier:Array<Float>,
	?poppingGravityMultiplier:Float,
	?bounceScale:Float,
	?bounceFrames:Int,

	?originPosition:Array<Float>,
	?poppedCameraOffset:Array<Float>,
	?cameraOffset:Array<Float>,
	?particleOffsets:CharacterParticleOffsetsData
}
