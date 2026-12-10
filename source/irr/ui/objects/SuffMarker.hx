package irr.ui.objects;

import flixel.FlxSprite;
import flixel.util.FlxColor;
import irr.backend.Paths;

class SuffMarker extends FlxSprite {
	public function new(x:Float = 0, y:Float = 0, ?color:FlxColor = 0xFFFFFFFF) {
		super(x, y);
		loadGraphic(Paths.getImage('debug/marker'));
		offset.x += width / 2;
		offset.y += height / 2;
		this.color = color;
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);
	}
}
