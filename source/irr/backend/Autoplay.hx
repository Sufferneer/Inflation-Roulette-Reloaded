package irr.backend;

import flixel.util.FlxTimer;
import flixel.FlxG;

class Autoplay {
	public function new() {}

	public static function action(func:Void->Void, ?delay:Float = 0) {
		#if _AUTOPLAY
		new FlxTimer().start(delay + FlxG.random.float(0.5, 2), function(_) {
			func();
		});
		#end
	}
}
