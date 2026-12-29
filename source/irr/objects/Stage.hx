package irr.objects;

import flixel.FlxBasic;
import irr.states.PlayState;
import irr.backend.typedefs.StageData;
import tjson.TJSON as Json;
import irr.backend.typedefs.StageObjectData;
import irr.backend.typedefs.CharacterAnimationData;
import irr.backend.Gameplay;
import irr.backend.StageRules;
import irr.backend.Paths;
import irr.backend.Preferences;
import flixel.FlxSprite;
import flixel.FlxG;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import irr.backend.typedefs.StageObjectAnimationData;

using StringTools;

class Stage extends FlxBasic {
	private var game(get, never):PlayState;
	public var data:StageData;
	public var objects:Map<String, StageSprite> = new Map<String, StageSprite>();
	public var dynamicObjects:Map<String, StageSprite> = new Map<String, StageSprite>();
	
	public var elapsedTime:Float = 0;

	public function new(id:String = 'reloaded') {
		data = cast Json.parse(Paths.getTextFromFile('data/stages/$id.json'));
		data.id = id;
		if (data.music == null)
			data.music = 'stages/${data.id}';
		var musicPath = Paths.getMusicPath(data.music);
		if (!Paths.fileExists(musicPath)) {
			trace('Specialized music path for stage ($musicPath) does not exist. Using default game music path');
			data.music = 'stages/default';
		}
		if (Preferences.data.enableStageRules)
			Gameplay.currentStageRules = new StageRules(data.rules);
		else
			Gameplay.currentStageRules = new StageRules(null);
		super();
	}

	public function load() {
		var backgroundObjects:Array<StageObjectData> = data.backgroundObjects;
		var tableObjects:Array<StageObjectData> = data.tableObjects;
		var foregroundObjects:Array<StageObjectData> = data.foregroundObjects;
		for (object in backgroundObjects) {
			if (Preferences.data.decreaseDetail) {
				if (object.hideInDecreaseDetail == true)
					continue;
			} else {
				if (object.showInDecreaseDetail == true)
					continue;
			}
			var obj:StageSprite = loadObject(object, data.id);
			addBehindCharacters(object.id, obj);
		}
		trace('Loaded background objects');
		for (object in tableObjects) {
			if (Preferences.data.decreaseDetail) {
				if (object.hideInDecreaseDetail == true)
					continue;
			} else {
				if (object.showInDecreaseDetail == true)
					continue;
			}
			var obj:StageSprite = loadObject(object, data.id);
			addBehindGun(object.id, obj);
		}
		trace('Loaded table objects');
		for (object in foregroundObjects) {
			if (Preferences.data.decreaseDetail) {
				if (object.hideInDecreaseDetail == true)
					continue;
			} else {
				if (object.showInDecreaseDetail == true)
					continue;
			}
			var obj:StageSprite = loadObject(object, data.id);
			addObject(object.id, obj);
		}
		trace('Loaded foreground objects');
	}

	public static function parsePosition(object:FlxSprite, pos:Array<String>):Array<Float> {
		var x:Float = 0;
		var y:Float = 0;
		if (pos[0].startsWith('c')) {
			var subtract:Bool = false;
			var arr = pos[0].split('+');
			if (arr.length <= 1) {
				arr = arr[0].split('-');
				subtract = true;
			}
			if (arr.length <= 1) {
				arr.push('0');
				subtract = false;
			}
			x = (FlxG.width - object.width) / 2 + Std.parseFloat(arr[1].trim()) * (subtract ? -1 : 1);
		} else {
			x = Std.parseFloat(pos[0]);
		}
		if (pos[1].startsWith('c')) {
			var subtract:Bool = false;
			var arr = pos[1].split('+');
			if (arr.length <= 1) {
				arr = arr[0].split('-');
				subtract = true;
			}
			if (arr.length <= 1) {
				arr.push('0');
				subtract = false;
			}
			y = (FlxG.height - object.height) / 2 + Std.parseFloat(arr[1].trim()) * (subtract ? -1 : 1);
		} else {
			y = Std.parseFloat(pos[1]);
		}
		return [x, y];
	}

