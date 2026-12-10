package irr.ui.objects;

import flixel.graphics.FlxGraphic;
import irr.backend.Paths;

class SuffIconButton extends SuffButton {
	public function new(x:Float, y:Float, icon:String, hoveredIcon:String = null, scale:Float = 1, visibleBG:Bool = true) {
		var image:FlxGraphic = Paths.getImage('ui/icons/$icon');
		var hoveredImage:FlxGraphic = image;
		if (hoveredIcon != null)
			hoveredImage = Paths.getImage('ui/icons/$hoveredIcon');

		super(x, y, null, image, hoveredImage, Std.int(image.width * scale), Std.int(image.height * scale), visibleBG);
	}

	override function update(elapsed:Float) {
		super.update(elapsed);
	}
}
