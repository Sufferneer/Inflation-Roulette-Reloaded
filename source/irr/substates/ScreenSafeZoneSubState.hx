package irr.substates;
import irr.ui.objects.SuffSlider;
import irr.ui.objects.SuffIconButton;
import irr.backend.ScreenSafeZone;
import openfl.display.Screen;
import irr.ui.SuffSubState;
import flixel.FlxSprite;
import irr.backend.WindowUtil;
import irr.backend.Language;
import irr.backend.Paths;
import flixel.FlxG;
import flixel.text.FlxText;
import irr.backend.Preferences;
import irr.backend.Controls;

class ScreenSafeZoneSubState extends SuffSubState {
	var bounds:FlxSprite;
	var cornerTopLeft:FlxSprite;
	var cornerTopRight:FlxSprite;
	var cornerBottomLeft:FlxSprite;
	var cornerBottomRight:FlxSprite;
	var slider:SuffSlider;
	var exitButton:SuffIconButton;

	public function new() {
		super();

		WindowUtil.setTitle(Language.getPhrase('optionsMenu.windowDisplay'), Language.getPhrase('option.screenSafeZone.name'));

		var bg:FlxSprite = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/options/bg'));
		bg.color = 0x303030;
		bg.setGraphicSize(FlxG.width);
		bg.updateHitbox();
		bg.screenCenter();
		add(bg);

		bounds = new FlxSprite().makeGraphic(FlxG.width, FlxG.height);
		bounds.alpha = 0.25;
		add(bounds);

		cornerTopLeft = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/options/boundsCorner'));
		add(cornerTopLeft);

		cornerTopRight = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/options/boundsCorner'));
		cornerTopRight.flipX = true;
		add(cornerTopRight);

		cornerBottomLeft = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/options/boundsCorner'));
		cornerBottomLeft.flipY = true;
		add(cornerBottomLeft);

		cornerBottomRight = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/options/boundsCorner'));
		cornerBottomRight.flipX = true;
		cornerBottomRight.flipY = true;
		add(cornerBottomRight);

		var title = new FlxText(0, 0, FlxG.width * 0.5, Language.getPhrase('option.screenSafeZone.name'), 48);
		title.alignment = CENTER;
		title.screenCenter(X);

		var subtitle = new FlxText(0, 0, title.width, Language.getPhrase('option.screenSafeZone.description'), 32);
		subtitle.alignment = CENTER;
		subtitle.screenCenter(X);

		slider = new SuffSlider(0, 0, function(value:Float) {
			updateSafeZone(value);
		}, 0, 1, 0.05, function(value:Float) {
			return '${Math.round(value * 100)}%';
		}, Preferences.data.screenSafeZone, function(value:Float) {
			updateSafeZone(value);
		});
		slider.screenCenter(X);

		title.y = (FlxG.height - (title.height + subtitle.height + 16 + slider.height)) / 2;
		subtitle.y = title.y + title.height + 8;
		slider.y = subtitle.y + subtitle.height + 8;

		add(title);
		add(subtitle);
		add(slider);

		updateSafeZone(Preferences.data.screenSafeZone);

		exitButton = new SuffIconButton(20, 20 + ScreenSafeZone.Y, 'buttons/exit', null, 2);
		exitButton.x = FlxG.width - exitButton.width - 20 - ScreenSafeZone.X;
		exitButton.onClick = function() {
			exit();
		};
		add(exitButton);
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);

		if (Controls.justPressed('exit'))
			exit();
	}

	function updateSafeZone(value:Float) {
		Preferences.data.screenSafeZone = value;

		var scale = 1 - value * 0.2;
		bounds.scale.set(scale, scale);
		bounds.updateHitbox();
		bounds.screenCenter();

		cornerTopLeft.setPosition(bounds.x, bounds.y);
		cornerTopRight.setPosition(bounds.x + bounds.width - cornerTopRight.width, bounds.y);
		cornerBottomLeft.setPosition(bounds.x, bounds.y + bounds.height - cornerBottomLeft.height);
		cornerBottomRight.setPosition(bounds.x + bounds.width - cornerBottomRight.width, bounds.y + bounds.height - cornerBottomLeft.height);

		ScreenSafeZone.recalculateConstants();
		if (exitButton != null) {
			exitButton.x = FlxG.width - exitButton.width - 20 - ScreenSafeZone.X;
			exitButton.y = 20 + ScreenSafeZone.Y;
		}
	}

	function exit() {
		Preferences.data.screenSafeZone = slider.currentValue;
		WindowUtil.setTitle(Language.getPhrase('optionsMenu.windowDisplay'));
		close();
	}
}
