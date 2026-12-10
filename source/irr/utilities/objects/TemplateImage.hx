package irr.utilities.objects;

import flixel.FlxSprite;
import irr.backend.Paths;

class TemplateImage extends FlxSprite {
	public function new(x:Float = 0, y:Float = 0, width:Float = 640, height:Float = 640, path:String = 'silhouette') {
        super(x, y);
        loadGraphic(Paths.getImage('ui/menus/utilities/$path'));
		setGraphicSize(Std.int(width), Std.int(height));
		updateHitbox();
	}
}
