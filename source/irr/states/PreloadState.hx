package irr.states;

import irr.backend.Addons;
import irr.backend.Gameplay;
import irr.backend.Gameplay;
import irr.backend.SplashManager;
import openfl.utils.Assets.Assets.getBitmapData;
import openfl.utils.Assets;
import irr.backend.AndroidUtil;
import irr.ui.SuffState;
import flixel.FlxSprite;
import flixel.text.FlxText;
import irr.backend.Utilities;
import flixel.FlxG;
import irr.backend.WindowUtil;
import irr.backend.Preferences;
import irr.backend.Language;
import irr.backend.Paths;
import flixel.tweens.FlxTween;
import irr.ui.plugins.CursorHandler;
import flixel.util.FlxTimer;
import irr.backend.Achievements;
import irr.ui.plugins.AchievementToast;
import irr.backend.ScreenSafeArea;
import irr.ui.plugins.Tooltip;
import flixel.addons.transition.FlxTransitionableState;

class PreloadState extends SuffState {
	#if !html5
	var bg:FlxSprite;
	var preloadTxt:FlxText;
	#end

	public static var hasBeenWarned:Bool = false;

	var loadingProgress:Int = -1;
	var loadingTexts:Array<String> = ['gameplay', 'music', 'achievements', 'toasts', 'tooltip', 'cursor', 'splashes'];

	public override function create() {
		super.create();

		FlxG.save.bind('game', Utilities.getSavePath());
		WindowUtil.calculateResolutions();
		Preferences.loadPrefs();
		if (AndroidUtil.checkAllFilesPermission())
			Addons.reloadAddonsList();
		Language.initialize();
		WindowUtil.setTitle(Language.getPhrase('preloadMenu.windowDisplay'));

		#if !html5
		bg = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/preload/loadingArt'));
		bg.alpha = 0;
		preloadTxt = new FlxText(0, 0, FlxG.width, '', 32);
		preloadTxt.alignment = CENTER;

		bg.screenCenter();
		bg.y = Std.int((FlxG.height - (bg.height + preloadTxt.height + 10)) / 2);
		preloadTxt.y = bg.y + bg.height + 10;

		add(bg);
		add(preloadTxt);
		FlxTween.tween(bg, {alpha: 1}, 0.5, {
			onComplete: function(_) {
				loadShit();
			}
		});
		#else
		loadShit();
		#end
		CursorHandler.cursorVisible = false;
	}

	function loadShit() {
		loadingProgress++;
		#if !html5
		preloadTxt.text = Language.getPhrase('preloadMenu.progress.' + loadingTexts[loadingProgress]);
		#end
		WindowUtil.setTitle(Language.getPhrase('preloadMenu.windowDisplay'), preloadTxt.text);
		new FlxTimer().start(FlxG.elapsed, function(_) {
			switch (loadingTexts[loadingProgress]) {
				case 'gameplay':
					Gameplay.initialize();
				case 'music':
					#if (!html && !mobile)
					var musicList = Utilities.textFileToArray('data/extras/jukebox/musicList.txt', true);
					for (music in musicList) {
						trace('Cached music: $music');
						Paths.getMusic(music);
					}
					#end
				case 'achievements':
					Achievements.initialize();
				case 'toasts':
					// MusicToast.initialize();
					AchievementToast.initialize();
					trace('Setup Music Toasts, Achievement Toasts');
				case 'tooltip':
					Tooltip.initialize();
					// shhhhh
					ScreenSafeArea.recalculateConstants();
					trace('Setup Tooltip and Recalculated Screen Safe Area');
				case 'cursor':
					CursorHandler.initialize();
					CursorHandler.cursorVisible = true;
					trace('Setup Custom Cursor');
				case 'splashes':
					SplashManager.parseSplashes();
			}
			if (loadingProgress >= loadingTexts.length - 1)
				finishLoadingShit();
			else
				loadShit();
		});
	}

	function finishLoadingShit() {
		#if !html5
		/*
		SCRAM YOU FUCKER GET THE FUCK OUTTA HERE
		
		LIKE GET THE FUCK OUT OF HERE
		
		SERIOUSLY
		
		GET OUT
		
		NO
		
		SHOO
		
		OUT
		
		ARF ARF ARFARFARFARF
		
		NO
		
		No
		
		no
		
		:/
		
		ya know what whatever
		 */
		#if _ALLOW_EASTER_EGGS
		if ((Date.now().getHours() == 21 && Date.now().getMinutes() == 21) || FlxG.random.bool(1 / 1024 * 100)) {
			var originalDimensions:Array<Float> = [bg.width, bg.height];
			bg.loadGraphic(Paths.getImage('ui/menus/preload/areWeFuckingForRealBro'));
			bg.setGraphicSize(Std.int(originalDimensions[0]), Std.int(originalDimensions[1]));
			bg.updateHitbox();
			preloadTxt.visible = false;
			SuffState.playUISound(Paths.getSound('void'));
			new FlxTimer().start(1, function(_) {
				FlxG.camera.fade(0xFF000000, 0, false);
				new FlxTimer().start(4.0, function(_) {
					goToStartupState();
				});
			});
		} else
		#end
		{
			preloadTxt.text = Language.getPhrase('preloadMenu.finished');
			WindowUtil.setTitle(Language.getPhrase('preloadMenu.windowDisplay'), preloadTxt.text);
			FlxG.camera.fade(0xFF000000, 1, false, function() {
				goToStartupState();
			});
		}
		#else
		goToStartupState();
		#end
	}
	
	function goToStartupState() {
		if (!hasBeenWarned) {
			FlxTransitionableState.skipNextTransOut = true;
			SuffState.switchState(new WarningState());
			return;
		}
		#if _CHECK_FOR_UPDATES
		if (Preferences.data.checkForUpdates) {
			var http = new haxe.Http("https://raw.githubusercontent.com/Sufferneer/Inflation-Roulette-Reloaded/main/curVersion.txt");

			http.onData = function (data:String) {
				OutdatedVersionState.latestVersion = data.split('\n')[0].trim();
				var curVersion:String = FlxG.stage.application.meta.get('version');
				trace('Current Version: ' + OutdatedVersionState.latestVersion + ', Your Version: ' + curVersion);
				if (OutdatedVersionState.latestVersion != curVersion) {
					trace('Versions not matching');
					FlxTransitionableState.skipNextTransIn = true;
					FlxTransitionableState.skipNextTransOut = true;
					SuffState.switchState(new OutdatedVersionState());
				} else {
					SuffState.switchState(new InitStartupState());
				}
			}

			http.onError = function (error) {
				trace('Error: $error');
				SuffState.switchState(new InitStartupState());
			}

			http.request();
		} else {
			SuffState.switchState(new InitStartupState());
		}
		#else
		SuffState.switchState(new InitStartupState());
		#end
	}

	override function update(elapsed:Float) {
		super.update(elapsed);
	}
}
