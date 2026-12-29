package irr.utilities.states;

import irr.ui.addons.SuffUIButton;
import tjson.TJSON as Json;
import irr.substates.ChoicePrompt;
import irr.backend.typedefs.StageData;
import irr.backend.typedefs.StageObjectData;
import irr.objects.Stage;
import irr.utilities.objects.CharacterDummy;
import irr.ui.addons.SuffUIWidget;
import irr.utilities.enums.StageEditorObjectType;
#if _ALLOW_UTILITIES
import irr.backend.FileDialogHandler;
#end
import Main;
import flixel.FlxCamera;
import flixel.FlxObject;
import flixel.group.FlxContainer;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.FlxG;
import irr.backend.WindowUtil;
import irr.backend.Language;
import sys.io.File;
import irr.backend.Paths;
import flixel.math.FlxMath;
import irr.ui.plugins.CursorHandler;
import irr.backend.Controls;
import irr.ui.SuffState;
import openfl.filters.ShaderFilter;
import flixel.addons.display.FlxRuntimeShader;
import irr.backend.Preferences;

using StringTools;

class StagePreviewerState extends UtilitiesBaseMenuState {
	public static final version:String = '2.0.0';

	public static var stageData:StageData;

	var camGame:FlxCamera;
	var camGameShader:FlxRuntimeShader;
	var camHUD:FlxCamera;
	var camFollow:FlxObject;

	var characterGroup:FlxTypedContainer<CharacterDummy>;
	var objectsOrder:Array<String> = [];
	var objects:Map<String, FlxSprite> = [];
	var pumpGun:FlxSprite;

	var cameraTxt:FlxText;

	function getPath() {
		return UtilitiesBaseMenuState.loadedPath;
	}

	public override function create() {
		camGame = new FlxCamera();
		camHUD = new FlxCamera();
		camHUD.bgColor.alpha = 0;

		FlxG.cameras.reset(camGame);
		FlxG.cameras.add(camHUD, false);
		FlxG.cameras.setDefaultDrawTarget(camGame, true);

		super.create();
		WindowUtil.setTitle(Language.getPhrase('utilitiesMenu.windowDisplay'), Language.getPhrase('utilitiesMenu.stagePreviewer'));

		escapeToLeave = false;

		stageData = cast Json.parse(File.getContent(getPath()));

		camFollow = new FlxObject(FlxG.width / 2, FlxG.height / 2, 1, 1);
		FlxG.camera.follow(camFollow, LOCKON, 1);
		remove(bg);

		characterGroup = new FlxTypedContainer<CharacterDummy>();
		for (i in 0...4) {
			var dummy:CharacterDummy = new CharacterDummy();
			characterGroup.add(dummy);
		}
		add(characterGroup);

		pumpGun = new FlxSprite().loadGraphic(Paths.getImage('game/pumpGun'));
		add(pumpGun);

		cameraTxt = new FlxText(16, 16, '[0, 0]\n1.0', 32);
		cameraTxt.camera = camHUD;
		cameraTxt.y = FlxG.height - cameraTxt.height - 16;

		reloadBG();
		remove(exitButton);
		generateStageUI();
		generateObjectListUI();
		add(cameraTxt);
		updateCameraTxt();
	}

	function moveCamera(deltaX:Float = 0, deltaY:Float = 0) {
		camFollow.x = Math.round(FlxMath.bound(
			camFollow.x + deltaX / FlxG.camera.zoom,
			FlxG.camera.minScrollX + FlxG.width / 2 / FlxG.camera.zoom,
			FlxG.camera.maxScrollX - FlxG.width / 2 / FlxG.camera.zoom
		));
		camFollow.y = Math.round(FlxMath.bound(
			camFollow.y + deltaY / FlxG.camera.zoom,
			FlxG.camera.minScrollY + FlxG.height / 2 / FlxG.camera.zoom,
			FlxG.camera.maxScrollY - FlxG.height / 2 / FlxG.camera.zoom
		));
		updateCameraTxt();
	}

	function zoomCamera(delta:Float = 0) {
		FlxG.camera.zoom = FlxG.camera.zoom + delta;
		updateCameraTxt();
	}

	function updateCameraTxt() {
		cameraTxt.text = '[${Math.round(camFollow.x)}, ${Math.round(camFollow.y)}]\n${FlxMath.roundDecimal(FlxG.camera.zoom, 2)}';
	}

	public function addObject(tag:String, object:FlxSprite) {
		objectsOrder.unshift(tag);
		objects.set(tag, object);
		object.active = true;
		return add(object);
	}

	public function addBehindGun(tag:String, object:FlxSprite) {
		objectsOrder.unshift(tag);
		objects.set(tag, object);
		object.active = true;
		return members.insert(members.indexOf(pumpGun), object);
	}

