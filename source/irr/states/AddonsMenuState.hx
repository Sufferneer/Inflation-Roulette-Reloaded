package irr.states;

import irr.backend.Addons;
import irr.backend.typedefs.AddonMetadata;
import irr.states.MainMenuState;
import irr.ui.objects.AddonMenuItem;
import irr.ui.objects.SuffIconButton;
import irr.ui.objects.SuffScrollBar;
import flixel.group.FlxSpriteGroup;
import irr.ui.SuffState;
import flixel.addons.display.FlxBackdrop;
import flixel.FlxSprite;
import irr.backend.Language;
import irr.backend.WindowUtil;
import flixel.FlxG;
import irr.backend.Paths;
import irr.backend.ScreenSafeArea;
import flixel.text.FlxText;
import flixel.math.FlxMath;
import sys.FileSystem;
import flixel.tweens.FlxTween;
import irr.backend.Controls;
import flixel.util.FlxColor;

using StringTools;

class AddonsMenuState extends SuffState {
	var bg:FlxSprite;
	var icons:FlxBackdrop;
	var modBG:FlxSprite;
	var modItems:FlxTypedSpriteGroup<AddonMenuItem> = new FlxTypedSpriteGroup<AddonMenuItem>();
	var modItemsScrollBar:SuffScrollBar;

	var modBannerBG:FlxSprite;
	var modBanner:FlxSprite;
	var modBannerVignette:FlxSprite;

	var modMetadataItems:FlxSpriteGroup = new FlxSpriteGroup();
	var modMetadataItemsScrollBar:SuffScrollBar;

	var noAddonsInstalled:Bool = false;

	public static final padding:Int = 20;
	public static final itemCount:Int = 5;

	final scrollBarWidth:Int = 30;

	var reloadAddonsButton:SuffIconButton;
	var openAddonsFolderButton:SuffIconButton;

	public override function create() {
		super.create();

		Addons.reloadAddons();
		WindowUtil.setTitle(Language.getPhrase('addonsMenu.windowDisplay'));

		bg = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFFFFFFFF);
		bg.alpha = 0.5;
		add(bg);

		icons = new FlxBackdrop(Paths.getImage('ui/menus/addons/bg'));
		icons.scale.set(2, 2);
		icons.updateHitbox();
		icons.velocity.set(-40, -40);
		icons.alpha = 0.5;
		add(icons);

		var exitButton = new SuffIconButton(20, 20 + ScreenSafeArea.Y, 'buttons/exit', null, 2);
		exitButton.x = FlxG.width - exitButton.width - 20 - ScreenSafeArea.X;
		exitButton.onClick = function() {
			backToMainMenu();
		};

		reloadAddonsButton = new SuffIconButton(20, 20 + ScreenSafeArea.Y, 'buttons/restart', null, 2);
		reloadAddonsButton.x = exitButton.x - reloadAddonsButton.width - 20;
		reloadAddonsButton.tooltipText = Language.getPhrase('addonsMenu.reloadAddons');
		reloadAddonsButton.onClick = function() {
			Addons.reloadAddons();
			FlxG.resetState();
		}

		#if desktop
		openAddonsFolderButton = new SuffIconButton(20, 20 + ScreenSafeArea.Y, 'buttons/folder', null, 2);
		openAddonsFolderButton.x = reloadAddonsButton.x - openAddonsFolderButton.width - 20;
		openAddonsFolderButton.tooltipText = Language.getPhrase('addonsMenu.openAddonsFolder');
		openAddonsFolderButton.onClick = function() {
			#if sys
			var winPath = './addons';
			switch (Sys.systemName()) {
				case "Windows":
					Sys.command("explorer", [winPath.replace('/', '\\')]);
				case "Mac":
					Sys.command("open", [winPath]);
				case "Linux":
					Sys.command("xdg-open", [winPath]);
			}
			#else
			trace("Opening system folders is not supported on this target.");
			#end
		}
		#end

		SuffState.playMusic('addons');

		var leAddons = Addons.globalAddons;

