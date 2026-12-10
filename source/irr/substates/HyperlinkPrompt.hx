package irr.substates;

import flixel.text.FlxText;
import irr.backend.Language;
import irr.backend.Utilities;

class HyperlinkPrompt extends ChoicePrompt {
	public function new(hyperlink:String, flipChoices:Bool = false) {
		var text:FlxText = new FlxText(hyperlink, 32);
		super(Language.getPhrase('hyperlink.prompt', [hyperlink]), function() {
			Utilities.browserLoad(hyperlink);
		}, Math.max(320, text.width + 64));
		text.destroy();
	}
}
