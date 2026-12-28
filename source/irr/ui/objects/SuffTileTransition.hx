package irr.ui.objects;

import flixel.group.FlxSpriteGroup;
import flixel.FlxG;
import irr.backend.Paths;
import flixel.math.FlxMath;
import flixel.util.FlxColor;
import flixel.FlxSprite;
import irr.backend.Preferences;

class SuffTileTransition extends FlxSpriteGroup {
	static var imageList:Array<String> = [];
	var seed:Float = 0;

	function getRandomImage() {
		if (imageList.length <= 0)
			imageList = Paths.readDirectories('images/ui/transitions/tiles', 'images/ui/transitions/tiles/tileList.txt', 'png');
		seed = (seed * 48271) % FlxMath.MAX_VALUE_INT;
		return imageList[Math.floor(seed / FlxMath.MAX_VALUE_INT * (imageList.length - 1))];
	}

	public function new(?isTransIn:Bool = false, seed:Float = 0) {
		super(0, 0);
		this.seed = seed;
		final blockSize = SuffTransitionTile.blockSize;
		var wCount = Math.ceil(FlxG.width / blockSize);
		var hCount = Math.ceil(FlxG.height / blockSize);
		for (h in 0...hCount) {
			for (w in 0...wCount) {
				var tran:SuffTransitionTile = new SuffTransitionTile(w * blockSize,
					h * blockSize, getRandomImage(), (w + h) % 2 == 0 ? 0xFF202020 : 0xFF404040);
				tran.x += (FlxG.width - blockSize * wCount) / 2;
				tran.y += (FlxG.height - blockSize * hCount) / 2;
				tran.visible = !isTransIn;
				add(tran);
			}
		}
	}

	var durationPerBlock:Float = 0.1;
	var currentBlock:Int = -1;
	var prevBlock:Int = -1;
	var tick:Float = 0;
	var isTransIn:Bool = false;

	var onComplete:Void->Void = null;
	var onUpdate:Int->Void = null;

	public function run(transIn:Bool, ?duration:Float = 0.4, ?onComplete:Void->Void = null, ?onUpdate:Int->Void = null) {
		durationPerBlock = duration / members.length;
		isTransIn = transIn;
		tick = durationPerBlock;
		this.onComplete = onComplete;
		this.onUpdate = onUpdate;
		currentBlock = 0;
	}

	override public function update(elapsed:Float) {
		super.update(elapsed);

		if (!FlxMath.inBounds(currentBlock, 0, members.length - 1))
			return;

		if (tick <= 0) {
			for (i in 0...Math.ceil(Math.abs(tick / durationPerBlock))) {
				if (currentBlock >= members.length)
					continue;
				members[currentBlock].visible = isTransIn;
				if (onUpdate != null)
					onUpdate(currentBlock);
				currentBlock ++;
				if (prevBlock != currentBlock) {
					SuffState.playUISound(Paths.getSoundRandom('ui/transition/pop', 1, 5), FlxG.random.float(0.25, 0.75), FlxG.random.float(2, 3));
					prevBlock = currentBlock;
				}
			}
			if (currentBlock >= members.length) {
				if (onComplete != null)
					onComplete();
			}
			tick = durationPerBlock;
		} else {
			tick -= elapsed;
		}
	}
}

class SuffTransitionTile extends FlxSpriteGroup {
	public static final blockSize:Int = 120;
	public function new(x:Float, y:Float, suffix:String, color:FlxColor = 0xFF000000) {
		super(x, y);

		var bg:FlxSprite = new FlxSprite().makeGraphic(blockSize, blockSize, color);
		add(bg);

		var gold:FlxSprite = new FlxSprite().loadGraphic(Paths.getImage('ui/transitions/tiles/$suffix'));
		gold.setGraphicSize(blockSize, blockSize);
		gold.updateHitbox();
		gold.alpha = 0.1;
		gold.antialiasing = !Preferences.data.enableForcedAliasing;
		add(gold);
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);
	}
}
