package irr.utilities.substates;

#if _ALLOW_UTILITIES
import irr.backend.FileDialogHandler;
#end
import flash.net.FileFilter;
import irr.ui.objects.SuffIconButton;
import openfl.display.BitmapData;
import openfl.utils.ByteArray;
import openfl.display.PNGEncoderOptions;
import irr.substates.ErrorPrompt;
import irr.ui.objects.SuffButton;
import flixel.FlxSprite;
import flixel.FlxG;
import irr.backend.Language;
import flixel.text.FlxText;
import irr.backend.Paths;
import sys.io.File;
import irr.utilities.objects.TemplateCharacter;
import irr.ui.objects.SuffBar;
import irr.utilities.objects.TemplateScrap;
import irr.utilities.objects.TemplateCard;
import flixel.FlxObject;
import irr.utilities.objects.TemplateResultsSprite;

using StringTools;

class SpriteBrowseImagePrompt extends UtilitiesBaseMenuSubState {
	var exitButton:SuffIconButton;

	public static var instance:SpriteBrowseImagePrompt;
	var templateCharacter:TemplateCharacter;
	var templateScrap:TemplateScrap;
	var templateCard:TemplateCard;
	var templateResultsSprite:TemplateResultsSprite;
	var animationBar:SuffBar;

	var loadFileButton:SuffButton;
	var downloadTemplate:SuffButton;
	public static var loadFileFunction:String -> Void;
	var fileDialog:FileDialogHandler = new FileDialogHandler();
	public function new(width:Float, height:Float, template:String = 'silhouette', ?animation:String = '') {
		super();

		var bg:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF000000);
		bg.alpha = 0.5;
		add(bg);

		var hasAnimation:Bool = true;
		if (animation == 'scraps') {
			templateScrap = new TemplateScrap();
			templateScrap.x = FlxG.width * 0.5 + (FlxG.width * 0.5 - templateScrap.width) * 0.5;
			templateScrap.y = (FlxG.height - templateScrap.height) * 0.5;
			add(templateScrap);
		} else if (animation.startsWith('card') || animation.startsWith('banner')) {
			templateCard = new TemplateCard(animation == 'cardBG' ? BACKGROUND : (animation.startsWith('banner') ? BANNER : CHARACTER));
			templateCard.x = FlxG.width * 0.5 + (FlxG.width * 0.5 - templateCard.width) * 0.5;
			templateCard.y = (FlxG.height - templateCard.height) * 0.5;
			templateCard.playAnim((animation == 'cardCharIdle' || animation == 'bannerAppear') ? 'idle' : 'selected');
			add(templateCard);

			if (animation != 'cardBG') {
				animationBar = initAnimBar(templateCard);
				add(animationBar);
			}
		} else if (animation.startsWith('results_')) {
			var animName = animation.replace('results_', '');
			templateResultsSprite = new TemplateResultsSprite(animName);
			templateResultsSprite.x = FlxG.width * 0.5 + (FlxG.width * 0.5 - templateResultsSprite.width) * 0.5;
			templateResultsSprite.y = (FlxG.height - templateResultsSprite.height) * 0.5 - 80;
			templateResultsSprite.animation.play(animName, true);
			add(templateResultsSprite);

			animationBar = initAnimBar(templateResultsSprite);
			add(animationBar);
		} else if (animation != '') {
			templateCharacter = new TemplateCharacter(animation);
			templateCharacter.x = FlxG.width * 0.5 + (FlxG.width * 0.5 - templateCharacter.width) * 0.5;
			templateCharacter.y = (FlxG.height - templateCharacter.height) * 0.5;
			if (templateCharacter.hasAnim(animation)) {
				templateCharacter.playAnim(animation);
				add(templateCharacter);

				animationBar = initAnimBar(templateCharacter);
				add(animationBar);
			} else hasAnimation = false;
		} else {
			hasAnimation = false;
		}

		loadFileButton = new SuffButton(0, 0, Language.getPhrase('utilitiesMenu.browseImage'), 500, 100);
		loadFileButton.x = hasAnimation ? (FlxG.width * 0.5 - loadFileButton.width) * 0.5 : (FlxG.width - loadFileButton.width) * 0.5;
		loadFileButton.screenCenter(Y);
		loadFileButton.onClick = function() {
			fileDialog.open(null, Language.getPhrase('utilitiesMenu.browseImage'), [new FileFilter('PNG', 'png')], function () {
				try {
					var bitmapData:BitmapData = BitmapData.fromFile(fileDialog.path);
					openSubState(new EditImagePrompt(bitmapData, width, height, template));
				} catch(e:Dynamic) {
					openSubState(new ErrorPrompt(e.message));
				}
			});
		}
		loadFileButton.y -= 65;
		add(loadFileButton);

		downloadTemplate = new SuffButton(0, 0, Language.getPhrase('utilitiesMenu.browseImage.downloadTemplate'), 500, 100);
		downloadTemplate.x = hasAnimation ? (FlxG.width * 0.5 - downloadTemplate.width) * 0.5 : (FlxG.width - downloadTemplate.width) * 0.5;
		downloadTemplate.screenCenter(Y);
		downloadTemplate.y += 65;
		downloadTemplate.onClick = function() {
			fileDialog.save(template + '.png', function() {
				var bitmapData:BitmapData = BitmapData.fromFile(Paths.getImagePath('ui/menus/utilities/' + template));
				var bytes:ByteArray = bitmapData.encode(bitmapData.rect, new PNGEncoderOptions());
				File.saveBytes(fileDialog.path.replace('\\', '/'), bytes);
			});
		}
		add(downloadTemplate);

		var text:FlxText = new FlxText(0, 0, Language.getPhrase('utilitiesMenu.browseImage.recommendedSize', [width, height]), 16);
		text.x = Std.int(loadFileButton.x + (loadFileButton.width - text.width) * 0.5);
		text.y = Std.int(loadFileButton.y + loadFileButton.height);
		add(text);

		exitButton = new SuffIconButton(10, 10, 'buttons/exit', null, 2);
		exitButton.x = FlxG.width - exitButton.width - 10;
		exitButton.onClick = function() {
			leaveMenu();
		}
		add(exitButton);

		instance = this;
	}

	function initAnimBar(target:FlxSprite) {
		return new SuffBar(target.x + (target.width - 320) * 0.5, target.y + target.height, function() {
			return target.animation.curAnim.curFrame;
		}, 0, target.animation.curAnim.numFrames, 320, 20, 2,
			target.animation.curAnim.numFrames, 0x00000000, 0xFFFFFFFF);
	}
}
