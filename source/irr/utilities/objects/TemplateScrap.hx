package irr.utilities.objects;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.graphics.FlxGraphic;
import irr.backend.CommonUtil;
import irr.backend.Paths;
import irr.backend.Gameplay;

class TemplateScrap extends FlxSprite {
	public function new(x:Float = 0, y:Float = 0) {
		super(x, y);
		var characterID = FlxG.random.getObject(Gameplay.unlockedCharacterList);
		var leImage:FlxGraphic = Paths.getImage('game/particles/scraps/$characterID') ?? Paths.getImage('game/particles/scrap/$characterID') ?? Paths.getImage('game/particles/scraps/placeholder');
		loadGraphic(leImage, true, leImage.height, leImage.height);
		animation.add('idle', [FlxG.random.int(0, Std.int(leImage.width / leImage.height) - 1)]);
		animation.play('idle');
	}
}
