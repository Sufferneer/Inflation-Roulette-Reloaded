package irr.ui.objects;

import flixel.FlxSprite;
import irr.backend.Paths;

class GameIcon extends FlxSprite {
	public function new(x:Float, y:Float, tag:String, size:Int = 100) {
        super(x, y);
		loadGraphic(Paths.getImage('ui/icons/$tag'));
		setGraphicSize(size, size);
		updateHitbox();
    }
}