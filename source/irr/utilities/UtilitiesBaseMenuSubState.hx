package irr.utilities;

import irr.ui.SuffSubState;
import irr.backend.Controls;

class UtilitiesBaseMenuSubState extends SuffSubState {
	public function new() {
		super();
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);
		if (Controls.justPressed('exit'))
			leaveMenu();
	}

	public function leaveMenu() {
		close();
	}
}
