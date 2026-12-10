package irr.ui.objects;

import irr.backend.typedefs.CharacterData;
import irr.backend.typedefs.SkillData;
import irr.backend.enums.CharacterSelectSubstring;
import irr.ui.objects.GameIcon;
import flixel.text.FlxText;
import irr.backend.Paths;
import irr.backend.Language;

class CharacterSelectText extends FlxText {
	public function new(x:Float, y:Float) {
		super(x, y);
		setFormat(Paths.getFont('default'), 32, FlxColor.WHITE);

		reloadText();
	}

	public function reloadText(character:CharacterData = null, overlay:String = 'characterSelect.holdCardsToSeeInfo') {
		if (character == null) { // Default character data
			this.text = Language.getPhrase(overlay);
		} else if (character.id == 'random') {
			this.text = Language.getPhrase('character.random.description');
		} else {
			this.text = Language.getPhrase('character.${character.id}.description');
		}
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);
	}
}