	public function addBehindCharacters(tag:String, object:FlxSprite) {
		objectsOrder.unshift(tag);
		objects.set(tag, object);
		object.active = true;
		return members.insert(members.indexOf(characterGroup), object);
	}

	function reloadBG() {
		var lePath = getPath();
		stageData = cast Json.parse(File.getContent(lePath));
		stageData.id = haxe.io.Path.withoutExtension(haxe.io.Path.withoutDirectory(lePath));
		trace(stageData.id);
		for (obj in objects) {
			if (obj != pumpGun)
				members.remove(obj);
		}
		objectsOrder.resize(0);
		var backgroundObjects:Array<StageObjectData> = stageData.backgroundObjects;
		var tableObjects:Array<StageObjectData> = stageData.tableObjects;
		var foregroundObjects:Array<StageObjectData> = stageData.foregroundObjects;
		for (object in backgroundObjects) {
			var obj:FlxSprite = Stage.loadObject(object, stageData.id);
			addBehindCharacters(object.id, obj);
		}
		for (i in 1...5) {
			var tag = 'character' + i;
			objectsOrder.unshift(tag);
			objects.set(tag, characterGroup.members[i - 1]);
		}
		for (object in tableObjects) {
			var obj:FlxSprite = Stage.loadObject(object, stageData.id);
			addBehindGun(object.id, obj);
		}
		objectsOrder.unshift('pumpGun');
		objects.set('pumpGun', pumpGun);
		for (object in foregroundObjects) {
			var obj:FlxSprite = Stage.loadObject(object, stageData.id);
			addObject(object.id, obj);
		}
		for (num => char in characterGroup) {
			if ((stageData?.formatVersion ?? '1.0.0') == '1.0.0')
				char.x = Std.int(FlxMath.lerp(stageData.characterX[0], stageData.characterX[1], num / 3));
			else
				char.x = Std.int(FlxMath.lerp(FlxG.width / 2 + stageData.characterX[0], FlxG.width / 2 + stageData.characterX[1], num / 3));
			char.y = stageData.characterY;
		}
		pumpGun.x = characterGroup.members[0].x - pumpGun.width / 2;
		pumpGun.y = stageData.gunY;
		pumpGun.scrollFactor.set(stageData.gunScrollFactor[0], stageData.gunScrollFactor[1]);

		if ((stageData?.formatVersion ?? '1.0.0') == '1.0.0') {
			FlxG.camera.setScrollBoundsRect(stageData.cameraBounds[0], stageData.cameraBounds[1], stageData.cameraBounds[2], stageData.cameraBounds[3]);
		} else {
			FlxG.camera.setScrollBoundsRect(
				FlxG.width / 2 + stageData.cameraBounds[0] - stageData.cameraBounds[2] / 2,
							   FlxG.height / 2 + stageData.cameraBounds[1] - stageData.cameraBounds[3] / 2,
				stageData.cameraBounds[2],
				stageData.cameraBounds[3]
			);
		}
		if (stageData?.cameraShader != null && stageData?.cameraShader != '' && Preferences.data.enableGLSL) {
			camGameShader = Paths.getShader(stageData.cameraShader);
			camGame.filters = [new ShaderFilter(camGameShader)];
		}

		camFollow.x = Std.int(FlxG.width / 2);
		camFollow.y = Std.int(FlxG.height / 2);
		FlxG.camera.zoom = 1;

		moveCamera();
		zoomCamera();

		trace(objectsOrder);
	}

	var stageUI:SuffUIWidget;

	function generateStageUI() {
		stageUI = new SuffUIWidget(970, 10, 250, 300);
		stageUI.setLabelText(Language.getPhrase('stagePreviewer.stage'));
		stageUI.camera = camHUD;
		stageUI.draggable = false;
		stageUI.x = FlxG.width - stageUI.width - 10;
		add(stageUI);

		var text:FlxText = new FlxText(20, 40, stageUI.width - 40, Language.getPhrase('stagePreviewer.stage.description'), 16);
		stageUI.addObject(text);

		var exitButton = new SuffUIButton(Language.getPhrase('stagePreviewer.exit'), function () {
			leaveMenu();
		});
		exitButton.resize(stageUI.width - 40, 32);
		exitButton.color = 0xFF2020;
		exitButton.label.color = 0xFFFFFF;
		exitButton.x = 20;
		exitButton.y = stageUI.height - exitButton.height - 20;

		var screenshotButton = new SuffUIButton(Language.getPhrase('stagePreviewer.screenshot'), function () {
			screenShot();
		});
		screenshotButton.resize(exitButton.width, exitButton.height);
		screenshotButton.x = 20;
		screenshotButton.y = exitButton.y - screenshotButton.height - 5;

		var reloadButton = new SuffUIButton(Language.getPhrase('stagePreviewer.reload'), function () {
			reloadBG();
		});
		reloadButton.resize(exitButton.width, exitButton.height);
		reloadButton.x = 20;
		reloadButton.y = screenshotButton.y - screenshotButton.height - 5;

		stageUI.addObject(exitButton);
		stageUI.addObject(reloadButton);
		stageUI.addObject(screenshotButton);
	}

