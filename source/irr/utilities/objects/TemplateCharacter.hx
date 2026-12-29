package irr.utilities.objects;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.graphics.frames.FlxAtlasFrames;
import irr.backend.Gameplay;
import irr.backend.Paths;
import irr.backend.Preferences;
import irr.backend.typedefs.CharacterCosmeticData;
import tjson.TJSON as Json;

using StringTools;

class TemplateCharacter extends FlxSprite {
	public function new(animName:String = '', x:Float = 0, y:Float = 0) {
		var id:String = getRandomId(animName);
		var cosmeticJson:CharacterCosmeticData = cast Json.parse(Paths.getTextFromFile('data/characters/' + id + '/cosmetic.json'));
		var combinedAtlas:FlxAtlasFrames = Paths.getSparrowAtlas('game/characters/$id/${cosmeticJson.spriteSheets[0]}');
		for (i in 1...cosmeticJson.spriteSheets.length) {
			var atlas:FlxAtlasFrames = Paths.getSparrowAtlas('game/characters/$id/${cosmeticJson.spriteSheets[i]}');
			combinedAtlas.addAtlas(atlas, false);
		}
		var animationsArray = cosmeticJson.animations;

		super(x, y);

		frames = combinedAtlas;
		antialiasing = (!Preferences.data.enableForcedAliasing) ? !(!cosmeticJson.antialiasing) : false;
		if (animationsArray != null && animationsArray.length > 0) {
			for (anim in animationsArray) {
				var animName:String = '' + anim.name;
				var animPrefix:String = '' + anim.prefix + '0'; // Prevent wocky shit from happening
				var animFps:Int = anim.fps;
				var animIndices:Array<Int> = anim.indices;
				if (animIndices != null && animIndices.length > 0) {
					animation.addByIndices(animName, animPrefix, animIndices, "", animFps, true);
				} else {
					animation.addByPrefix(animName, animPrefix, animFps, true);
				}
			}
		} else {
			trace('Character $id has no animations');
			animation.addByPrefix('idle0', 'idle0', 24);
		}
	}

	function getRandomId(animName:String):String {
		var idRollPool:Array<String> = Gameplay.unlockedCharacterList.copy();
		if (animName.startsWith('skillAssault'))
			idRollPool = ['synda'];
		else if (animName.startsWith('skillAmnesia'))
			idRollPool = ['shib'];
		else if (animName.endsWith('5'))
			idRollPool = ['chester', 'bun'];
		else if (animName.endsWith('4'))
			idRollPool.remove('asimo');
		return FlxG.random.getObject(idRollPool);
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);
	}

	public function hasAnim(AnimName:String):Bool {
		return (animation.getByName(AnimName) != null);
	}

	public function playAnim(AnimName:String, Force:Bool = true, Reversed:Bool = false, Frame:Int = 0):Void {
		if (!hasAnim(AnimName)) {
			trace('Animation [${AnimName}] does not exist');
			playAnim('idle0');
			return;
		}
		animation.play(AnimName, Force, Reversed, Frame);
	}
}
