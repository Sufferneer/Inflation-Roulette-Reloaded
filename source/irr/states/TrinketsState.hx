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
import flixel.FlxCamera;
import irr.backend.ScreenSafeArea;
import flixel.util.FlxTimer;

class TrinketsState extends SuffState {
	var shopkeeper:FlxSprite;
	var dialogueBox:DialogueBox;

	var camGame:FlxCamera;
	var camHUD:FlxCamera;

	public override function create() {
		Paths.clearUnusedMemory();
		Paths.clearStoredMemory();

		camGame = new FlxCamera();
		camHUD = new FlxCamera();
		camHUD.bgColor.alpha = 0;

		FlxG.cameras.reset(camGame);
		FlxG.cameras.add(camHUD, false);

		super.create();

		WindowUtil.setTitle(Language.getPhrase('trinketsMenu.windowDisplay'));

		FlxG.camera.follow(cameraPosLerped, LOCKON);

		var bg:FlxSprite = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/bg'));
		bg.setGraphicSize(FlxG.width + 64, FlxG.height + 64);
		bg.updateHitbox();
		bg.screenCenter();
		bg.scrollFactor.set(0.6, 0.6);
		add(bg);

		shopkeeper = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/shopkeeper'));
		shopkeeper.screenCenter(X);
		shopkeeper.y = FlxG.height - shopkeeper.height + 32;
		add(shopkeeper);

		var desk:FlxSprite = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/desk'));
		desk.screenCenter(X);
		desk.y = FlxG.height - desk.height + 32;
		add(desk);

		dialogueBox = new DialogueBox(0, 0, FlxG.width - 80, FlxG.height / 4);
		dialogueBox.screenCenter(X);
		dialogueBox.y = FlxG.height - dialogueBox.height - 40;
		dialogueBox.camera = camHUD;
		dialogueBox.setQueue(Language.getPhraseArray('trinketsMenu.dialogue.firstOpen'));
		add(dialogueBox);

		new FlxTimer().start(0.2, function(_) {
			dialogueBox.nextDialogue();
		});

		SuffState.playMusic('trinkets');
	}

	function exitMenu() {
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