	function screenShot() {
		camFollow.x = Std.int(FlxG.width / 2);
		camFollow.y = Std.int(FlxG.height / 2);
		FlxG.camera.zoom = 0.8;

		inScreenshotMode = true;

		stageUI.visible = objectListUI.visible = cameraTxt.visible = characterGroup.visible = pumpGun.visible = false;
		Main.debugText.alpha = 0;
		CursorHandler.cursorVisible = false;
	}

	var inScreenshotMode:Bool = false;

	var objectListUI:SuffUIWidget;

	function generateObjectListUI() {
		objectListUI = new SuffUIWidget(10, 10, 200, FlxG.height - 20);
		objectListUI.draggable = false;
		objectListUI.setLabelText(Language.getPhrase('stagePreviewer.objectList', ['N/A']));
		objectListUI.camera = camHUD;
		add(objectListUI);

		for (num => obj in objectsOrder) {
			var objButton:SuffUIButton = new SuffUIButton(20, 40 + 30 * num, obj, function() {
				selectObject(obj);
			});
			switch (obj) {
				case 'character1' | 'character2' | 'character3' | 'character4' | 'pumpGun':
					objButton.color = 0xFFFF00;
				default:
					objButton.color = 0xFFFFFF;
			}
			objButton.resize(objectListUI.width - 40, 25);
			objectListUI.addObject(objButton);
		}
	}
	var selectedObject:String;
	var moveRate:Float = 1;

	function exitScreenshotMode() {
		inScreenshotMode = false;
		Main.debugText.alpha = 0.5;
		CursorHandler.cursorVisible = true;
		moveCamera();
		zoomCamera();
		stageUI.visible = objectListUI.visible = cameraTxt.visible = characterGroup.visible = pumpGun.visible = true;
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);

		if (Controls.justPressed('exit')) {
			if (selectedObject != null)
				selectedObject = null;
			else if (inScreenshotMode) {
				exitScreenshotMode();
			} else
				leaveMenu();
		}
		if (inScreenshotMode && FlxG.mouse.deltaViewX >= 50 * (60 / FlxG.updateFramerate)) {
			exitScreenshotMode();
		}
		moveRate = FlxG.keys.pressed.SHIFT ? 2 : 1;
		if (Controls.pressed('left')) {
			moveCamera(-300 * elapsed * moveRate, 0);
		} else if (Controls.pressed('right')) {
			moveCamera(300 * elapsed * moveRate, 0);
		}
		if (Controls.pressed('up')) {
			moveCamera(0, -300 * moveRate * elapsed);
		} else if (Controls.pressed('down')) {
			moveCamera(0, 300 * moveRate * elapsed);
		}
		if (FlxG.mouse.wheel != 0)
			zoomCamera(0.1 * moveRate * FlxG.mouse.wheel);

		if (camGameShader != null) {
			var cam = FlxG.camera;
			var viewLeft = cam.scroll.x + (cam.width * 0.5) * (1 - 1 / cam.zoom);
			var viewTop = cam.scroll.y + (cam.height * 0.5) * (1 - 1 / cam.zoom);
			camGameShader.data.uCameraPos.value = [viewLeft, viewTop];
			camGameShader.data.uCameraZoom.value = [cam.zoom];

			if (camGameShader.data?.iTime?.value == null)
				camGameShader.data.iTime.value = [0];
			camGameShader.data.iTime.value[0] += elapsed;
			camGameShader.data.iTimeDelta.value = [elapsed];
			camGameShader.data.iFrameRate.value = [FlxG.drawFramerate];
		}
	}

	function selectObject(tag:String) {
		selectedObject = tag;
		reloadObjectUI(selectedObject);
	}

	function evalObjectType(tag:String):StageEditorObjectType {
		if (tag.startsWith('character')) {
			return CHARACTER;
		} else if (tag == 'pumpGun') {
			return GUN;
		}
		return BG;
	}

	function reloadObjectUI(tag:String) {
		var leObj:FlxSprite = objects.get(tag);
		var type:StageEditorObjectType = evalObjectType(tag);
		camFollow.x = leObj.x + leObj.width / 2 * (type != CHARACTER ? 1 : 0);
		camFollow.y = leObj.y + (type != CHARACTER ? leObj.height / 2 : -leObj.height / 2);
		updateCameraTxt();
	}

	public override function leaveMenu() {
		openSubState(new ChoicePrompt('stagePreviewer.exit.prompt', function() {
			SuffState.switchState(new UtilitiesMainMenuState());
		}));
	}
}
