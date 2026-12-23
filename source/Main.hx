package;

import flixel.FlxGame;
import flixel.FlxState;
import openfl.Lib;
import irr.ui.objects.DebugText;
import openfl.display.Sprite;
import openfl.events.Event;
import lime.app.Application;
import irr.states.PreloadState;
// crash handler stuff
#if _ALLOW_CRASH_HANDLER
import openfl.events.UncaughtErrorEvent;
import haxe.CallStack;
import haxe.io.Path;
import sys.FileSystem;
import sys.io.File;
import openfl.utils.Assets;
import irr.backend.VersionUtil;
import irr.backend.RecordingUtil;
import Main;
import flixel.input.keyboard.FlxKey;
import flixel.FlxG;
import irr.backend.Paths;
import irr.backend.Preferences;
import flixel.addons.transition.FlxTransitionableState;
#end

#if linux
import openfl.utils.Assets;
import openfl.display.Bitmap;
import openfl.display.BitmapData;
import openfl.display.Sprite;
#end

using StringTools;

class Main extends Sprite {
	var game = {
		width: 1280, // WINDOW width
		height: 720, // WINDOW height
		initialState: PreloadState, // initial game state
		zoom: -1.0, // game state bounds
		framerate: 60, // default framerate
		skipSplash: true, // if the default flixel splash screen should be skipped
		startFullscreen: false // if the game should start at fullscreen mode
	};

	public static var debugText:DebugText;

	public static var mainClassState:Class<FlxState> = PreloadState;

	// You can pretty much ignore everything from here on - your code should go in your irr.states.

	public static function main():Void {
		Lib.current.addChild(new Main());
	}

	public function new() {
		super();

		if (stage != null) {
			init();
		} else {
			addEventListener(Event.ADDED_TO_STAGE, init);
		}
	}

	private function init(?E:Event):Void {
		if (hasEventListener(Event.ADDED_TO_STAGE)) {
			removeEventListener(Event.ADDED_TO_STAGE, init);
		}
		setupGame();
	}

	private function setupGame():Void {
		#if linux
		FlxG.stage.window.setIcon(Assets.getBitmapData('iconLinux').image);
		#end
		var stageWidth:Int = Lib.current.stage.stageWidth;
		var stageHeight:Int = Lib.current.stage.stageHeight;

		if (game.zoom == -1.0) {
			var ratioX:Float = stageWidth / game.width;
			var ratioY:Float = stageHeight / game.height;
			game.zoom = Math.min(ratioX, ratioY);
			game.width = Math.ceil(stageWidth / game.zoom);
			game.height = Math.ceil(stageHeight / game.zoom);
		}

		FlxTransitionableState.skipNextTransOut = true;

		addChild(new FlxGame(game.width, game.height, game.initialState, game.framerate, game.framerate, game.skipSplash, game.startFullscreen));

		#if !mobile
		debugText = new DebugText(0, 0, 0xFFFFFF);
		addChild(debugText);
		Lib.current.stage.align = "tl";

		debugText.alpha = 0.5;
		#end

		FlxG.fixedTimestep = false;
		FlxG.game.focusLostFramerate = 10;
		FlxG.sound.volumeUpKeys = [];
		FlxG.sound.volumeDownKeys = [];
		FlxG.sound.muteKeys = [];
		FlxG.keys.preventDefaultKeys = [FlxKey.TAB];

		#if html5
		FlxG.autoPause = false;
		#end

		#if _ALLOW_CRASH_HANDLER
		Lib.current.loaderInfo.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, onCrash);
		#end

		// shader coords fix
		FlxG.signals.gameResized.add(function(w, h) {
			if (FlxG.cameras != null) {
				for (cam in FlxG.cameras.list) {
					if (cam != null && cam.filters != null)
						resetSpriteCache(cam.flashSprite);
				}
			}

			if (FlxG.game != null)
				resetSpriteCache(FlxG.game);
		});
	}

	static function resetSpriteCache(sprite:Sprite):Void {
		@:privateAccess {
			sprite.__cacheBitmap = null;
			sprite.__cacheBitmapData = null;
		}
	}

	#if _ALLOW_CRASH_HANDLER
	function onCrash(e:UncaughtErrorEvent):Void {
		for (sound in FlxG.sound.defaultSoundGroup.sounds) {
			sound.stop();
			sound.destroy();
		}
		for (music in FlxG.sound.defaultMusicGroup.sounds) {
			music.stop();
			music.destroy();
		}
		FlxG.sound.play(Paths.getSound('eh'), Preferences?.data?.uiSoundVolume ?? 0.5);
		
		var errMsg:String = "";
		var path:String;
		var callStack:Array<StackItem> = CallStack.exceptionStack(true);
		var dateNow:String = Date.now().toString();
		var errMsgTitle:Array<String> = [
			"don't feel bad; you have a fine job tossing your little balls around",
			"this is very sad gold <:(",
			"WAIT!! THAT'S NOT AN INTENDED FEATURE!! :broken_heart: :skull:",
			"here comes a chopper to chop off your head",
			"don't take ajuniga's name in vain",
			"DLLMCHHGC",
			"oops, my system crashed",
			"i lost my data, but i had an antivirus",
			"antivirus is not enough; you need protogen",
			"i ran out of things to say so just report it to github",
			"i accidentally left pursuitcore inflation yuri there",
			"i think you exploded the cameraman :(",
			"sending crash report to absolutely nowhere",
			"we are angry bird, we carry the egg"
		];
		
		#if _OFFICIAL_BUILD
		errMsg = FlxG.stage.application.meta.get('file') + '\n';
		errMsg += VersionUtil.getFullVersion() + '\n';
		errMsg += VersionUtil.getVersionName(VersionUtil.getFullVersion()) + '\n\n';
		#end

		dateNow = dateNow.replace(" ", "_");
		dateNow = dateNow.replace(":", "'");

		path = "./crash/" + FlxG.stage.application.meta.get('file') + "_" + dateNow + ".txt";

		for (stackItem in callStack) {
			switch (stackItem) {
				case FilePos(s, file, line, column):
					errMsg += file + " (line " + line + ")\n";
				default:
					Sys.println(stackItem);
			}
		}

		errMsg += '\nError Message: ' + e.error + '\n';
		errMsg += '\n' + errMsgTitle[FlxG.random.int(0, errMsgTitle.length - 1)];
		#if _OFFICIAL_BUILD
		errMsg += "\nhttps://github.com/Sufferneer/Inflation-Roulette-Reloaded";
		#end

		#if desktop
		if (!FileSystem.exists("./crash/"))
			FileSystem.createDirectory("./crash/");
		File.saveContent(path, errMsg + "\n");
		#end

		Sys.println(errMsg);
		Sys.println("Crash dump saved in " + Path.normalize(path));

		Application.current.window.alert(errMsg, 'Uncaught Fatal Error!');
		Sys.exit(1);
	}
	#end
}
