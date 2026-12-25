package irr.substates;

import flash.net.FileFilter;
import irr.ui.objects.SuffBoolean;
import irr.ui.objects.SuffIconButton;
import irr.ui.objects.SuffSlider;
import irr.states.PlayState;
import irr.ui.objects.SuffScrollBar;
import irr.substates.ScreenSafeZoneSubState;
import irr.backend.Preferences;
import irr.backend.enums.SuffSliderScaling;
import Main;
import flixel.group.FlxSpriteGroup;
import irr.ui.SuffSubState;
import flixel.FlxSprite;
import irr.backend.WindowUtil;
import irr.backend.Language;
import flixel.FlxG;
import irr.ui.SuffState;
import flixel.math.FlxMath;
import irr.backend.ScreenSafeZone;
import irr.backend.Constants;
import irr.backend.Paths;
import flixel.util.FlxSave;
import irr.backend.Utilities;
import irr.ui.plugins.Tooltip;
import flixel.text.FlxText;
import irr.ui.objects.SuffButton;
import irr.backend.Controls;
import flixel.util.FlxColor;
import irr.backend.FileDialogHandler;
import sys.io.File;
import tjson.TJSON as Json;
import haxe.DynamicAccess;
import irr.backend.Achievements;
import irr.backend.Trinkets;
#if android
import extension.filesave.FileSave;
import irr.backend.AndroidUtil;
#end

class OptionsSubState extends SuffSubState {
	public static var notInGame:Bool = true;

	var bg:FlxSprite;
	var bg2:FlxSprite;
	var exitButton:SuffIconButton;

	var scrollBar:SuffScrollBar;

	var optionsGroup:FlxSpriteGroup = new FlxSpriteGroup();

	static var optionsXPadding:Float = 32;
	static final optionsYPadding:Float = 32;

	var optionsMaxWidth:Float = 0;
	var optionsY:Float = 0;
	var optionsScrollUpperLimit:Float = 0;
	var optionsScrollLowerLimit:Float = 0;

	public function new() {
		super();

		WindowUtil.setTitle(Language.getPhrase('optionsMenu.windowDisplay'));

		bg = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		bg.alpha = 0.75;
		add(bg);

		bg2 = new FlxSprite();
		add(bg2);

		if (notInGame) {
			SuffState.playMusic('options');
		}

		add(optionsGroup);
		optionsGroup.camera = FlxG.cameras.list[FlxG.cameras.list.length - 1];
		generateOptions();

		scrollBar = new SuffScrollBar(0, 0, function(percent:Float) {
			optionsGroup.y = FlxMath.lerp(0, FlxG.height - (optionsGroup.height + 64), percent);
		}, 32, FlxG.height, optionsGroup.height + 64);
		bg2.makeGraphic(Std.int(Math.min(FlxG.width - scrollBar.width - ScreenSafeZone.X,optionsXPadding + optionsMaxWidth + optionsXPadding)), FlxG.height,FlxColor.BLACK);
		bg2.alpha = 0.375;

		scrollBar.x = bg2.width;
		scrollBar.camera = this.camera;
		add(scrollBar);

		exitButton = new SuffIconButton(20, 20 + ScreenSafeZone.Y, 'buttons/exit', null, 2);
		exitButton.x = FlxG.width - exitButton.width - 20 - ScreenSafeZone.X;
		exitButton.onClick = function() {
			exitOptionsMenu();
		};
		add(exitButton);

		camera = FlxG.cameras.list[FlxG.cameras.list.length - 1];
	}

