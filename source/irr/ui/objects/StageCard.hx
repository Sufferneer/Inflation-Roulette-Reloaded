package irr.ui.objects;

import flixel.FlxSprite;
import irr.backend.Paths;
import irr.backend.CommonUtil;

class StageCard extends SuffButton {
	var bg:FlxSprite;
	var outline:FlxSprite;
	var stageID:String = 'reloaded';

	public function new(x:Float, y:Float, stageID:String) {
		super(x, y, null, null, null, 320, 180, false);

		this.stageID = stageID;

		var bgGraphic = Paths.getImage('ui/menus/characterSelect/stages/$stageID');
		if (bgGraphic == null)
			bgGraphic = Paths.getImage('ui/menus/characterSelect/stages/random');
		bg = new FlxSprite().loadGraphic(bgGraphic);
		add(bg);

		outline = new FlxSprite().loadGraphic(CommonUtil.makeBorder(bg.width, bg.height, 5, 0xFFFFFFFF));
		add(outline);
	}

	override function update(elapsed:Float) {
		outline.visible = this.visible && hovered;
		super.update(elapsed);
	}
}