	public static function loadObject(objectData:StageObjectData, stageID:String = 'classic'):StageSprite {
		var object:StageSprite = new StageSprite();
		if (objectData.walkStep != null)
			object.walkStep = objectData.walkStep;
		if (objectData.walkMovement != null)
			object.walkMovement = objectData.walkMovement;
		object.randomAnimOnRespawn = !(!objectData.randomAnimOnRespawn);
		if (objectData.respawnTime != null)
			object.respawnTime = objectData.respawnTime;
		var graphic = Paths.getImage('game/stages/$stageID/' + objectData.graphic);
		var graphicPath = 'game/stages/$stageID/' + objectData.graphic;
		if (graphic == null) {
			graphic = Paths.getImage('game/stages/' + objectData.graphic);
			graphicPath = 'game/stages/' + objectData.graphic;
		}
		if (objectData.animations != null) {
			object.frames = Paths.getSparrowAtlas(graphicPath);
			var animations:Array<StageObjectAnimationData> = cast objectData.animations;
			for (animData in animations) {
				if (animData.indices != null && animData.indices.length > 0)
					object.animation.addByIndices(animData.name, animData.prefix, animData.indices, '', animData.fps ?? 24, animData.loop ?? true);
				else
					object.animation.addByPrefix(animData.name, animData.prefix, animData.fps ?? 24, animData.loop ?? true);

				if (animData.hideCharacter != null) {
					if (Gameplay.currentCharacterList.contains(animData.hideCharacter))
						object.animBlacklist.push(animData.name);
				}
				if (animData.showCharacter != null) {
					if (!Gameplay.currentCharacterList.contains(animData.showCharacter))
						object.animBlacklist.push(animData.name);
				}
			}
			if (objectData.randomAnim == true)
				object.animation.play(object.getRandomAnimation(), true);
			else
				object.animation.play(animations[0].name, true);
		} else {
			object.loadGraphic(Paths.getImage(graphicPath));
		}
		if (objectData.reactionTime != null && objectData.reactionTime >= 0) {
			object.reactionTime = objectData.reactionTime;
			object.animation.onFinish.add(function (animName:String) {
				if (animName == 'idle' || !object.animBackToIdle)
					return;
				object.animation.play('idle', true);
			});
		}
		if (objectData.shader != null) {
			object.shader = Paths.getShader(objectData.shader);
		}
		if (objectData.scrollFactor != null && objectData.scrollFactor.length == 2)
			object.scrollFactor.set(objectData.scrollFactor[0], objectData.scrollFactor[1]);
		if (objectData.hideCharacter != null)
			object.visible = !Gameplay.currentCharacterList.contains(objectData.hideCharacter);
		if (objectData.showCharacter != null)
			object.visible = Gameplay.currentCharacterList.contains(objectData.showCharacter);
		if (objectData.scale != null) {
			if (objectData.scale.length == 2)
				object.scale.set(objectData.scale[0], objectData.scale[1]); else if (objectData.scale.length == 1)
				object.scale.set(objectData.scale[0], objectData.scale[0]);
		}
		if (objectData.updateHitbox == true)
			object.updateHitbox();
		if (objectData.offset != null && objectData.offset.length == 2)
			object.offset.set(objectData.offset[0], objectData.offset[1]);
		if (objectData.origin != null && objectData.origin.length == 2)
			object.origin.set(objectData.origin[0], objectData.origin[1]);
		if (objectData.color != null)
			object.color = FlxColor.fromString(objectData.color);
		if (objectData.alpha != null)
			object.alpha = objectData.alpha;
		if (!Preferences.data.decreaseDetail) {
			if (objectData.blend != null)
				object.blend = objectData.blend.toLowerCase();
		}
		if (objectData.flipX != null)
			object.flipX = objectData.flipX;
		if (objectData.flipY != null)
			object.flipY = objectData.flipY;
		if (objectData.angle != null)
			object.angle = objectData.angle;
		if (objectData.velocity != null && objectData.velocity.length == 2)
			object.velocity.set(objectData.velocity[0], objectData.velocity[1]);
		if (objectData.angularVelocity != null)
			object.angularVelocity = objectData.angularVelocity;
		object.antialiasing = (objectData.antialiasing == true) && !Preferences.data.enableForcedAliasing;
		var pos = parsePosition(object, objectData.position);
		object.x = pos[0];
		object.y = pos[1];
		object.originalPosition.set(pos[0], pos[1]);

		trace('Stage object loaded: $objectData');
		return object;
	}

	override public function update(elapsed:Float) {
		super.update(elapsed);

		elapsedTime += elapsed;
	}

	public function dynamicPlayAnim(animName:String = 'idle', animBackToIdle:Bool = true, force:Bool = true, delayMultiplier:Float = 1) {
		if (dynamicObjects == [])
			return;
		for (tag => object in dynamicObjects) {
			if (object.animation.getByName(animName) == null)
				continue;
			object.animBackToIdle = animBackToIdle;
			new FlxTimer().start(FlxG.random.float(0, object.reactionTime) * delayMultiplier, function(_)
			object.animation.play(animName, force));
		}
	}

	inline public function registerObject(tag:String, object:StageSprite) {
		objects.set(tag, object);
		if (object.reactionTime >= 0)
			dynamicObjects.set(tag, object);
	}

	inline public function addObject(tag:String, object:StageSprite) {
		registerObject(tag, object);
		return game.add(object);
	}

	inline public function addBehindGun(tag:String, object:StageSprite) {
		registerObject(tag, object);
		return game.members.insert(game.members.indexOf(game.pumpGun), object);
	}

	inline public function addBehindCharacters(tag:String, object:StageSprite) {
		registerObject(tag, object);
		return game.members.insert(game.members.indexOf(game.characterGroup), object);
	}

	private function get_game() {
		return cast FlxG.state;
	}
}