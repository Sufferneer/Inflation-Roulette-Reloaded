package irr.ui.objects;

import irr.backend.Skill;
import flixel.text.FlxText;
import flixel.FlxSprite;
import irr.backend.Paths;
import irr.backend.CommonUtil;
import irr.backend.Language;
import flixel.util.FlxColor;

class SkillCard extends SuffButton {
	public var skill:Skill;
	var skillTitle:FlxText;
	var skillDescription:FlxText;
	var skillCost:FlxText;
	var skillIcon:GameIcon;
	
	var skillBorder:FlxSprite;

	var costIcon:GameIcon;

	public var notEnoughConfidence(default, set):Bool = true;

	public function new(x:Float, y:Float, skill:Skill) {
		this.skill = skill;
		var usedImage = Paths.getImage('ui/skillCard');
		super(x, y, null, usedImage, null, usedImage.width, usedImage.height, false);

		skillBorder = new FlxSprite().loadGraphic(CommonUtil.makeBorder(usedImage.width, usedImage.height, 4));
		add(skillBorder);

		skillIcon = new GameIcon(5, 5, 'skills/${skill.id}', 90);
		skillIcon.alpha = 0.75;
		add(skillIcon);

		skillTitle = new FlxText(usedImage.height, 5, usedImage.width - usedImage.height - 6, Language.getPhrase('skill.${skill.id}.name'));
		skillTitle.setFormat(Paths.getFont('default'), 32, FlxColor.WHITE);

		skillDescription = new FlxText(skillTitle.x, skillTitle.y + skillTitle.height, usedImage.width - usedImage.height - 6,
			Language.getPhrase('skill.${skill.id}.description'));
		skillDescription.setFormat(Paths.getFont('small'), 16, FlxColor.WHITE);
		skillDescription.alpha = 0.5;

		costIcon = new GameIcon(usedImage.height, usedImage.height - 24 - 5, 'stats/confidence', 24);
		costIcon.color = 0xFF4A4399;

		skillCost = new FlxText(usedImage.height + costIcon.width + 2, costIcon.y, 0, '' + skill.cost);
		skillCost.setFormat(Paths.getFont('small'), 32, costIcon.color);
		skillCost.y = costIcon.y + (costIcon.height - skillCost.height) / 2 + 4;

		add(skillTitle);
		add(skillDescription);
		add(costIcon);
		add(skillCost);

		// skillCost.visible = costIcon.visible = (skill.cost > 0);
	}
	
	public override function update(elapsed:Float) {
		super.update(elapsed);

		skillBorder.visible = hovered && !notEnoughConfidence;
	}

	private function set_notEnoughConfidence(value:Bool):Bool{
		notEnoughConfidence = value;
		this.disabled = notEnoughConfidence;
		if (notEnoughConfidence) {
			this.btnIcon.color = 0xFF808080;
			this.alpha = 0.6;
			skillCost.text = '${Std.int(skill.cost)} · </>';
			costIcon.color = skillCost.color = 0xFFC00000;
		} else {
			this.btnIcon.color = 0xFFFFFFFF;
			this.alpha = 1;
			skillCost.text = '${Std.int(skill.cost)}';
			costIcon.color = skillCost.color = 0xFF4A4399;
		}
		return value;
	}
}