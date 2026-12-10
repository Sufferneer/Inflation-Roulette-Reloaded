package irr.ui;

import flixel.FlxSubState;
import flixel.FlxG;
import irr.ui.plugins.Tooltip;

class SuffSubState extends FlxSubState {
	public function new() {
		super();

		camera = FlxG.cameras.list[FlxG.cameras.list.length - 1];
	}

	public override function close() {
		Tooltip.text = '';
		super.close();
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);
	}
}
