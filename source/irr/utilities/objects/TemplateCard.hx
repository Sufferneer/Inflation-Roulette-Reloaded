package irr.utilities.objects;

import flixel.FlxSprite;
import irr.backend.Paths;
import flixel.FlxG;
import irr.backend.Gameplay;

enum TemplateCardType {
	BACKGROUND;
	CHARACTER;
	BANNER;
}

class TemplateCard extends FlxSprite {
	public var type:TemplateCardType = CHARACTER;

	public function new(x:Float = 0, y:Float = 0, type:TemplateCardType = CHARACTER) {
		var id = FlxG.random.getObject(Gameplay.unlockedCharacterList);
		this.type = type;
		super(x, y);

		switch (type) {
			case CHARACTER:
				frames = Paths.getSparrowAtlas('ui/menus/characterSelect/cards/$id/character');
				animation.addByPrefix('idle', 'idle', 24);
				animation.addByPrefix('selected', 'selected', 24);
				animation.play('idle');
				updateHitbox();
			case BANNER:
				frames = Paths.getSparrowAtlas('ui/menus/characterSelect/banners/$id');
				animation.addByPrefix('idle', 'idle', 24);
				animation.addByPrefix('selected', 'selected', 24); // For simplicity
				animation.play('idle');
				updateHitbox();
			default:
				loadGraphic(Paths.getImage('ui/menus/characterSelect/cards/$id/bg'));
		}
	}

	public function playAnim(name:String, forced:Bool = false, reversed:Bool = false, firstFrame:Int = 0) {
		if (type == BACKGROUND)
			return;
		animation.play(name, forced, reversed, firstFrame);
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);
	}
}
