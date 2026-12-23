package irr.ui.objects;

import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import irr.shaders.GaussianBlurShader;
import flixel.util.FlxColor;
import openfl.filters.BitmapFilterQuality;
import irr.backend.Preferences;
import flixel.util.FlxTimer;
import irr.backend.Paths;

using StringTools;

class JukeboxBarText extends FlxSpriteGroup {
	var blurredText:FlxText;
	var blurredTextShader:GaussianBlurShader;
	var whiteText:FlxText;

	public var glowColor(default, set):FlxColor = 0xFFFFFFFF;

	function set_glowColor(value:FlxColor):FlxColor {
		if (Preferences.data.enableGLSL) {
			blurredText.color = value;
			whiteText.textField.filters = [
				new openfl.filters.GlowFilter(value, 1, 5, 5, 210)
			];
		} else {
			whiteText.color = value;
		}
		return this.glowColor = value;
	}

	public function new(x, y, text = '') {
		super(x, y);

		if (Preferences.data.enableGLSL) {
			blurredText = new FlxText(0, 0, 0, text, 48);
			blurredText.font = Paths.getFont('default', false);
			blurredTextShader = new GaussianBlurShader(6);
			blurredText.shader = blurredTextShader;
		}
		whiteText = new FlxText(0, 0, 0, text, 48);
		whiteText.font = Paths.getFont('default', false);

		if (blurredText != null)
			add(blurredText);
		add(whiteText);
	}

	var flickerState:Bool = false;
	var flickerTimer:FlxTimer;
}