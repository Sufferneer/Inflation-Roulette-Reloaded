package irr.ui.objects;

import flixel.addons.ui.FlxUI9SliceSprite;
import openfl.geom.Rectangle;
import flixel.group.FlxSpriteGroup;
import flixel.FlxSprite;
import flixel.text.FlxText;
import irr.backend.Paths;
import flixel.math.FlxMath;
import flixel.FlxG;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import irr.backend.Language;

class DialogueBox extends FlxSpriteGroup {
	static final DEFAULT_DELAY = 1 / 32;
	static final EXTENDED_DELAY = 1 / 8;
	static final SOUND_DELAY = 1 / 16;

	var bg:FlxUI9SliceSprite;
	var bgRect:Rectangle;
	var bgTween:FlxTween;
	var dialogue:FlxText;
	var nextArrow:FlxSprite;
	var nextArrowTick:Float = 0;

	public var onFinish:Void->Void = null;
	public var onSkip:Void->Void = null;

	public var dialogueQueue:Array<String> = []; // First item is dequeued
	public var currentDialogue:String = '';
	public var currentLetterIndex = -1;
	public var speedMultiplier:Float = 1;
	var isOpen:Bool = false;
	var letterTimer:Float = DEFAULT_DELAY;
	var soundTimer:Float = DEFAULT_DELAY;

	public function new(x:Float = 0, y:Float = 0, width:Float = 1200, height:Float = 240) {
		super();

		bgRect = new Rectangle(0, 0, Std.int(width), Std.int(height));
		var nineSlice = [4, 4, 124, 124];

		bg = new FlxUI9SliceSprite(0, 0, Paths.getImage('ui/menus/trinkets/dialogueBox'), bgRect, nineSlice, 0x11);
		bg.color = 0xFF000000;
		bg.alpha = 0.4;
		add(bg);

		dialogue = new FlxText(32, 32, width - 64, '', 32);
		dialogue.color = 0xFFFFFFFF;
		dialogue.setBorderStyle(OUTLINE, 0xFF000000, 1.25);
		add(dialogue);

		nextArrow = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/next'));
		nextArrow.x = bg.x + bg.width - nextArrow.width - 32;
		nextArrow.y = bg.y + bg.height - nextArrow.height - 32;
		nextArrow.visible = false;
		add(nextArrow);

		resize(0, bgRect.height);
	}

	override private function get_width() {
		return bgRect.width;
	}

	override private function get_height() {
		return bgRect.height;
	}

	function dequeue() {
		currentDialogue = dialogueQueue[0] ?? '';
		dialogueQueue.shift();
		dialogue.text = currentDialogue;
		if (dialogue.height > bgRect.height - 64)
			dialogue.y = this.y + (bgRect.height - dialogue.height) / 2;
		else
			dialogue.y = this.y + 32;
		currentLetterIndex = -1;
		dialogue.text = '';
		letterTimer = 0;
		soundTimer = 0;
		nextArrow.visible = false;
	}

	public function nextDialogue() {
		if (dialogueQueue[0] == null) {
			dialogue.visible = nextArrow.visible = isOpen = false;
			if (bgTween != null) bgTween.cancel();
			bgTween = FlxTween.num(bg.width, 0, 0.5, {
				ease: FlxEase.quadInOut,
				onComplete: function(_) {
					bg.visible = false;
				},
				framerate: 24
			}, function(f:Float) {
				resize(f, null);
			});
		} else if (!isOpen) {
			bg.visible = true;
			if (bgTween != null) bgTween.cancel();
			bgTween = FlxTween.num(bg.width, bgRect.width, 0.5, {
				ease: FlxEase.quadInOut,
				onComplete: function(_) {
					isOpen = true;
					dequeue();
				},
				framerate: 24
			}, function(f:Float) {
				resize(f, null);
			});
		} else {
			dequeue();
		}
	}

	public function resize(width:Null<Float> = null, height:Null<Float> = null) {
		if (width == null && height == null)
			return;
		var newWidth:Int = Std.int(width ?? bg.width);
		var newHeight:Int = Std.int(height ?? bg.height);
		bg.resize(newWidth, newHeight);
		dialogue.fieldWidth = newWidth - 64;
		nextArrow.setPosition(this.x + newWidth - nextArrow.width - 32, this.y + newHeight - nextArrow.height - 32);
	}

	override public function update(elapsed:Float) {
		super.update(elapsed);
		if (currentDialogue.length > 0) {
			letterTimer -= elapsed;
			if (soundTimer > 0) soundTimer -= elapsed;
		}
		nextArrow.offset.y = Math.pow(Math.sin(nextArrowTick), 2) * 8;
		nextArrowTick = FlxMath.mod(nextArrowTick + elapsed * 2, Math.PI * 2);
		if (letterTimer <= 0 && currentLetterIndex < (currentDialogue.length - 1)) {
			currentLetterIndex ++;
			var currentLetter:String = currentDialogue.charAt(currentLetterIndex);
			letterTimer = (Language.dialoguePausedCharacters.contains(currentLetter) ? EXTENDED_DELAY : DEFAULT_DELAY) * speedMultiplier;
			dialogue.text = dialogue.text + currentLetter;

			if (soundTimer <= 0 && !Language.dialogueSilentCharacters.contains(currentLetter)) {
				soundTimer = SOUND_DELAY;
				SuffState.playUISound(Paths.getSound('ui/trinkets/dialogue'));
			}
			if (currentLetterIndex == (currentDialogue.length - 1)) {
				finishDialogue(false);
			}
		}
		if (FlxG.mouse.overlaps(bg, this.camera) && FlxG.mouse.justPressed) {
			if (currentLetterIndex < (currentDialogue.length - 1))
				finishDialogue(true);
			else
				nextDialogue();
		}
	}

	function finishDialogue(isSkipped:Bool = false) {
		currentLetterIndex = (currentDialogue.length - 1);
		dialogue.text = currentDialogue;
		nextArrow.visible = true;
		if (onSkip != null && isSkipped)
			onSkip();
		if (onFinish != null)
			onFinish();
	}

	public function setQueue(newQueue:Dynamic) {
		if (newQueue == null) return;
		if (newQueue is Array) {
			var queue:Array<String> = cast newQueue;
			dialogueQueue = queue.copy();
		} else if (newQueue is String) {
			dialogueQueue = [newQueue];
		}
	}
}