		if (leAddons.length <= 0) {
			noAddonsInstalled = true;

			var noModsDetected:FlxText = new FlxText(0, 0, 0, Language.getPhrase('addonsMenu.noAddonsDetected.title'));
			noModsDetected.setFormat(Paths.getFont('default'), 64);

			var noModsDetectedDesc:FlxText = new FlxText(0, 0, Std.int(noModsDetected.width * 1.5), Language.getPhrase('addonsMenu.noAddonsDetected.content'));
			noModsDetectedDesc.setFormat(Paths.getFont('default'), 32, 0xFFFFFFFF, CENTER);

			noModsDetected.screenCenter(X);
			noModsDetected.y = (FlxG.height - (noModsDetected.height + noModsDetectedDesc.height)) / 2;
			noModsDetectedDesc.screenCenter(X);
			noModsDetectedDesc.y = (FlxG.height - (noModsDetected.height + noModsDetectedDesc.height)) / 2 + noModsDetected.height;
			add(noModsDetected);
			add(noModsDetectedDesc);

			bg.color = 0xFF404040;
			add(openAddonsFolderButton);
			add(reloadAddonsButton);
			add(exitButton);

			return;
		}

		modBG = new FlxSprite(padding, 0).makeGraphic(Std.int(FlxG.width / 2 - padding - scrollBarWidth), Std.int(FlxG.height), 0xFF000000);
		modBG.alpha = 0.5;
		add(modBG);

		AddonMenuItem.defaultWidth = Std.int(modBG.width);
		AddonMenuItem.defaultHeight = Std.int(modBG.height / AddonsMenuState.itemCount);

		add(modItems);
		for (i in 0...leAddons.length) {
			var folder:String = leAddons[i];
			var leModData:AddonMetadata = cast Addons.getAddonMetadata(folder);

			var item:AddonMenuItem = new AddonMenuItem(modBG.x, modBG.y + AddonMenuItem.defaultHeight * i, folder, leModData);
			item.onClick = function() {
				changeDisplayedMetadata(folder, leModData);
			}
			modItems.add(item);
		}

		var modItemsScrollLimit:Float = 0;

		if (modItems.height > FlxG.height) {
			modItemsScrollLimit = modItems.height - FlxG.height;
		}

		modItemsScrollBar = new SuffScrollBar(modBG.x + modBG.width, modBG.y, function(percent:Float) {
			modItems.y = FlxMath.lerp(0, FlxG.height - modItems.height, percent);
		}, scrollBarWidth, modBG.y, modItems.height);
		modItemsScrollBar.visible = (modItems.height > FlxG.height);
		modItemsScrollBar.disabled = !modItemsScrollBar.visible;
		modItemsScrollBar.scrollWidth = modItemsScrollBar.mouseScrollWidth = [-FlxG.width / 2, 0];
		add(modItemsScrollBar);

		modBanner = new FlxSprite();

		modBannerVignette = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/addons/bannerVignette'));
		modBannerVignette.alpha = 0.5;
		changeBanner('');

		modBannerBG = new FlxSprite();
		modBannerBG.makeGraphic(Std.int(modBanner.width), FlxG.height, 0xFF000000);
		modBannerBG.alpha = 0.5;
		modBannerBG.x = modBanner.x;
		modBannerBG.y = modBanner.y;
		add(modBannerBG);

		add(modMetadataItems);

		add(modBanner);
		add(modBannerVignette);

		modMetadataItemsScrollBar = new SuffScrollBar(0, 0, scrollBarWidth);
		modMetadataItemsScrollBar.mouseScrollWidth = [0, FlxG.width];
		add(modMetadataItemsScrollBar);

		if (leAddons.length > 0) {
			changeDisplayedMetadata(leAddons[0], modItems.members[0].addon);
		} else {
			changeDisplayedMetadata('', null);
		}

