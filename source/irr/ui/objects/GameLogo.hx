package irr.ui.objects;

import irr.backend.Preferences;
import flixel.FlxSprite;
import irr.backend.Paths;

class GameLogo extends FlxSprite {
	public static final logoScale:Float = 0.4;

    public function new(x, y) {
        super(x, y);

		antialiasing = !Preferences.data.enableForcedAliasing;

		loadGraphic(Paths.getImage('ui/menus/gameLogo'));
		scale.set(logoScale, logoScale);
		updateHitbox();
	}
}