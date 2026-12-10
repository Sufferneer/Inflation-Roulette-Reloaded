package irr.ui.objects;

import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.util.FlxColor;
import irr.backend.Paths;

class SuffTransitionBlock extends FlxSpriteGroup {
	public function new(x:Float, y:Float, suffix:String, size:Int = 160, color:FlxColor = 0xFF000000) {
		super(x, y);

		var bg:FlxSprite = new FlxSprite().makeGraphic(size, size, color);
		add(bg);

		var gold:FlxSprite = new FlxSprite().loadGraphic(Paths.getImage('ui/transitions/tiles/$suffix'));
		gold.setGraphicSize(size, size);
		gold.updateHitbox();
		gold.alpha = 0.1;
		add(gold);
    }

	public override function update(elapsed:Float) {
		super.update(elapsed);
	}
}