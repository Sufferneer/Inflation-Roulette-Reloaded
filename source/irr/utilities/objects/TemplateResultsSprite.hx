package irr.utilities.objects;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.graphics.FlxGraphic;
import irr.backend.Gameplay;
import irr.backend.Paths;

class TemplateResultsSprite extends FlxSprite {
	public function new(x:Float = 0, y:Float = 0, animName:String = 'idleStanding') {
		super(x, y);
		var characterID = FlxG.random.getObject(Gameplay.unlockedCharacterList);
		frames = Paths.getSparrowAtlas('ui/menus/results/characters/$characterID');
		animation.addByPrefix('idle', animName + '0', 24, true);
		animation.play('idle', true);
	}
}