	function generateOptions() {
		optionsXPadding = 32 + ScreenSafeZone.X;
		optionsY = optionsYPadding + ScreenSafeZone.Y;
		optionsScrollUpperLimit = optionsY;
		optionsScrollLowerLimit = optionsY;

		optionsGroup.clear();

		createHeading('gameplay');

		#if !mobile
		createButtonOption('controls', function() {
			openSubState(new ControlsOptionsSubState());
		});
		#end

		createBooleanOption("skipEliminatedPlayers",
		function(value:Bool) {
			Preferences.data.skipEliminatedPlayers = value;
		}, Preferences.data.skipEliminatedPlayers);

		if (Trinkets.progress.get('artifactRubbing')) {
			createBooleanOption("enableBellyRubbing", function(value:Bool) {
				Preferences.data.enableBellyRubbing = value;
			}, Preferences.data.enableBellyRubbing, true);
		}

		if (Trinkets.progress.get('artifactStageRules') && notInGame) {
			createBooleanOption("enableStageRules", function(value:Bool) {
				Preferences.data.enableStageRules = value;
			}, Preferences.data.enableStageRules, true);
		}

		createHeading('preferences');

		createBooleanOption("enableBellyCreaks", function(value:Bool) {
			Preferences.data.enableBellyCreaks = value;
		}, Preferences.data.enableBellyCreaks);

		createBooleanOption("enableBellyGurgles", function(value:Bool) {
			Preferences.data.enableBellyGurgles = value;
		}, Preferences.data.enableBellyGurgles);

		createBooleanOption("enableBelching", function(value:Bool) {
			Preferences.data.enableBelching = value;
		}, Preferences.data.enableBelching);

		createBooleanOption('enablePopping',
			function(value:Bool) {
				Preferences.data.enablePopping = value;
			}, Preferences.data.enablePopping);

		createBooleanOption("enableDiscoloration", function(value:Bool) {
			Preferences.data.enableDiscoloration = value;
		}, Preferences.data.enableDiscoloration);

		createBooleanOption("enableOralLeaking", function(value:Bool) {
			Preferences.data.enableOralLeaking = value;
		}, Preferences.data.enableOralLeaking);

		createBooleanOption("enableNavelLeaking", function(value:Bool) {
			Preferences.data.enableNavelLeaking = value;
		}, Preferences.data.enableNavelLeaking);

		createHeading('performance');

		createBooleanOption('decreaseDetail', function(value:Bool) {
			Preferences.data.decreaseDetail = value;
		}, Preferences.data.decreaseDetail);

		createBooleanOption('decreaseSounds', function(value:Bool) {
			Preferences.data.decreaseSounds = value;
		}, Preferences.data.decreaseSounds);

		createBooleanOption('enableForcedAliasing', function(value:Bool) {
			Preferences.data.enableForcedAliasing = value;
		}, Preferences.data.enableForcedAliasing);

		createBooleanOption('enableGLSL', function(value:Bool) {
			Preferences.data.enableGLSL = value;
		}, Preferences.data.enableGLSL);

		#if (openfl && !html5)
		createBooleanOption("cacheOnGPU",
		function(value:Bool) {
			Preferences.data.cacheOnGPU = value;
		}, Preferences.data.cacheOnGPU);
		#end

		// GRAPHICS SETTINGS
		createHeading('visuals');

		createSliderOption('maxFramerate', function(value:Float) {
			Preferences.data.maxFramerate = Math.round(value);
			PauseSubState.usedFollowLerp = 0.1 * Preferences.data.cameraSpeed;
		}, 30, 120, 10, function(value:Float) {
			return '' + Math.round(value);
		}, Preferences.data.maxFramerate);
		// Prevent mobiles from overheating

		#if desktop
		createSliderOption('resolution', function(value:Float) {
			var index = Std.int(value);
			Preferences.data.resolution = WindowUtil.AVAILABLE_RESOLUTIONS[index];
		}, 0, WindowUtil.AVAILABLE_RESOLUTIONS.length - 1, 1, function(value:Float) {
			var index = Std.int(value);
			var res:Array<Int> = WindowUtil.AVAILABLE_RESOLUTIONS[index];
			var resHeight:Int = res[1];
			var returnStr:String = '${res[0]} × ${res[1]}';
			if (index == WindowUtil.AVAILABLE_RESOLUTIONS.length - 1)
				returnStr += '\n' + Language.getPhrase('option.resolution.scale.fullscreen');
			else {
				var scalePercent = Math.round(resHeight / Constants.ORIGINAL_FLXG_HEIGHT * 100);
				if (scalePercent != 100)
					returnStr += '\n' + Language.getPhrase('option.resolution.scale', [scalePercent]);
				else
					returnStr += '\n' + Language.getPhrase('option.resolution.scale.default');
			}
			return returnStr;
		}, WindowUtil.resolutionIndexOf(Preferences.data.resolution));
		
		/*
		createBooleanOption('enableFullscreen', function(value:Bool) {
			Preferences.data.enableFullscreen = value;
		}, Preferences.data.enableFullscreen);
		 */
		#end

		if (notInGame) {
			createButtonOption('screenSafeZone', function() {
				openSubState(new ScreenSafeZoneSubState());
			});
		}

		createBooleanOption('hideHUD', function(value:Bool) {
			Preferences.data.hideHUD = value;
		}, Preferences.data.hideHUD);

		createBooleanOption('hideTooltip', function(value:Bool) {
			Preferences.data.hideTooltip = value;
		}, Preferences.data.hideTooltip);

		createBooleanOption('alwaysPlayMenuAnims', function(value:Bool) {
			Preferences.data.alwaysPlayMenuAnims = value;
		}, Preferences.data.alwaysPlayMenuAnims);

		/*
		createBooleanOption('showMusicToast',
			function(value:Bool) {
				Preferences.data.showMusicToast = value;
			}, Preferences.data.showMusicToast);
		 */

		createBooleanOption('enableLetterbox',
			function(value:Bool) {
				Preferences.data.enableLetterbox = value;
			}, Preferences.data.enableLetterbox);

		// AUDIO SETTINGS
		createHeading('audio');

		if (Trinkets.progress.get('artifactStageMusic')) {
			createBooleanOption('playStageMusic', function(value:Bool) {
				Preferences.data.playStageMusic = value;
			}, Preferences.data.playStageMusic, true);
		}

		#if !mobile
		createSliderOption('masterVolume', function(value:Float) {
			Preferences.data.masterVolume = value;
			FlxG.sound.volume = Preferences.data.masterVolume;
			SuffState.playSound(Paths.getSoundRandom('game/weapon', 1, 3));
		}, 0.0, 1.0, 0.05, function(value:Float) {
			return Math.round(value * 100) + '%';
		}, Preferences.data.masterVolume, LOGARITHMIC);
		#end

		createSliderOption('musicVolume', function(value:Float) {
			Preferences.data.musicVolume = value;
			if (notInGame)
				FlxG.sound.music.volume = Preferences.data.musicVolume;
		}, 0.0, 1.0, 0.05, function(value:Float) {
			return Math.round(value * 100) + '%';
		}, Preferences.data.musicVolume, LOGARITHMIC);

		createSliderOption('gameSoundVolume', function(value:Float) {
			Preferences.data.gameSoundVolume = value;
			SuffState.playSound(Paths.getSoundRandom('game/weapon', 1, 3));
		}, 0.0, 1.0, 0.05, function(value:Float) {
			return Math.round(value * 100) + '%';
		}, Preferences.data.gameSoundVolume, LOGARITHMIC);

		createSliderOption('uiSoundVolume', function(value:Float) {
			Preferences.data.uiSoundVolume = value;
			SuffState.playUISound(Paths.getSound('ui/dong'));
		}, 0.0, 1.0, 0.05, function(value:Float) {
			return Math.round(value * 100) + '%';
		}, Preferences.data.uiSoundVolume, LOGARITHMIC);

		createHeading('accessibility');

		createBooleanOption('enablePhotosensitiveMode', function(value:Bool) {
			Preferences.data.enablePhotosensitiveMode = value;
		}, Preferences.data.enablePhotosensitiveMode);

		createSliderOption('cameraSpeed', function(value:Float) {
			Preferences.data.cameraSpeed = value;
			PauseSubState.usedFollowLerp = 0.1 * Preferences.data.cameraSpeed;
		}, 0.25, 2, 0.05, function(value:Float) {
			return Math.round(value * 100) + '%';
		}, Preferences.data.cameraSpeed);

		createSliderOption('cameraEffectIntensity', function(value:Float) {
			Preferences.data.cameraEffectIntensity = value;
		}, 0, 2, 0.05, function(value:Float) {
			return Math.round(value * 100) + '%';
		}, Preferences.data.cameraEffectIntensity);

		#if !mobile

		createHeading('cursor');

		createBooleanOption('useBuiltInCursor', function(value:Bool) {
			Preferences.data.useBuiltInCursor = value;
			FlxG.mouse.useSystemCursor = !value;
		}, Preferences.data.useBuiltInCursor);

		createBooleanOption('playCursorSounds', function(value:Bool) {
			Preferences.data.playCursorSounds = value;
		}, Preferences.data.playCursorSounds);

		#end

		// TECHNICAL SETTINGS
		createHeading('technical');

		#if _CHECK_FOR_UPDATES
		createBooleanOption('checkForUpdates', function(value:Bool) {
			Preferences.data.checkForUpdates = value;
		}, Preferences.data.checkForUpdates);
		#end

		#if (!html5 && !mobile)
		createBooleanOption('pauseOnUnfocus', function(value:Bool) {
			Preferences.data.pauseOnUnfocus = value;
		}, Preferences.data.pauseOnUnfocus);
		#end

		createBooleanOption("enableDebugKeybinds", function(value:Bool) {
			Preferences.data.enableDebugKeybinds = value;
		}, Preferences.data.enableDebugKeybinds);

		#if !mobile
		// DEBUG TEXT SETTINGS
		createHeading('debugText');

		createBooleanOption('showDebugText', function(value:Bool) {
			Preferences.data.showDebugText = value;
			Main.debugText.updateText();
		}, Preferences.data.showDebugText);

		createBooleanOption('showFramerateOnDebugText', function(value:Bool) {
			Preferences.data.showFramerateOnDebugText = value;
			Main.debugText.updateText();
		}, Preferences.data.showFramerateOnDebugText);

		#if (openfl && !html5)
		createBooleanOption('showMemoryUsageOnDebugText', function(value:Bool) {
			Preferences.data.showMemoryUsageOnDebugText = value;
			Main.debugText.updateText();
		}, Preferences.data.showMemoryUsageOnDebugText);
		#end

		createBooleanOption('showCurrentStateOnDebugText', function(value:Bool) {
			Preferences.data.showCurrentStateOnDebugText = value;
			Main.debugText.updateText();
		}, Preferences.data.showCurrentStateOnDebugText);
		#end

		if (notInGame) {
			createHeading('save');
			createButtonOption('importSaveData', function() {
				#if mobile
				importSaveData(function() {
					return File.getContent(AndroidUtil.getPath() + 'irr_saveFile.json');
				}, true);
				#elseif (desktop || html5)
				var fileDialog = new FileDialogHandler();
				fileDialog.open(null, Language.getPhrase('option.importSaveData.name'), [new FileFilter('JSON', 'json')], function () {
					importSaveData(function() {
						return File.getContent(fileDialog.path);
					});
				});
				#end
			});
			createButtonOption('exportSaveData', function() {
				var save = new FlxSave();
				save.bind('game', Utilities.getSavePath());
				var rawData:String = haxe.Json.stringify(save.data, '\t');
				#if mobile
				File.saveContent(AndroidUtil.getPath() + 'irr_saveFile.json', rawData);
				#elseif (desktop || html5)
				var fileDialog = new FileDialogHandler();
				fileDialog.save('irr_saveData.json', rawData);
				#end
			});
			createHeading('danger');
			createButtonOption('resetToDefault', function() {
				openSubState(new DangerChoicePrompt(
					Language.getPhrase('resetOptionsMenu.prompt'),
					function() {
						Preferences.resetPrefs();
						Preferences.resetKeybinds();
						Preferences.loadPrefs();
						Tooltip.text = '';
						WindowUtil.setTitle(Language.getPhrase('mainMenu.windowDisplay'));
						close();
						SuffState.playMusic('mainMenu');
					}
				));
			});
		}

		var lastItem = optionsGroup.members[optionsGroup.members.length - 1];
		optionsScrollLowerLimit = -(lastItem.y + lastItem.height + optionsYPadding);
		if (optionsScrollLowerLimit < -FlxG.height) {
			optionsScrollLowerLimit += FlxG.height;
		}
	}

