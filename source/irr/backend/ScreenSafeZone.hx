package irr.backend;

import flixel.FlxG;

class ScreenSafeZone {
	public static var X:Int = 0;
	public static var Y:Int = 0;

	public static function recalculateConstants() {
		X = Std.int((FlxG.width * Preferences.data.screenSafeZone * 0.2) / 2);
		Y = Std.int((FlxG.height * Preferences.data.screenSafeZone * 0.2) / 2);
	}
}
