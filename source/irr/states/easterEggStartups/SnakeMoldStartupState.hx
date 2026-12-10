package irr.states.easterEggStartups;

import flixel.group.FlxSpriteContainer;
import irr.backend.Controls;
import flixel.group.FlxContainer;
import flixel.text.FlxText;
import irr.ui.SuffState;
import irr.backend.WindowUtil;
import flixel.FlxSprite;
import flixel.sound.FlxSound;
import flixel.util.FlxTimer;
import irr.backend.Paths;
import flixel.FlxG;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.addons.transition.FlxTransitionableState;

class SnakeMoldStartupState extends SuffState {
	override public function create() {
		super.create();

		WindowUtil.setTitle('我要食魚翅');

		startIntro();
	}

	var bg:FlxSprite;
	var scanlines:FlxSpriteContainer = new FlxSpriteContainer();
	var terminal:FlxTypedContainer<FlxText> = new FlxTypedContainer<FlxText>();
	final scanlineHeight:Int = 4;
	final terminalCompilationTxt:Array<String> = [
		"Compiling group: haxe",
		" - src/irr/ui/objects/GitHubButton.cpp",
		" - src/__boot__.cpp",
		" - src/irr/ui/objects/AddonMenuBG.cpp",
		" - src/irr/ui/objects/GameLogo.cpp",
		" - src/irr/ui/plugins/CursorHandler.hx.cpp",
		" - src/irr/backend/Constants.cpp",
		" - src/irr/objects/particles/ConfettiEmitter.cpp",
		" - src/irr/ui/plugins/MusicToast.cpp",
		" - src/irr/substates/PauseSubState.cpp",
		" - src/irr/backend/SplashManager.cpp",
		" - src/irr/states/CharacterSelectState.cpp",
		" - src/lime/utils/AssetCache.cpp  [haxe,release]",
		" - src/irr/ui/objects/SuffBoolean.cpp",
		" - src/irr/objects/Skill.cpp",
		" - src/irr/ui/objects/GameIcon.cpp",
		" - src/irr/states/easterEggStartups/ImHighOnCrackStartupState.cpp",
		" - src/irr/ui/objects/AddonMenuItem.cpp",
		" - src/irr/states/StartupState.cpp",
		" - src/irr/states/easterEggStartups/SnakeMoldStartupState.cpp",
		" - src/irr/ui/objects/CharacterBanner.cpp",
		" - src/irr/ui/objects/SuffBox.cpp",
		" - src/irr/states/InitStartupState.cpp",
		" - src/irr/backend/Addons.cpp",
		" - src/irr/backend/Utilities.cpp",
		" - src/irr/states/MainMenuState.cpp",
		" - src/irr/substates/OptionsSubState.cpp",
		" - src/irr/ui/objects/SkillCard.cpp",
		" - src/Main.cpp",
		" - src/irr/ui/SuffTransition.cpp",
		" - src/irr/substates/GameOnSubState.cpp",
		" - src/irr/objects/Character.cpp",
		" - src/irr/ui/plugins/Tooltip.cpp",
		" - src/irr/objects/particles/ScrapEmitter.cpp",
		" - src/irr/backend/Paths.cpp",
		" - src/irr/ui/SuffState.cpp",
		" - src/irr/ui/objects/CharacterCard.cpp",
		" - src/irr/states/PlayState.cpp",
		" - src/irr/ui/objects/ReadySign.cpp",
		" - src/irr/backend/Gamemode.cpp",
		" - src/irr/ui/objects/SuffIconButton.cpp",
		" - src/irr/ui/objects/SuffTransitionBlock.cpp",
		" - src/irr/states/AddonsMenuState.cpp",
		" - src/irr/backend/Gameplay.cpp",
		" - src/irr/substates/GamemodeSelectSubState.cpp",
		" - src/irr/ui/objects/CreditsSketch.cpp",
		" - src/irr/ui/objects/SuffButton.cpp",
		" - src/irr/states/CreditsState.cpp",
		" - src/openfl/display/FPS.cpp  [haxe,release]",
		" - src/irr/ui/objects/AddonMenuBGTile.cpp",
		" - src/irr/ui/objects/CharacterSelectText.cpp",
		" - src/irr/ui/objects/SuffSlider.cpp",
		"Link: ApplicationMain.exe",
		"    Creating library ApplicationMain.lib and object ApplicationMain.exp"
	];
	var terminalCurLine:Int = 0;
	var luna:FlxSprite;
	var ambientSound:FlxSound;
	var fanSound:FlxSound;
	var allowToSkip:Bool = true;
	var loadedObjects:Bool = false;
	var skipIntroTimer:FlxTimer;

