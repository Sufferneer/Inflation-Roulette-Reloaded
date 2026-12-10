package irr.ui.objects;

import flixel.addons.ui.FlxUI9SliceSprite;
import openfl.geom.Rectangle;

class DialogueBox extends FlxSpriteGroup {
	var bg:FlxSprite;
	var dialogue:FlxText;

	var dialogueQueue:Array<String> = []; // First item is dequeued
	var currentDialogue:String = '';
	var currentLetterIndex = -1;
	var speedMultiplier:Float = 1;
	var letterTimer:Float = 0;
	var soundTimer:Float = 0;

	static final EXTENDED_DELAY_CHARACTERS = [',', '.', ';', ':', '!', '?', '~'];
	static final SILENT_CHARACTERS = [',', '.', ';', ':', '!', '?', '~', '(', ')', '-'];
	static final DEFAULT_DELAY = 0.0625;
	static final EXTENDED_DELAY = 0.125;

	public function new(x:Float = 0, y:Float = 0, width:Float = 1200, height:Float = 240) {
		super();

		var bgRect = new Rectangle(0, 0, Std.int(width), Std.int(height));
		var nineSlice = [6, 6, 122, 122];

		bg = new FlxUI9SliceSprite(0, 0, Paths.getImagePath('ui/menus/trinkets'), bgRect, nineSlice, 0x11);
		bg.color = 0xFF000000;
		bg.alpha = 0.4;
		add(bg);

		dialogue = new FlxText(0, 0, '', 32);
		dialogue.color = 0xFFFFFFFF;
		add(dialogue);
	}

	public function dequeue() {
		currentDialogue = dialogueQueue[0];
		dialogueQueue.shift();
	}

	override public function update(elapsed:Float) {
		super.update(elapsed);
		letterTimer -= elapsed;
		if (soundTimer < 0) soundTimer -= elapsed;
		if (letterTimer <= 0 && currentLetterIndex < (currentDialogue.length - 1)) {
			currentLetterIndex ++;
			letterTimer = (EXTENDED_DELAY_CHARACTERS.contains(currentDialogue.charAt(currentLetterIndex)) ? EXTENDED_DELAY : DEFAULT_DELAY) * speedMultiplier;
			dialogue.text = dialogue.text + currentDialogue.charAt(currentLetterIndex);

			if (soundTimer <= 0) {
				soundTimer = 0.0625;
				SuffState.playUISound(Paths.getSound('ui/trinkets/dialogue'));
			}
		}
	}

	public function setQueue(newQueue:Array<String> = null) {
		if (newQueue == null) return;
		dialogueQueue = newQueue.copy();
	}
}