	function createHeading(name:String) {
		if (optionsGroup.members.length > 0)
			optionsY += 32;
		var text:FlxText = new FlxText(optionsXPadding, optionsY, 0, Language.getPhrase('optionsMenu.heading.$name'));
		text.setFormat(Paths.getFont('small'), 32, FlxColor.WHITE, CENTER);
		optionsGroup.add(text);
		optionsY += 48;

		if (text.x + text.width - optionsXPadding > optionsMaxWidth) {
			optionsMaxWidth = text.x + text.width - optionsXPadding;
		}
	}

	function createBooleanOption(ID:String, callback:Bool->Void, defaultValue:Bool, ?trinketUnlocked:Bool = false) {
		var text:FlxText = new FlxText(optionsXPadding, optionsY, 0, Language.getPhrase('option.${ID}.name'));
		text.setFormat(Paths.getFont('default'), 48, trinketUnlocked ? 0xFFFFFF00 : 0xFFFFFFFF, CENTER);
		optionsGroup.add(text);

		var option:SuffBoolean = new SuffBoolean(text.x + text.width + 16, optionsY, callback, defaultValue);
		text.y = option.y + (option.height - text.height) / 2;
		option.camera = this.camera;
		option.tooltipText = Language.getPhrase('option.${ID}.description');
		optionsGroup.add(option);

		optionsY += option.height + 16;
		if (option.x + option.width - optionsXPadding > optionsMaxWidth) {
			optionsMaxWidth = option.x + option.width - optionsXPadding;
		}
	}

