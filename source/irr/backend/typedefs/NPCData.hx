package irr.backend.typedefs;

import irr.backend.enums.AchievementTier;
import irr.backend.enums.AchievementType;

typedef NPCData = {
	?copyCharacterId:Bool,
	?mergeable:Bool,
	?mergedNpc:String,
	?mergeChance:Float,
	?walkSpeed:Float,
	?idleDuration:Array<Float>,
	?sizeMultiplier:Array<Float>,
	?originPosition:Array<Float>,
	?tauntChance:Float,
	?gravityMultiplier:Float,
	?restitution:Float,
	?friction:Float,
	?hitboxSize:Array<Float>,
	?animations:Array<CharacterAnimationData>
}