	function startIntro() {
		ambientSound = new FlxSound().loadEmbedded(Paths.getSound('ui/startup/snakemold/fanAmbience'));
		ambientSound.looped = true;
		ambientSound.play();

		bg = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF202020);
		add(bg);

		add(terminal);
		addTextToTerminal('D:\\CODING\\Inflation-Roulette-Reloaded>');
		addTextToTerminal('');

		add(scanlines);
		for (i in 0...Math.ceil(FlxG.height / scanlineHeight / 2)) {
			var scanline:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, scanlineHeight, 0xFFFFFFFF);
			scanline.y += i * scanlineHeight * 2;
			scanline.alpha = 0.05;
			scanlines.add(scanline);

			var scanlineCenter:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, Std.int(scanlineHeight / 2), 0xFFFFFFFF);
			scanlineCenter.y += i * scanlineHeight * 2 + scanlineHeight / 4;
			scanlineCenter.alpha = 0.05;
			scanlines.add(scanlineCenter);
		}

		luna = new FlxSprite(0, 530);
		luna.frames = Paths.getSparrowAtlas('ui/menus/easterEggStartups/snakemold/luna');
		luna.animation.addByPrefix('idle', 'luna idle', 24);
		luna.animation.addByPrefix('type', 'luna type', 24);
		luna.animation.play('idle', true);
		add(luna);

		loadedObjects = true;

		new FlxTimer().start(1, function(tmr:FlxTimer) {
			FlxTween.tween(luna, {y: 240}, 0.75, {
				ease: FlxEase.quadInOut,
				onComplete: function(_) {
					FlxTween.tween(luna, {y: 0}, 0.5, {
						startDelay: 0.5,
						ease: FlxEase.quadInOut,
						onComplete: function(_) {
							new FlxTimer().start(1, function(tmr:FlxTimer) {
								skipIntro();
							});
						}
					});
				}
			});
		});
	}

	function addTextToTerminal(text:String = '') {
		for (text in terminal) {
			text.y -= text.height;
		}
		var leText:FlxText = new FlxText(0, 0, FlxG.width, text);
		leText.setFormat(Paths.getFont('default', false), 32, 0xFFC0C0C0);
		leText.x = 48;
		leText.y = FlxG.height - leText.height - 48;
		terminal.add(leText);
	}

	function updateTextInTerminal(text:String = '') {
		var leText = terminal.members[terminal.members.length - 1];
		leText.text = text;
		leText.updateHitbox();
	}

	final inputText:String = 'lime test linux -D_OFFICIAL_BUILD';

	function skipIntro() {
		if (!allowToSkip || !loadedObjects)
			return;

		FlxTween.cancelTweensOf(luna);
		FlxTimer.globalManager.forEach(function(tmr:FlxTimer) {
			tmr.cancel();
		});
		luna.y = 0;

		SuffState.playUISound(Paths.getSound('ui/startup/snakemold/limeTestLinux'), 2);
		FlxTween.num(0, inputText.length, 1.4, {
			onComplete: function(_) {
				luna.animation.play('idle', true);
				FlxTween.num(1, 1.5, 4, {
					ease: FlxEase.quadInOut
				}, function(num:Float) {
					ambientSound.pitch = num;
				});
				nextLine();
				FlxTween.tween(luna, {y: 530}, 1, {
					startDelay: 2,
					ease: FlxEase.quadIn,
					onComplete: function(_) {
						FlxTween.tween(FlxG.camera, {zoom: 3}, 1.5, {
							startDelay: 0.5,
							ease: FlxEase.cubeIn,
							onStart: function(_) {
								FlxG.camera.fade(0xFF000000, 1.5, false);
							},
							onComplete: function(_) {
								FlxG.camera.zoom = 1;
								FlxTransitionableState.skipNextTransIn = true;
								SuffState.switchState(new MainMenuState());
							}
						});
						ambientSound.fadeOut(1.5, 0, function(_) {
							ambientSound.stop();
							ambientSound.destroy();
						});
					}
				});
			}
		}, function(num:Float) {
			updateTextInTerminal(inputText.substring(0, Math.round(num)));

			luna.animation.play('type');
			luna.offset.set(FlxG.random.int(-1, 1) * 10, FlxG.random.int(-1, 0) * 5);
		});

		allowToSkip = false;
	}

	function nextLine() {
		addTextToTerminal(terminalCompilationTxt[terminalCurLine]);
		terminalCurLine++;
		new FlxTimer().start(FlxG.random.float(1 / 30, 0.2), function(_) {
			if (terminalCurLine < (terminalCompilationTxt.length - 1))
				nextLine();
		});
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);

		if (!loadedObjects)
			return;

		if (Controls.justPressed('exit') || Controls.justPressed('shoot') || FlxG.mouse.justPressed) {
			skipIntro();
		}
	}
}