	function createSliderOption(ID:String, callback:Float->Void, rangeMin:Float, rangeMax:Float, step:Float, displayFunction:Float->String, defaultValue:Float, ?scaling:SuffSliderScaling = LINEAR, ?trinketUnlocked:Bool = false) {
		var text:FlxText = new FlxText(optionsXPadding, optionsY, 0, Language.getPhrase('option.${ID}.name'));
		text.setFormat(Paths.getFont('default'), 48, trinketUnlocked ? 0xFFFFFF00 : 0xFFFFFFFF, CENTER);
		optionsGroup.add(text);

		var option:SuffSlider = new SuffSlider(text.x + text.width + 16, optionsY, callback, rangeMin, rangeMax, step, displayFunction,
		defaultValue, scaling);
		text.y = option.y + (option.height - text.height) / 2;
		option.camera = this.camera;
		option.tooltipText = Language.getPhrase('option.${ID}.description');
		optionsGroup.add(option);

		optionsY += option.height + 16;
		if (option.x + option.width - optionsXPadding > optionsMaxWidth) {
			optionsMaxWidth = option.x + option.width - optionsXPadding;
		}
	}

	function createButtonOption(ID:String, callback:Void->Void) {
		var text:FlxText = new FlxText(Language.getPhrase('option.${ID}.name'), 48);
		var button:SuffButton = new SuffButton(optionsXPadding, optionsY, text.text, text.width + 80, 96);
		button.btnTextSize = 48;
		button.onClick = callback;
		button.camera = this.camera;
		button.tooltipText = Language.getPhrase('option.${ID}.description');
		optionsGroup.add(button);

		optionsY += button.height + 16;
	}

