package irr.ui.objects;

import flixel.FlxSprite;
import irr.backend.Paths;

class Coin extends FlxSprite {
	public function new(x:Float = 0, y:Float = 0, size:Int = 80) {
        super(x, y);
		frames = Paths.getSparrowAtlas('ui/icons/game/coin');
		animation.addByPrefix('idle', 'coin0', 24);
		animation.play('idle');
		setGraphicSize(size, size);
		updateHitbox();
    }
}