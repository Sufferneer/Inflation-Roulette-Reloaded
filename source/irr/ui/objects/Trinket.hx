package irr.ui.objects;

import irr.backend.Paths;
import irr.shaders.OutlineShader;
import flixel.FlxSprite;

class Trinket extends SuffButton {
	public static final trinketSize:Int = 152;

	var sprite:FlxSprite;
	var outlineShader:OutlineShader;
	public var selected:Bool = false;
	public var purchased(default, set):Bool = false;

	function set_purchased(value:Bool):Bool {
		sprite.color = value ? 0x000000 : 0xFFFFFF;
		sprite.alpha = value ? 0.5 : 1.0;
		return purchased = value;
	}

	public function new(id:String, x:Float, y:Float) {
		super(x, y, trinketSize, trinketSize, false);

		sprite = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/shop/items/' + id));
		sprite.setGraphicSize(trinketSize, trinketSize);
		sprite.updateHitbox();
		add(sprite);

		outlineShader = new OutlineShader(0xFFFFFFFF, 4);
		sprite.shader = outlineShader;
	}

	override public function update(elapsed:Float) {
		super.update(elapsed);

		outlineShader.enabled = (this.hovered && !this.disabled) || selected;
		outlineShader.update(elapsed);
	}
}
