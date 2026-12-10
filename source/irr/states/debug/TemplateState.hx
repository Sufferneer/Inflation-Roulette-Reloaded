package irr.states.debug;

import irr.ui.objects.SuffIconButton;
import irr.ui.SuffState;
import flixel.FlxG;
import irr.backend.Controls;

class TemplateState extends SuffState {
	var exiting:Bool = false;
	var exitButton:SuffIconButton;

	public override function create() {
		super.create();

		exitButton = new SuffIconButton(20, 20, 'buttons/exit', null, 2);
		exitButton.x = FlxG.width - exitButton.width - 20;
		exitButton.onClick = function() {
			exitMenu();
		};
		add(exitButton);
	}

	function exitMenu() {
		if (exiting)
			return;
		exiting = true;
		SuffState.switchState(new MainMenuState());
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);

		if (Controls.justPressed('exit')) {
			exitMenu();
		}
	}
}
