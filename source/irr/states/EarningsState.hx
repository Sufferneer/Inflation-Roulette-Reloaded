package irr.states;

import irr.ui.SuffState;
import irr.ui.objects.SuffTileTransition;
import irr.ui.SuffTransition;
import irr.ui.objects.CoinCounter;
import flixel.FlxG;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import irr.backend.Trinkets;
import irr.backend.ScoringUtil;
import flixel.addons.transition.FlxTransitionableState;
import flixel.text.FlxText;
import irr.backend.Paths;
import irr.backend.Achievements;

class EarningsState extends SuffState {
	var bg:SuffTileTransition;
	var coinCounter:CoinCounter;

	var earnings:Int = 0;

	override public function create() {
		earnings = ScoringUtil.judgeEarnings();
		Achievements.advanceProgress('earn2000Coins', [earnings]);
		if (!Trinkets.unlockedTrinketsMenu)
			Trinkets.unlockedTrinketsMenu = true;
		super.create();

		bg = new SuffTileTransition(false, SuffTransition.tileTransitionSeed);
		FlxTween.tween(bg, {alpha: 0.25}, 0.5);
		add(bg);

		var earningTxt = new FlxText(0, 0, 0, '+$earnings', 64);
		earningTxt.setFormat(Paths.getFont('default', false), 64, 0xFFFFC000, OUTLINE, 0xFF000000);
		earningTxt.borderSize = 4;
		earningTxt.screenCenter(XY);
		earningTxt.alpha = 0;
		add(earningTxt);

		coinCounter = new CoinCounter(0, 0, 2);
		coinCounter.screenCenter(X);
		coinCounter.y = FlxG.height;
		add(coinCounter);

		FlxTween.tween(coinCounter, {y: (FlxG.height - coinCounter.height) / 2}, 1, {
			ease: FlxEase.quadInOut,
			onComplete: function(_) {
				Trinkets.coins += earnings;
				coinCounter.tweenValue(Trinkets.coins, 2.5, {
					startDelay: 0.25,
					ease: FlxEase.expoOut,
					onComplete: function(_) {
						earningTxt.alpha = 0;
						FlxTween.tween(earningTxt, {y: coinCounter.y + coinCounter.height + 16, alpha: 1}, 1, {
							startDelay: 0.25,
							ease: FlxEase.bounceOut,
							onComplete: function(_) {
								FlxTween.tween(coinCounter, {y: -coinCounter.height}, 1, {
									startDelay: 1,
									ease: FlxEase.backIn,
									onComplete: function(_) {
										FlxTransitionableState.skipNextTransIn = true;
										SuffState.switchState(new MainMenuState(), TILES, true);
									}
								});
								FlxTween.tween(earningTxt, {alpha: 0}, 0.5, {
									startDelay: 0.5
								});
								FlxTween.tween(bg, {alpha: 1}, 1, {startDelay: 1});
								SuffState.playUISound(Paths.getSound('ui/typeEnter'));
							}
						});
					}
				}, function(i) {
					coinCounter.screenCenter(XY);
				});
			}
		});
	}
}