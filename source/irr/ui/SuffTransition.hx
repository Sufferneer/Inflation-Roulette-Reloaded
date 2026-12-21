package irr.ui;

import irr.backend.enums.SuffTransitionStyle;
import irr.ui.SuffSubState;
import flixel.group.FlxSpriteGroup;
import flixel.FlxSprite;
import irr.backend.Paths;
import flixel.FlxG;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import irr.backend.WindowUtil;
import irr.backend.Language;
import flixel.util.FlxTimer;
import flixel.util.FlxColor;
import irr.ui.objects.SuffTileTransition;
import flixel.math.FlxMath;

class SuffTransition extends SuffSubState {
	public static var finishCallback:Void->Void;
	public static var style:SuffTransitionStyle = DEFAULT;
	public static var showLoadingText:Bool = false;

	private var leTween:FlxTween = null;

	var isTransIn:Bool = false;
	var trans:FlxSpriteGroup = new FlxSpriteGroup();
	var loadingTxt:FlxText;

	var duration:Float = 0;

	static final widthHeightGCF:Int = 80;

	// Tiles
	var transitionProgess:Float = 0;
	public static var tileTransitionSeed:Float = 0;

	// Intermission
	final bandCount:Int = 12;
	final bandDecayDuration:Float = 60 / 140 / 4 * 6;
	// var curBand:Int = 0;

	public function new(duration:Float, isTransIn:Bool) {
		super();

		this.isTransIn = isTransIn;
		this.duration = duration;

		trans.scrollFactor.set();
		add(trans);

		switch (style) {
			case DEFAULT:
				var tran:FlxSprite = new FlxSprite().loadGraphic(Paths.getImage('ui/transitions/default'));
				tran.setGraphicSize(Std.int(tran.width * FlxG.width / 1280), Std.int(tran.height * FlxG.height / 720));
				tran.updateHitbox();
				tran.color = 0xFF000000;
				trans.add(tran);
			case TILES:
				trans.destroy();
				if (isTransIn)
					tileTransitionSeed = FlxG.random.int(0, FlxMath.MAX_VALUE_INT);
				trans = new SuffTileTransition(isTransIn, tileTransitionSeed);
				trans.scrollFactor.set();
				add(trans);
			case FADE:
			// No
			case INTERMISSION:
				if (FlxG.sound.music != null) {
					SuffState.playMusic('null');
					FlxG.sound.music.stop();
					FlxG.sound.music = null;
				}
				var what:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFFFF0040);
				what.alpha = 0.25;
				what.visible = isTransIn;
				members.insert(members.indexOf(trans) - 1, what);

				for (i in 0...bandCount) {
					var band:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, Std.int(FlxG.height / bandCount), 0xFF000000);
					band.y += band.height * i;
					band.visible = !isTransIn;
					trans.add(band);
				}
		}

		var leText = '';
		if (FlxG.random.bool(1)) {
			leText = Language.getPhraseFromRandom('loading.messages');
		} else {
			leText = Language.getPhraseFromRandom('loading.messagesRare');
		}

		loadingTxt = new FlxText(0, 0, FlxG.width / 2, Language.getPhrase('loading.message.format', [leText]).toUpperCase());
		loadingTxt.setFormat(Paths.getFont('default'), 72, FlxColor.WHITE);
		loadingTxt.setPosition(72, FlxG.height - 72 - loadingTxt.height);
		add(loadingTxt);
		loadingTxt.visible = false;

		runTransition(isTransIn, style, showLoadingText);

		camera = FlxG.cameras.list[FlxG.cameras.list.length - 1];
	}

	function runTransition(transIn:Bool, style:SuffTransitionStyle = DEFAULT, showLoadingText:Bool = false) {
		switch (style) {
			case DEFAULT:
				if (transIn) {
					trans.y = -trans.height;
					FlxTween.tween(trans, {y: -widthHeightGCF}, duration, {
						onComplete: function(twn:FlxTween) {
							startLoading(showLoadingText);
						},
						ease: FlxEase.quadIn
					});
				} else {
					endLoading();
					trans.y = -widthHeightGCF;
					leTween = FlxTween.tween(trans, {y: FlxG.height}, duration, {
						onComplete: function(twn:FlxTween) {
							this.close();
						},
						ease: FlxEase.quadOut
					});
				}
			case TILES:
				if (!transIn) endLoading();
				var theTrans:SuffTileTransition = cast trans;
				theTrans.run(transIn, duration * 4, function() {
					if (transIn)
						startLoading(showLoadingText);
					else {
						close();
					}
				}, function(i) {
					transitionProgess = i / (theTrans.members.length - 1);
				});
			case FADE:
				if (transIn) {
					FlxG.camera.fade(0xFF000000, duration * 1.5, function() {
						startLoading(showLoadingText);
					});
				} else {
					endLoading();
					FlxG.camera.fade(0xFF000000, duration * 1.5, true, function() {
						close();
					});
				}
			case INTERMISSION:
				if (transIn) {
					SuffState.playUISound(Paths.getSound('ui/mainMenu/easterEgg'));
					new FlxTimer().start(0.625, function(_) {
						FlxTween.num(0, 1, bandDecayDuration, {
							onComplete: function(_) {
								startLoading(false);
							}
						}, function(value:Float) {
							transitionProgess = value;
						});
					});
				} else {
					close();
				}
		}
	}

	function updateTransition(elapsed:Float, style:SuffTransitionStyle = DEFAULT) {
		switch (style) {
			default:
				// Nothing to update, yet
			case INTERMISSION:
				for (num => item in trans.members) {
					item.visible = transitionProgess > num / bandCount;
				}
		}
	}

	function startLoading(showText:Bool = true) {
		Paths.clearUnusedMemory();
		WindowUtil.setTitle(Language.getPhrase('loading.windowDisplay'));
		if (finishCallback != null) {
			loadingTxt.visible = showText;
			finishCallback();
		}
	}

	function endLoading() {
		loadingTxt.visible = false;
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);
		updateTransition(elapsed, style);
	}
}
