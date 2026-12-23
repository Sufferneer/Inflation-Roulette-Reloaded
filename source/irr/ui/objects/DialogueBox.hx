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
import irr.ui.plugins.CursorHandler;

using StringTools;

class DialogueBox extends FlxSpriteGroup {
	static final DEFAULT_DELAY = 1 / 32;
	static final EXTENDED_DELAY = 1 / 8;

	static final markupHighlight:FlxTextFormatMarkerPair = new FlxTextFormatMarkerPair(new FlxTextFormat(0xFFC000), '*');

	var bg:FlxUI9SliceSprite;
	public var bgRect:Rectangle;
	// var bgTween:FlxTween;
	var dialogue:FlxText;
	var nextArrow:FlxSprite;
	var nextArrowTick:Float = 0;

	public var onNext:Void->Void = null;
	public var onSkip:Void->Void = null;
	public var onCharacter:String->Void = null;
	public var onQueueStart:Void->Void = null;
	public var onQueueEnd:Void->Void = null;

	public var dialogueQueue:Array<String> = []; // First item is dequeued
	public var currentDialogue:String = '';
	public var currentLetterIndex = -1;
	public var speedMultiplier:Float = 1;
	var isOpen:Bool = false;
	var canClick:Bool = false;
	public var canSkip:Bool = true;
	var letterTimer:Float = DEFAULT_DELAY;

	static var parameterConstants:Array<Dynamic> = [];

	public function new(x:Float = 0, y:Float = 0, width:Float = 1200, height:Float = 240) {
		// Get milliseconds since 12-23-2026, then convert it to days (1000 ms * 60 sec * 60 min * 24 hrs)
		if (parameterConstants[0] == null) {
			parameterConstants[0] = Math.floor((Date.now().getTime() - new Date(2026, 11, 23, 0, 0, 0).getTime()) / 86400000);
		}

		super(x, y);

		bgRect = new Rectangle(0, 0, Std.int(width), Std.int(height));
		var nineSlice = [4, 4, 124, 124];

		bg = new FlxUI9SliceSprite(0, 0, Paths.getImage('ui/menus/trinkets/dialogueBox', true, false), bgRect, nineSlice, 0x11);
		bg.color = 0xFF000000;
		bg.alpha = 0.4;
		add(bg);

		dialogue = new FlxText(32, 32, width - 64, '', 32);
		// dialogue.color = 0xFFFFFFFF;
		// dialogue.setBorderStyle(OUTLINE, 0xFF000000, 1.25);
		add(dialogue);

		nextArrow = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/next'));
		nextArrow.x = bg.x + bg.width - nextArrow.width - 32;
		nextArrow.y = bg.y + bg.height - nextArrow.height - 32;
		nextArrow.visible = false;
		add(nextArrow);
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
		currentLetterIndex = -1;
		updateTextPosition();
		dialogue.text = '';
		letterTimer = 0;
		nextArrow.visible = false;
	}

	public function nextDialogue() {
		if (!canSkip)
			return;
		if (dialogueQueue.length <= 0 && isOpen) {
			dialogue.visible = nextArrow.visible = isOpen = canClick = false;
			if (onQueueEnd != null)
				onQueueEnd();
			bg.visible = false;
		} else if (dialogueQueue.length > 0 && !isOpen) {
			bg.visible = true;
			dialogue.visible = true;
			isOpen = true;
			canClick = true;
			if (onQueueStart != null)
				onQueueStart();
			dequeue();
		} else {
			dequeue();
		}
	}

	function updateTextPosition() {
		var test = new FlxText(0, 0, dialogue.fieldWidth, currentDialogue, 32);
		if (test.height > bgRect.height - 64)
			dialogue.y = Std.int(this.y + (bgRect.height - test.height) / 2);
		else
			dialogue.y = this.y + 32;
	}

	public function resize(width:Null<Float> = null, height:Null<Float> = null) {
		if (width == null && height == null)
			return;
		var newWidth:Int = Std.int(width ?? bg.width);
		var newHeight:Int = Std.int(height ?? bg.height);
		bg.resize(newWidth, newHeight);
		dialogue.fieldWidth = newWidth - 64;
		updateTextPosition();
		nextArrow.setPosition(this.x + newWidth - nextArrow.width - 32, this.y + newHeight - nextArrow.height - 32);
	}

	override public function update(elapsed:Float) {
		super.update(elapsed);
		if (currentDialogue.length <= 0) return;
		letterTimer -= elapsed;
		nextArrow.offset.y = Math.pow(Math.sin(nextArrowTick), 2) * 8;
		nextArrowTick = FlxMath.mod(nextArrowTick + elapsed * 2, Math.PI * 2);
		if (letterTimer <= 0 && currentLetterIndex < (currentDialogue.length - 1)) {
			currentLetterIndex ++;
			var currentLetter:String = currentDialogue.charAt(currentLetterIndex);
			var currentLetterCode = currentLetter.charCodeAt(0);
			if (!FlxMath.inBounds(currentLetterCode, 0xF000, 0xF012)) {
				letterTimer = (Language.dialoguePausedCharacters.contains(currentLetter) ? EXTENDED_DELAY : DEFAULT_DELAY) * speedMultiplier;
				dialogue.text = dialogue.text + currentLetter;
				dialogue.applyMarkup(dialogue.text, [markupHighlight]);
				if (!Language.dialogueSilentCharacters.contains(currentLetter)) {
					SuffState.playUISound(Paths.getSound('ui/trinkets/dialogue'), 1, FlxG.random.float(0.9, 1.1));
				}
			} else if (currentLetterCode == 0xF013)
				letterTimer = 0.625;
			if (onCharacter != null)
				onCharacter(currentLetter);
			if (currentLetterIndex == (currentDialogue.length - 1)) {
				finishDialogue(false);
			}
		}
		if (FlxG.mouse.overlaps(bg, this.camera) && currentDialogue.length > 0) {
			if (canClick)
				CursorHandler.setCursorStyle('press');
			if (FlxG.mouse.justPressed) {
				if (currentLetterIndex < (currentDialogue.length - 1))
					finishDialogue(true);
				else
					nextDialogue();
			}
		}
	}

	public function finishDialogue(isSkipped:Bool = false) {
		for (i in currentLetterIndex...currentDialogue.length) {
			var char = currentDialogue.charAt(i);
			if (onCharacter != null)
				onCharacter(char);
		}
		currentLetterIndex = (currentDialogue.length - 1);
		dialogue.text = currentDialogue;
		dialogue.applyMarkup(dialogue.text, [markupHighlight]);
		nextArrow.visible = true;
		if (onSkip != null && isSkipped)
			onSkip();
		if (onNext != null)
			onNext();
	}

	public function setQueue(newQueue:Dynamic, autoNextDialogue:Bool = true) {
		if (newQueue == null) return;
		if (newQueue is Array) {
			var queue:Array<String> = cast newQueue;
			dialogueQueue = [];
			for (index => line in queue) {
				line = Language.fillInParameters(line, parameterConstants);
				dialogueQueue[index] = line;
			}
			if (dialogueQueue.length <= 0 && autoNextDialogue) {
				currentDialogue = '';
			}
		} else if (newQueue is String) {
			dialogueQueue = [newQueue];
		}
		if (autoNextDialogue)
			nextDialogue();
	}
}
