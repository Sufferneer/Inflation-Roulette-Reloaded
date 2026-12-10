package irr.substates;

import irr.ui.SuffSubState;
import flixel.FlxSprite;
import flixel.text.FlxText;
import irr.ui.objects.SuffButton;
import flixel.FlxG;
import irr.backend.Language;
import irr.backend.Controls;

class DangerChoicePrompt extends SuffSubState {
	var bg:FlxSprite;
	var messageText:FlxText;
	var confirmButton:SuffButton;
	var cancelButton:SuffButton;

	public function new(prompt:String = 'No name', confirmFunc:Void->Void = null, cancelFunc:Void->Void = null) {
		super();

		bg = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF000000);
		bg.alpha = 0.825;
		bg.scrollFactor.set();
		add(bg);

		messageText = new FlxText(0, 0, FlxG.width * 0.75, prompt, 48);
		messageText.alignment = CENTER;
		messageText.screenCenter();
		messageText.scrollFactor.set();

		confirmButton = new SuffButton(0, 0, Language.getPhrase('menu.confirm'), null, null, 300, 100);
		confirmButton.onClick = function() {
			if (confirmFunc != null) confirmFunc();
			close();
		};
		confirmButton.btnBGColor = 0xFFFF4040;
		confirmButton.btnBGColorHovered = confirmButton.btnBGColorClicked = 0xFFFF8080;
		confirmButton.btnOutlineColor = 0xFF800060;
		confirmButton.btnOutlineColorHovered = confirmButton.btnOutlineColorClicked = 0xFFFFFFFF;
		confirmButton.scrollFactor.set();

		cancelButton = new SuffButton(0, 0, Language.getPhrase('menu.cancel'), null, null, 300, 100);
		cancelButton.onClick = function() {
			if (cancelFunc != null) cancelFunc();
			close();
		};
		cancelButton.scrollFactor.set();

		add(messageText);
		add(confirmButton);
		add(cancelButton);

		messageText.y = (FlxG.height - (messageText.height + 20 + confirmButton.height)) / 2;
		cancelButton.x = (FlxG.width - (cancelButton.width + 20 + confirmButton.width)) / 2;
		confirmButton.x = cancelButton.x + cancelButton.width + 20;
		confirmButton.y = cancelButton.y = messageText.y + messageText.height + 20;
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);

		if (Controls.justPressed('exit'))
			close();
	}
}