	function exitOptionsMenu() {
		Preferences.savePrefs();
		Preferences.loadPrefs();
		Tooltip.text = '';
		WindowUtil.setTitle(Language.getPhrase('mainMenu.windowDisplay'));
		close();
		if (notInGame) {
			SuffState.playMusic('mainMenu');
		} else {
			PlayState.instance.camHUD.visible = !Preferences.data.hideHUD;
		}
	}

	function importSaveData(rawDataFunc:Void->String #if mobile , mobile:Bool = false #end) {
		var prompt:String = Language.getPhrase('overrideSave.prompt');
		#if mobile
		if (android)
			prompt = Language.getPhrase('overrideSave.prompt.mobilePrefix', [AndroidUtil.getPath() + 'irr_saveFile.json']) + '\n\n' + prompt;
		#end
		openSubState(new DangerChoicePrompt(prompt, function() {
			final backupAchievements:Map<String, Dynamic> = Achievements.progress.copy();
			final backupTrinkets:Map<String, Bool> = Trinkets.progress.copy();
			final backupCoins:Int = Trinkets.coins;
			final backupUnlockedTrinketsMenu:Bool = Trinkets.unlockedTrinketsMenu;
			final backupVisitedTrinketsMenu:Bool = Trinkets.visitedTrinketsMenu;
			final backupShopkeeperAskedQuestions:Array<String> = Trinkets.shopkeeperAskedQuestions.copy();
			try {
				final rawData = rawDataFunc();
				final saveData:DynamicAccess<Dynamic> = Json.parse(rawData);
				final achievementData:DynamicAccess<Dynamic> = saveData.get('achievements');
				if (achievementData != null) {
					for (key => value in achievementData)
						Achievements.progress[key] = value;
				}
				final trinketsData:DynamicAccess<Bool> = saveData.get('trinkets');
				if (trinketsData != null) {
					for (key => value in trinketsData)
						Trinkets.progress[key] = value;
				}
				final coinData:Int = saveData.get('coins');
				Trinkets.coins = coinData ?? 0;
				final unlockedTrinketsMenuData:Bool = saveData.get('unlockedTrinketsMenu');
				Trinkets.unlockedTrinketsMenu = unlockedTrinketsMenuData ?? false;
				final visitedTrinketsMenuData:Bool = saveData.get('visitedTrinketsMenu');
				Trinkets.visitedTrinketsMenu = visitedTrinketsMenuData ?? false;
				final shopkeeperAskedQuestionsData:Array<String> = saveData.get('shopkeeperAskedQuestions');
				Trinkets.shopkeeperAskedQuestions = shopkeeperAskedQuestionsData;

				FlxG.save.data.achievements = Achievements.progress;
				FlxG.save.data.trinkets = Trinkets.progress;
				FlxG.save.data.coins = Trinkets.coins;
				FlxG.save.data.unlockedTrinketsMenu = Trinkets.unlockedTrinketsMenu;
				FlxG.save.data.visitedTrinketsMenu = Trinkets.visitedTrinketsMenu;
				FlxG.save.data.shopkeeperAskedQuestions = Trinkets.shopkeeperAskedQuestions;
				FlxG.save.flush();
			} catch(e:Dynamic) {
				Achievements.progress = backupAchievements;
				Trinkets.progress = backupTrinkets;
				Trinkets.coins = backupCoins;
				Trinkets.unlockedTrinketsMenu = backupUnlockedTrinketsMenu;
				Trinkets.visitedTrinketsMenu = backupVisitedTrinketsMenu;
				Trinkets.shopkeeperAskedQuestions = backupShopkeeperAskedQuestions;
				openSubState(new ErrorPrompt('Error importing save JSON:\n\n' + e + '\n\nAll changes are reversed.'));
			}
		}));
	}

	var allowMouseScrolling:Bool = true;

	override public function update(elapsed:Float):Void {
		super.update(elapsed);

		if (Controls.justPressed('exit')) {
			exitOptionsMenu();
		}

		allowMouseScrolling = true;
		for (opt in optionsGroup) {
			if (Std.isOfType(opt, SuffBoolean)) {
				var option:SuffBoolean = cast opt;
				if (option.hovered) {
					allowMouseScrolling = false;
				}
			} else if (Std.isOfType(opt, SuffSlider)) {
				var option:SuffSlider = cast opt;
				if (option.pressed) {
					allowMouseScrolling = false;
				}
			}
		}
	}
}
