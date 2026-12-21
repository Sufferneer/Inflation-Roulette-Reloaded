package irr.ui.objects;

import flixel.FlxG;
import flixel.text.FlxText;
import irr.backend.Trinkets;
import flixel.group.FlxSpriteGroup;
import flixel.tweens.FlxTween.TweenOptions;
import flixel.tweens.FlxTween;
import irr.backend.Paths;

class CoinCounter extends FlxSpriteGroup {
	var token:Coin;
	var counter:FlxText;

	var scaleFactor:Float = 1;

	var counterTween:FlxTween;

	public function new(x:Float = 0, y:Float = 0, scale:Float = 1) {
		super(x, y);

		this.scaleFactor = scale;

		token = new Coin(0, 0, Std.int(80 * scale));

		counter = new FlxText(token.x + token.width + 16 * scale, 0, Trinkets.coins + '');
		counter.setFormat(Paths.getFont('default', false), Std.int(64 * scale), 0xFFFFFFFF, CENTER, OUTLINE, 0xFF000000);
		counter.borderSize = 4 * scale;
		counter.y = token.y + (token.height - counter.height) / 2;

		add(token);
		add(counter);
	}

	public function tweenValue(targetValue:Int, ?duration:Float = 2, ?twnOptions:TweenOptions, ?updateFunction:Int->Void) {
		var prevBlingBling = Std.parseInt(counter.text) ?? 0;
		if (counterTween != null) counterTween.cancel();
		counterTween = FlxTween.num(prevBlingBling, targetValue, duration, twnOptions, function(f:Float) {
			var blingBling = Math.round(f);
			counter.text = blingBling + '';
			counter.x = token.x + token.width + 16 * scaleFactor;
			if (prevBlingBling != blingBling) {
				SuffState.playUISound(Paths.getSound('ui/trinkets/coin'), FlxG.random.float(0.3, 0.8), FlxG.random.float(0.9, 1.2));
				prevBlingBling = blingBling;
				if (updateFunction != null)
					updateFunction(blingBling);
			}
		});
	}
}