package irr.states;

import irr.ui.objects.DialogueBox;
import irr.ui.SuffState;
import irr.backend.Paths;
import irr.backend.WindowUtil;
import irr.backend.Language;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxPoint;
import flixel.FlxObject;
import flixel.math.FlxMath;
import irr.backend.Controls;

class TrinketState extends SuffState {
	var enableInput:Bool = false;
	var dialogueBox:DialogueBox;
	public override function create() {
		Paths.clearUnusedMemory();
		Paths.clearStoredMemory();

		super.create();

		WindowUtil.setTitle(Language.getPhrase('trinketsMenu.windowDisplay'));

		FlxG.camera.follow(cameraPosLerped, LOCKON);

		var bg:FlxSprite = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/bg'));
		bg.setGraphicSize(FlxG.width, FlxG.height);
		bg.updateHitbox();
		bg.screenCenter();
		add(bg);

		dialogueBox = new DialogueBox(0, 0, FlxG.width - 80, FlxG.height / 3);

		SuffState.playMusic('trinkets');
	}

	function exitMenu() {
		if (!enableInput)
			return;
		enableInput = true;
		SuffState.playMusic('mainMenu');
		SuffState.switchState(new MainMenuState());
	}

	var cameraPos:FlxPoint = new FlxPoint(FlxG.width / 2, FlxG.height / 2);
	var cameraPosOffset:FlxPoint = new FlxPoint(0, 0);
	var cameraPosLerped:FlxObject = new FlxObject(FlxG.width / 2, FlxG.height / 2);

	public override function update(elapsed:Float) {
		super.update(elapsed);

		#if FLX_ACCELEROMETER
		if (FlxG.accelerometer.isSupported) {
			cameraPos.x = FlxG.width / 2 + (FlxG.accelerometer.x) * 64;
			cameraPos.y = FlxG.height / 2 + (FlxG.accelerometer.y) * 32;
		} else #end {
			cameraPos.x = FlxG.width / 2 + (FlxG.mouse.getScreenPosition().x - FlxG.width / 2) / 32;
			cameraPos.y = FlxG.height / 2 + (FlxG.mouse.getScreenPosition().y - FlxG.height / 2) / 16;
		}

		cameraPosLerped.x = FlxMath.lerp(cameraPosLerped.x, cameraPos.x - cameraPosOffset.x, elapsed * 8);
		cameraPosLerped.y = FlxMath.lerp(cameraPosLerped.y, cameraPos.y - cameraPosOffset.y, elapsed * 8);

		if (Controls.justPressed('exit')) {
			exitMenu();
		}
	}
}