		add(openAddonsFolderButton);
		add(reloadAddonsButton);
		add(exitButton);
	}

	function changeDisplayedMetadata(folder:String, addon:AddonMetadata = null) {
		changeBanner(folder);

		modMetadataItems.clear();

		if (addon == null)
			return;
		var modMetadataY:Float = 0;

		var modMetadataTitle = new FlxText(modBannerBG.x + 16, modMetadataY, modBannerBG.width - 32, addon.name, 48);
		modMetadataTitle.font = Paths.getFont('default', false);
		modMetadataItems.add(modMetadataTitle);
		modMetadataY += modMetadataTitle.height;
		var modMetadataDesc = new FlxText(modMetadataTitle.x, modMetadataY, modMetadataTitle.width, addon.description, 32);
		modMetadataDesc.font = Paths.getFont('default', false);
		modMetadataY += modMetadataDesc.height + 32;
		modMetadataItems.add(modMetadataDesc);
		var authorStr:String = '';
		var authors:Array<Array<String>> = addon.authors;
		for (i in 0...authors.length) {
			var name:String = authors[i][0];
			var role:String = authors[i][1];
			if (authorStr.length > 0)
				authorStr += '\n';
			authorStr += '$name - $role';
		}
		var modAuthorsText = new FlxText(modMetadataTitle.x, modMetadataY, modMetadataDesc.width, authorStr, 32);
		modAuthorsText.font = Paths.getFont('default', false);
		modMetadataItems.add(modAuthorsText);

		modMetadataItems.y = modBanner.y + modBanner.height;

		if (modMetadataItemsScrollBar != null) {
			modMetadataItemsScrollBar.x = modBannerBG.x - modMetadataItemsScrollBar.width;
			var bounds:Float = FlxG.height - (modBanner.y + modBanner.height);
			var valueToScroll:Float = modMetadataItems.height / bounds;
			if (valueToScroll > 1) {
				modMetadataItemsScrollBar.reloadDimensions(scrollBarWidth, modBG.y, valueToScroll * FlxG.height);
				modMetadataItemsScrollBar.disabled = false;
				modMetadataItemsScrollBar.visible = true;
			} else {
				modMetadataItemsScrollBar.disabled = true;
				modMetadataItemsScrollBar.visible = false;
			}
			modMetadataItemsScrollBar.scrollCallback = function(percent:Float) {
				modMetadataItems.y = FlxMath.lerp(modBanner.y + modBanner.height,  FlxG.height - modMetadataItems.height, percent);
			}
		}

		FlxTween.cancelTweensOf(bg, ['color']);
		FlxTween.color(bg, 1, bg.color, FlxColor.fromString(addon.color));
	}

	function changeBanner(folder:String) {
		var path:String = Paths.getPathInAddons('$folder/banner.png');
		if (!FileSystem.exists(path)) {
			path = Paths.getPathInAddons('$folder/metadata/banner.png');
		}
		if (!FileSystem.exists(path)) {
			path = Paths.getImagePath('ui/menus/addons/defaultBanner');
		}
		var leImage = Paths.cacheBitmap(path);
		var leWidth:Float = Std.int(FlxG.width / 2 - padding - scrollBarWidth);
		modBanner.loadGraphic(leImage);
		modBanner.setGraphicSize(Std.int(leWidth), Std.int(leWidth / 16 * 9));
		modBanner.updateHitbox();

		modBannerVignette.setGraphicSize(Std.int(modBanner.width), Std.int(modBanner.height));
		modBannerVignette.updateHitbox();

		modBannerVignette.x = modBanner.x = FlxG.width - modBanner.width - padding;
		modBannerVignette.y = modBanner.y;
	}

	// var modItemsScroll:Float = 0;
	// var modItemsScrollLerped:Float = 0;

	// var modMetadataItemsScroll:Float = 0;
	// var modMetadataItemsScrollLerped:Float = 0;

	// static final scrollLerpFactor:Float = 10;

	public override function update(elapsed:Float) {
		super.update(elapsed);

		if (Controls.justPressed('exit')) {
			backToMainMenu();
		}

		if (noAddonsInstalled)
			return;
		/*
		if (FlxG.mouse.pressed) {
			if (modMetadataItemsScrollBar.visible && FlxG.mouse.x > FlxG.width / 2) {
				modMetadataItemsScroll = modMetadataItemsScroll + (FlxG.mouse.deltaViewY) * (FlxG.height / modMetadataItemsScrollBar.height);
				boundModMetadataItemsY();
			} else if (modItemsScrollBar.visible && FlxG.mouse.x < FlxG.width / 2) {
				modItemsScroll = modItemsScroll + (FlxG.mouse.deltaViewY) * (FlxG.height / modItemsScrollBar.height);
				boundModItemsY();
			}
		}

		modItemsScrollLerped = FlxMath.lerp(modItemsScrollLerped, modItemsScroll, elapsed * scrollLerpFactor);
		modItems.y = -modItemsScrollLerped;

		modMetadataItemsScrollLerped = FlxMath.lerp(modMetadataItemsScrollLerped, modMetadataItemsScroll, elapsed * scrollLerpFactor);
		modMetadataItems.y = modBanner.y + modBanner.height - modMetadataItemsScrollLerped;

		updateModMetadataItemsScrollBar();
		 */
	}

	function backToMainMenu() {
		SuffState.playMusic('mainMenu');
		SuffState.switchState(new MainMenuState());
	}
}
