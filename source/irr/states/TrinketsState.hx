package irr.states;

import irr.ui.objects.DialogueBox;
import irr.ui.SuffState;
import irr.backend.Paths;
import irr.backend.WindowUtil;
import irr.backend.Language;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxPoint;
import flixel.FlxObject;
import flixel.math.FlxMath;
import irr.backend.Controls;
import flixel.FlxCamera;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.group.FlxSpriteGroup;
import flixel.group.FlxSpriteContainer;
import irr.backend.Trinkets;
import irr.ui.objects.Trinket;
import irr.ui.objects.SuffScrollBar;
import flixel.text.FlxText;
import irr.backend.typedefs.TrinketData;
import irr.ui.objects.SuffButton;
import irr.ui.objects.CoinCounter;
import irr.states.TrinketsState;
import irr.backend.Achievements;
import irr.ui.objects.Coin;
import flixel.group.FlxContainer;
import irr.backend.ScreenSafeZone;
import irr.ui.objects.SuffTextButton;
import flixel.FlxBasic;
import flixel.group.FlxGroup;
import irr.backend.CommonUtil;
import irr.ui.objects.SuffIconButton;
import irr.states.extras.GalleryMainMenuState;
import irr.states.extras.JukeboxState;

enum TrinketsStateCurrentMenu {
	NONE;
	SHOP;
	EXTRAS;
	TALK;
}

class TrinketsState extends SuffState {
	var shopkeeper:FlxSprite;
	var talkHitbox:SuffButton;
	public var dialogueBox:DialogueBox;
	public var coinCounter:CoinCounter;
	public var coinParticles:FlxTypedContainer<Coin>;

	static final shopkeeperSprites:Map<String, String> = [
		'\uF003' => 'default',
		'\uF004' => 'wave',
		'\uF005' => 'pointLeft',
		'\uF006' => 'pointRight',
		'\uF007' => 'proud',
		'\uF008' => 'cheer',
		'\uF009' => 'pointFront',
		'\uF00A' => 'annoyed',
		'\uF00B' => 'surprised',
		'\uF00C' => 'wink',
		'\uF00D' => 'shy',
		'\uF00E' => 'laugh',
		'\uF00F' => 'shyLookLeft',
		'\uF010' => 'shyLookRight',
		'\uF011' => 'read',
		'\uF012' => 'question',
		'\uF014' => 'tease',
		'\uF015' => 'blush',
		'\uF016' => 'flustered'
	];

	var shopMenu:ShopMenu;
	var extrasMenu:ExtrasMenu;
	var talkMenu:TalkMenu;
	var exitButton:SuffIconButton;

	public var camGame:FlxCamera;
	public var camHUD:FlxCamera;

	public var currentMenu:TrinketsStateCurrentMenu = NONE;

	public static var instance:TrinketsState;
	public static var hasOpened:Bool = false;

	public var allowInput:Bool = false;

	var blackShutter:FlxSprite;

	public override function create() {
		Paths.clearUnusedMemory();
		Paths.clearStoredMemory();

		camGame = new FlxCamera();
		camGame.bgColor = 0xFF3D2F27;
		camHUD = new FlxCamera();
		camHUD.bgColor.alpha = 0;

		FlxG.cameras.reset(camGame);
		FlxG.cameras.add(camHUD, false);

		super.create();

		instance = this;

		WindowUtil.setTitle(Language.getPhrase('trinketsMenu.windowDisplay'));

		FlxG.camera.follow(cameraPosLerped, LOCKON);

		FlxG.camera.fade(FlxColor.BLACK, 0.5, true);
		FlxG.camera.zoom = 0.9;
		FlxTween.tween(FlxG.camera, {zoom: 1}, 0.5, {
			ease: FlxEase.quintOut
		});

		var bg:FlxSprite = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/bg'));
		bg.setGraphicSize(FlxG.width + 64, FlxG.height + 64);
		bg.updateHitbox();
		bg.screenCenter();
		bg.scrollFactor.set(0.6, 0.6);
		add(bg);

		shopkeeper = new FlxSprite();
		shopkeeper.frames = Paths.getSparrowAtlas('ui/menus/trinkets/shopkeeper');
		for (flag => anim in shopkeeperSprites)
			shopkeeper.animation.addByPrefix(anim, anim + '0', 24);
		shopkeeperPlayAnim('default');
		shopkeeper.screenCenter(X);
		shopkeeper.y = FlxG.height - shopkeeper.height + 32;

		talkHitbox = new SuffButton(0, 0, shopkeeper.width - 200, shopkeeper.height - 400, false);
		talkHitbox.onClick = function() {
			switchMenu(TALK);
		}
		talkHitbox.screenCenter(X);
		talkHitbox.y = FlxG.height - talkHitbox.height + 32 - 200;

		add(talkHitbox);
		add(shopkeeper);

		var desk:FlxSprite = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/desk'));
		desk.screenCenter(X);
		desk.y = FlxG.height - desk.height + 32;
		add(desk);

		coinParticles = new FlxTypedContainer<Coin>(60);
		add(coinParticles);

		coinCounter = new CoinCounter();
		coinCounter.scrollFactor.set();
		coinCounter.x = FlxG.width;
		coinCounter.y = 16;
		// coinCounter.camera = camHUD;
		add(coinCounter);

		shopMenu = new ShopMenu();
		shopMenu.scrollFactor.set();
		// shopMenu.camera = camHUD;
		add(shopMenu);

		extrasMenu = new ExtrasMenu();
		extrasMenu.scrollFactor.set();
		// extrasMenu.camera = camHUD;
		add(extrasMenu);

		talkMenu = new TalkMenu();
		CommonUtil.setGroupCamera(talkMenu, camHUD);
		add(talkMenu);

		exitButton = new SuffIconButton(20, 20 + ScreenSafeZone.Y, 'buttons/exit', null, 2);
		exitButton.x = FlxG.width - exitButton.width - 30 - ScreenSafeZone.X;
		exitButton.onClick = function() {
			if (currentMenu != NONE)
				switchMenu(NONE);
			else
				exitMenu();
		};
		add(exitButton);

		dialogueBox = new DialogueBox(0, 0, FlxG.width - 80 - ScreenSafeZone.X * 2, 220 - ScreenSafeZone.Y * 0.5);
		dialogueBox.x = 40 + ScreenSafeZone.X;
		dialogueBox.y = FlxG.height - dialogueBox.height - 20 - ScreenSafeZone.Y;
		dialogueBox.camera = camHUD;
		if (!hasOpened) {
			if (!Trinkets.visitedTrinketsMenu) {
				Trinkets.visitedTrinketsMenu = true;
				dialogueBox.setQueue(Language.getPhraseArray('trinketsMenu.dialogue.firstOpen'), false);
			} else {
				dialogueBox.setQueue(Language.getPhraseFromRandom('trinketsMenu.dialogue.open'), false);
				allowInput = true;
			}
			SuffState.playMusic('trinkets');
			hasOpened = true;
		} else {
			dialogueBox.setQueue(Language.getPhraseFromRandom('trinketsMenu.dialogue.open'), false);
			allowInput = true;
		}
		dialogueBox.onQueueEnd = function() {
			allowInput = true;
			shopkeeperPlayAnim('default');
		}
		dialogueBox.onCharacter = function(char:String) {
			if (shopkeeperSprites.exists(char))
				shopkeeperPlayAnim(shopkeeperSprites.get(char));
			switch (char) {
				case '\uF000':
					switchMenu(NONE, false, false);
				case '\uF001':
					switchMenu(SHOP, false, false);
				case '\uF002':
					switchMenu(EXTRAS, false, false);
			}
		};
		add(dialogueBox);

		blackShutter = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF000000);
		blackShutter.camera = camHUD;
		FlxTween.tween(blackShutter, {y: -blackShutter.height}, 1, {
			startDelay: 0.5,
			onStart: function(_) {
				SuffState.playUISound(Paths.getSound('ui/trinkets/shutter'));
			},
			ease: shutterBounceOut,
			onComplete: function(_) {
				new FlxTimer().start(0.25, function(_) {
					dialogueBox.nextDialogue();
				});
			}});
		add(blackShutter);
	}


	function shopkeeperPlayAnim(anim:String) {
		shopkeeper.animation.play(anim, true);
	}

	var dialogueBoxXTween:FlxTween;

	function tweenDialogueBox(x:Float, width:Float, twnOnComplete:Void->Void = null) {
		if (dialogueBoxXTween != null)
			dialogueBoxXTween.cancel();
		dialogueBoxXTween = FlxTween.tween(dialogueBox, {'x': x, 'bgRect.width': width}, 0.375, {
			ease: FlxEase.quadInOut,
			// framerate: 24,
			onUpdate: function(_) {
				dialogueBox.resize(dialogueBox.bgRect.width, null);
			},
			onComplete: function(_) {
				if (twnOnComplete != null)
					twnOnComplete();
			}
		});
	}

	public function switchMenu(menu:TrinketsStateCurrentMenu, playDialogue:Bool = true, clearDialogue:Bool = true) {
		currentMenu = menu;
		if (menu != TALK) {
			cameraPos.y = FlxG.height / 2;
			FlxTween.cancelTweensOf(FlxG.camera, ['zoom']);
			FlxTween.tween(FlxG.camera, {zoom: FlxG.camera.initialZoom}, 0.75, {
				ease: FlxEase.quintOut
			});
		}
		switch (currentMenu) {
			case NONE:
				exitButton.visible = true;
				shopMenu.hidden = extrasMenu.hidden = false;
				cameraPos.x = FlxG.width / 2;
				if (shopMenu.enabled) {
					shopMenu.enabled = false;
					FlxTween.cancelTweensOf(coinCounter);
					FlxTween.tween(coinCounter, {x: FlxG.width}, 0.375, {
						ease: FlxEase.quadInOut
					});
				}
				if (extrasMenu.enabled)
					extrasMenu.enabled = false;
				if (talkMenu.enabled)
					talkMenu.enabled = false;
				if (clearDialogue)
					dialogueBox.setQueue([], true);
				tweenDialogueBox(40 + ScreenSafeZone.X, FlxG.width - 80 - ScreenSafeZone.X * 2);
			case SHOP:
				exitButton.visible = false;
				extrasMenu.hidden = true;
				cameraPos.x = (FlxG.width - shopMenu.bg.width) / 2;
				if (!shopMenu.enabled) {
					shopMenu.enabled = true;
					SuffState.playUISound(Paths.getSound('ui/trinkets/menuOpen'));
					FlxTween.cancelTweensOf(coinCounter);
					FlxTween.tween(coinCounter, {x: FlxG.width - coinCounter.width - 20 - 16 - ScreenSafeZone.X}, 0.5, {
						ease: FlxEase.quadInOut
					});
				}
				if (extrasMenu.enabled)
					extrasMenu.enabled = false;
				if (talkMenu.enabled)
					talkMenu.enabled = false;
				tweenDialogueBox(shopMenu.bg.width + 20 + ScreenSafeZone.X, FlxG.width - (shopMenu.bg.width + 20) - 40 - ScreenSafeZone.X * 2, function() {
					if (playDialogue) {
						if (Achievements.isLocked('allTrinketPurchases')) {
							dialogueBox.setQueue(Language.getPhraseFromRandom('trinketsMenu.dialogue.shopOpen'), true);
						} else {
							dialogueBox.setQueue(Language.getPhraseFromRandom('trinketsMenu.dialogue.shopOpenPurchasedAll'), true);
						}
					}
				});
			case EXTRAS:
				exitButton.visible = false;
				shopMenu.hidden = true;
				cameraPos.x = (FlxG.width + (FlxG.width - extrasMenu.bg.width)) / 2;
				if (shopMenu.enabled)
					shopMenu.enabled = false;
				if (!extrasMenu.enabled) {
					extrasMenu.enabled = true;
					SuffState.playUISound(Paths.getSound('ui/trinkets/menuOpen'));
				}
				if (talkMenu.enabled)
					talkMenu.enabled = false;
				tweenDialogueBox(40 + ScreenSafeZone.X, FlxG.width - (extrasMenu.bg.width + 20) - 40 - ScreenSafeZone.X * 2, function() {
					if (playDialogue) {
						dialogueBox.setQueue(Language.getPhraseFromRandom('trinketsMenu.dialogue.extrasOpen'), true);
					}
				});
			case TALK:
				exitButton.visible = true;
				if (shopMenu.enabled) {
					shopMenu.enabled = false;
					FlxTween.cancelTweensOf(coinCounter);
					FlxTween.tween(coinCounter, {x: FlxG.width}, 0.375, {
						ease: FlxEase.quadInOut
					});
				}
				if (extrasMenu.enabled)
					extrasMenu.enabled = false;
				if (!talkMenu.enabled)
					talkMenu.enabled = true;
				shopMenu.hidden = extrasMenu.hidden = true;
				final zoom = 1.25;
				cameraPos.x = FlxG.width / 2 + FlxG.width / 4 / zoom;
				cameraPos.y = FlxG.height / 2 + FlxG.height / 8;
				tweenDialogueBox(40 + ScreenSafeZone.X, FlxG.width - (extrasMenu.bg.width + 20) - 40 - ScreenSafeZone.X * 2);
				FlxTween.cancelTweensOf(FlxG.camera, ['zoom']);
				FlxTween.tween(FlxG.camera, {zoom: zoom}, 0.75, {
					ease: FlxEase.quintOut,
					onComplete: function(_) dialogueBox.setQueue(Language.getPhraseFromRandom('trinketsMenu.dialogue.talkOpen'), true)
				});
		}
	}

	function exitMenu() {
		if (!allowInput)
			return;
		allowInput = false;
		dialogueBox.setQueue(Language.getPhraseFromRandom('trinketsMenu.dialogue.close'), true);
		dialogueBox.canSkip = false;
		dialogueBox.onNext = function() {
			FlxTween.cancelTweensOf(blackShutter);
			FlxTween.tween(blackShutter, {y: 0}, 1, {
				startDelay: 0.5,
				onStart: function(_) {
					SuffState.playMusic('null');
					if (FlxG.sound.music != null)
						FlxG.sound.music.stop();
					SuffState.playUISound(Paths.getSound('ui/trinkets/shutter'));
				},
				ease: shutterBounceOut,
				onComplete: function(_) {
					new FlxTimer().start(0.5, function(_) {
						hasOpened = false;
						SuffState.playMusic('mainMenu');
						SuffState.switchState(new MainMenuState());
					});
				}
			});
		}
	}

	var cameraPos:FlxPoint = new FlxPoint(FlxG.width / 2, FlxG.height / 2);
	var cameraPosOffset:FlxPoint = new FlxPoint(0, 0);
	var cameraPosLerped:FlxObject = new FlxObject(FlxG.width / 2, FlxG.height / 2);

	public override function update(elapsed:Float) {
		super.update(elapsed);

		shopkeeper.offset.x = Math.sin(this.elapsedTime) * 4;
		shopkeeper.offset.y = Math.pow(Math.sin(this.elapsedTime), 2) * -8;

		talkHitbox.disabled = !allowInput || currentMenu != NONE;

		for (coin in coinParticles) {
			if (coin.y >= FlxG.height) {
				coin.kill();
			}
		}

		#if FLX_ACCELEROMETER
		if (FlxG.accelerometer.isSupported) {
			cameraPosOffset.x = FlxG.accelerometer.x * 64 / FlxG.camera.zoom;
			cameraPosOffset.y = FlxG.accelerometer.y * 32 / FlxG.camera.zoom;
		} else #end {
			cameraPosOffset.x = (FlxG.mouse.getViewPosition().x - FlxG.width / 2) / 32 / FlxG.camera.zoom;
			cameraPosOffset.y = (FlxG.mouse.getViewPosition().y - FlxG.height / 2) / 16 / FlxG.camera.zoom;
		}

		cameraPosLerped.x = CommonUtil.decayLerp(cameraPosLerped.x, cameraPos.x + cameraPosOffset.x, elapsed, 6);
		cameraPosLerped.y = CommonUtil.decayLerp(cameraPosLerped.y, cameraPos.y + cameraPosOffset.y, elapsed, 6);

		if (!allowInput) return;
		if (Controls.justPressed('exit')) {
			if (currentMenu == NONE)
				exitMenu();
			else
				switchMenu(NONE);
		}
		if (Controls.justPressed('left')) {
			if (currentMenu == NONE)
				switchMenu(EXTRAS);
			else
				switchMenu(NONE);
		} else if (Controls.justPressed('right')) {
			if (currentMenu == NONE)
				switchMenu(SHOP);
			else
				switchMenu(NONE);
		} else if (Controls.justPressed('up')) {
			if (currentMenu == NONE)
				switchMenu(TALK);
		} else if (Controls.justPressed('down')) {
			if (currentMenu == TALK)
				switchMenu(NONE);
		}
	}

	public static function shutterBounceOut(t:Float):Float {
		if (t <= 0) return 0;
		if (t >= 1) return 1;
		if (t < 0.5) {
			final p:Float = t / 0.5;
			return p * p;
		}
		final p:Float = (t - 0.5) / (1 - 0.5);
		final rebound:Float = 4 * 0.25 * p * (1 - p);
		return 1 - rebound;
	}
}

class ShopMenu extends FlxSpriteContainer {
	public var bg:FlxSprite;
	var fg:FlxSprite;
	var fgTrinketName:FlxText;
	var fgTrinketDescription:FlxText;
	var costTag:FlxSprite;
	var costText:FlxText;
	var purchaseButton:SuffButton;
	var scrollBar:SuffScrollBar;
	var scrollableItems:FlxSpriteGroup;

	var currentTrinketId:String = '';
	var currentTrinketData:TrinketData = null;
	var trinketIdToTrinketItem:Map<String, Trinket> = [];

	var navButton:MenuNavigationButton;

	public var enabled(default, set):Bool = false;
	function set_enabled(value:Bool):Bool {
		if (value) {
			currentTrinketId = '';
			currentTrinketData = null;
			updateTrinketInteractivity();
			reloadDisplays();
			scrollBar.disabled = false;
		} else {
			scrollableItems.forEachOfType(Trinket, function(otherTrinket:Trinket) {
				otherTrinket.disabled = true;
				otherTrinket.selected = false;
			});
			scrollBar.disabled = true;
		}
		navButton.enabled = value;
		FlxTween.cancelTweensOf(this, ['x']);
		FlxTween.tween(this, {x: value ? 0 + ScreenSafeZone.X : -650 + ScreenSafeZone.X}, 0.625,{ease: value ? TrinketsState.shutterBounceOut : FlxEase.quadInOut});
		return this.enabled = value;
	}

	public var hidden(default, set):Bool = false;
	function set_hidden(value:Bool):Bool {
		navButton.disabled = value;
		FlxTween.cancelTweensOf(navButton, ['alpha']);
		FlxTween.tween(navButton, {alpha: value ? 0 : 1}, 0.5);
		return this.hidden = value;
	}

	var priceTween:FlxTween;
	function reloadDisplays() {
		if (currentTrinketId == '') {
			fgTrinketName.text = Language.getPhrase('trinketsMenu.shopMenu.title');
			fgTrinketDescription.text = Language.getPhrase('trinketsMenu.shopMenu.description');
		} else {
			fgTrinketName.text = Language.getPhrase('trinket.' + currentTrinketId + '.name');
			fgTrinketDescription.text = Trinkets.progress.get(currentTrinketId) ? Language.getPhrase('trinket.' + currentTrinketId + '.description') : '?????';
		}
		if (currentTrinketId == '' || Trinkets.progress.get(currentTrinketId)) {
			costTag.visible = costText.visible = purchaseButton.visible = false;
			return;
		}
		costTag.visible = costText.visible = purchaseButton.visible = true;
		purchaseButton.visible = TrinketsState.instance.allowInput;
		purchaseButton.disabled = Trinkets.coins < currentTrinketData.price;
		if (priceTween != null) priceTween.cancel();
		costText.color = Trinkets.coins >= currentTrinketData.price ? 0xC08000 : 0x800000;
		priceTween = FlxTween.num(0, currentTrinketData.price, 0.25, function(f:Float) {
			costText.text = '${Std.int(f)}';
		});
	}

	public function new() {
		super(-650 + ScreenSafeZone.X, 0);

		bg = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/sideMenuBg'));

		scrollableItems = new FlxSpriteGroup();
		for (i in 0...Math.ceil(Trinkets.IDs.length / 4)) {
			var tray:FlxSprite = new FlxSprite(0, 150 + 180 * i).loadGraphic(Paths.getImage('ui/menus/trinkets/shop/shelf'));
			scrollableItems.add(tray);
		}
		for (index => id in Trinkets.IDs) {
			var trinket:Trinket = new Trinket(id, 0 + Trinket.trinketSize * (index % 4), 50 + 180 * Std.int(index / 4));
			trinket.purchased = Trinkets.progress.get(id);
			trinket.onClick = function() {
				scrollableItems.forEachOfType(Trinket, function(otherTrinket:Trinket) {
					otherTrinket.selected = false;
				});
				trinket.selected = true;
				currentTrinketId = id;
				currentTrinketData = Trinkets.list.get(id);
				if (TrinketsState.instance.allowInput && !Trinkets.progress.get(id))
					TrinketsState.instance.dialogueBox.setQueue(Language.getPhrase('trinket.' + id + '.dialogue'), true);
				reloadDisplays();
			}
			trinketIdToTrinketItem.set(id, trinket);
			scrollableItems.add(trinket);
		}

		fg = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/sideMenuFg'));
		fg.y = bg.height - fg.height;

		fgTrinketName = new FlxText(16, fg.y + 32, fg.width - 64, '', 32);
		fgTrinketDescription = new FlxText(16, fgTrinketName.y + fgTrinketName.height, fg.width - 64, '', 32);
		fgTrinketDescription.color = 0xC08000;
		fgTrinketDescription.font = Paths.getFont('small');

		costTag = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/shop/priceTag'));
		costTag.setPosition(16, fg.y + fg.height - costTag.height - 16);

		costText = new FlxText(costTag.x + costTag.height, costTag.y, costTag.width - costTag.height, '---', 48);
		costText.y = Std.int(costTag.y + (costTag.height - costText.height) / 2);
		costText.font = Paths.getFont('default', false);
		costText.alignment = CENTER;

		purchaseButton = new SuffButton(0, 0, Language.getPhrase('trinketsMenu.shopMenu.purchase'), costTag.width, costTag.height);
		purchaseButton.setPosition(fg.x + fg.width - purchaseButton.width - 16, fg.y + fg.height - purchaseButton.height - 16);
		purchaseButton.btnBGColorHovered = 0xFF70503E;
		purchaseButton.btnBGColor = purchaseButton.btnBGColorClicked = purchaseButton.btnTextColorDisabled = 0xFF4C3B31;
		purchaseButton.btnOutlineColor = purchaseButton.btnBGColorDisabled = purchaseButton.btnOutlineColorDisabled = 0xFF21130D;
		purchaseButton.btnOutlineColorHovered = purchaseButton.btnOutlineColorClicked = 0xFFFFFFFF;
		purchaseButton.btnTextColor = purchaseButton.btnTextColorHovered = purchaseButton.btnTextColorClicked = 0xFFC08000;
		purchaseButton.onClick = function() {
			Trinkets.purchaseTrinket(currentTrinketId);
			trinketIdToTrinketItem.get(currentTrinketId).purchased = true;
			SuffState.playUISound(Paths.getSound('ui/trinkets/purchase'));
			TrinketsState.instance.coinCounter.tweenValue(Trinkets.coins, 2, {ease: FlxEase.expoOut}, function(f:Int) {
				TrinketsState.instance.coinCounter.x = FlxG.width - TrinketsState.instance.coinCounter.width - 20 - 16 - ScreenSafeZone.X;
				var coin:Coin = TrinketsState.instance.coinParticles.recycle(Coin, () -> new Coin(TrinketsState.instance.coinCounter.x, TrinketsState.instance.coinCounter.y));
				coin.reset(TrinketsState.instance.coinCounter.x, TrinketsState.instance.coinCounter.y);
				coin.color = 0xFFC0C0C0;
				coin.scale.set(0.75, 0.75);
				coin.scrollFactor.set();
				coin.velocity.x = FlxG.random.float(-128, 128);
				coin.velocity.y = FlxG.random.float(-512, 0);
				coin.angle = FlxG.random.float(-180, 180);
				coin.angularVelocity = FlxG.random.float(-90, 90);
				coin.acceleration.y = FlxG.height * 4;
				// TrinketsState.instance.coinParticles.add(coin);
			});
			TrinketsState.instance.dialogueBox.setQueue(Language.getPhraseFromRandom('trinketsMenu.dialogue.shopPurchase'), true);
			reloadDisplays();
		}

		reloadDisplays();

		scrollBar = new SuffScrollBar(bg.width - 25 - 25, 0, function(scroll:Float) {
			scrollableItems.y = FlxMath.lerp(0, fg.y - scrollableItems.height - 75, scroll);
			updateTrinketInteractivity();
		}, 24, fg.y, [-24, FlxG.width]);

		navButton = new MenuNavigationButton(bg.x + bg.width - 16, 150 + ScreenSafeZone.Y, Language.getPhrase('trinketsMenu.shopMenu.label'));
		navButton.onClick = function() {
			if (!TrinketsState.instance.allowInput)
				return;
			if (!enabled) {
				TrinketsState.instance.switchMenu(SHOP);
			} else {
				TrinketsState.instance.switchMenu(NONE);
			}
		}

		add(bg);
		add(scrollableItems);
		add(scrollBar);
		add(fg);
		add(fgTrinketName);
		add(fgTrinketDescription);
		add(costTag);
		add(costText);
		add(purchaseButton);
		add(navButton);
	}

	function updateTrinketInteractivity() {
		scrollableItems.forEachOfType(Trinket, function(trinket:Trinket) { // Ensure offscreen trinkets are unclickable
			trinket.disabled = (trinket.y < trinket.height * -0.75 || trinket.y > fg.y - trinket.height * 0.25);
		});
	}
}

class ExtrasMenu extends FlxSpriteGroup {
	public var bg:FlxSprite;

	var galleryButton:SuffButton;
	var jukeboxButton:SuffButton;

	var navButton:MenuNavigationButton;

	public var enabled(default, set):Bool = false;
	function set_enabled(value:Bool):Bool {
		navButton.enabled = value;
		FlxTween.cancelTweensOf(this, ['x']);
		FlxTween.tween(this, {x: value ? FlxG.width - bg.width - ScreenSafeZone.X : FlxG.width - 20 - ScreenSafeZone.X}, 0.625,{ease: value ? TrinketsState.shutterBounceOut : FlxEase.quadInOut});
		return enabled = value;
	}

	public var hidden(default, set):Bool = false;
	function set_hidden(value:Bool):Bool {
		navButton.disabled = value;
		FlxTween.cancelTweensOf(navButton, ['alpha']);
		FlxTween.tween(navButton, {alpha: value ? 0 : 1}, 0.5);
		return this.hidden = value;
	}

	public function new() {
		super(FlxG.width - 20 - ScreenSafeZone.X, 0);

		bg = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/sideMenuBg'));
		bg.flipX = true;

		navButton = new MenuNavigationButton(0, 150 + ScreenSafeZone.Y, Language.getPhrase('trinketsMenu.extrasMenu.label'), true);
		navButton.x = bg.x - navButton.width + 16;
		navButton.onClick = function() {
			if (!TrinketsState.instance.allowInput)
				return;
			if (!enabled) {
				TrinketsState.instance.switchMenu(EXTRAS);
			} else {
				TrinketsState.instance.switchMenu(NONE);
			}
		}

		add(bg);
		add(navButton);

		galleryButton = new SuffButton(0, 0, Paths.getImage('ui/menus/trinkets/extras/gallery'), 260, 230, false);
		galleryButton.x = bg.width * 0.3 - galleryButton.width / 2;
		galleryButton.y = 60;
		galleryButton.onClick = function() {
			goToExtrasState();
		}
		var nameTag:FlxSprite = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/extras/nameTag'));
		nameTag.x = galleryButton.x + (galleryButton.width - nameTag.width) / 2;
		nameTag.y = galleryButton.y + galleryButton.height + 10;
		var nameLabel:FlxText = new FlxText(0, 0, nameTag.width, Language.getPhrase('trinketsMenu.extrasMenu.gallery'), 32);
		nameLabel.x = nameTag.x;
		nameLabel.y = nameTag.y + (nameTag.height - nameLabel.height) / 2;
		nameLabel.color = 0xFFCC9F66;
		nameLabel.alignment = CENTER;
		add(nameTag);
		add(nameLabel);
		add(galleryButton);

		jukeboxButton = new SuffButton(0, 0, Paths.getImage('ui/menus/trinkets/extras/jukebox'), 260, 230, false);
		jukeboxButton.x = bg.width * 0.7 - jukeboxButton.width / 2;
		jukeboxButton.onClick = function() {
			goToExtrasState('jukebox');
		}
		var nameTag:FlxSprite = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/extras/nameTag'));
		nameTag.x = jukeboxButton.x + (jukeboxButton.width - nameTag.width) / 2;
		nameTag.y = bg.height - nameTag.height - 60;
		jukeboxButton.y = nameTag.y - jukeboxButton.height - 10;
		var nameLabel:FlxText = new FlxText(0, 0, nameTag.width, Language.getPhrase('trinketsMenu.extrasMenu.jukebox'), 32);
		nameLabel.x = nameTag.x;
		nameLabel.y = nameTag.y + (nameTag.height - nameLabel.height) / 2;
		nameLabel.color = 0xFFCC9F66;
		nameLabel.alignment = CENTER;
		add(nameTag);
		add(nameLabel);
		add(jukeboxButton);
	}

	function goToExtrasState(state:String = 'gallery') {
		TrinketsState.instance.allowInput = false;
		FlxTween.tween(FlxG.camera, {zoom: 2}, 0.75, {ease: FlxEase.quintOut});
		FlxG.camera.fade(0xFF000000, 0.25, function() {
			SuffState.switchState(state == 'gallery' ? new GalleryMainMenuState() : new JukeboxState(), true);
		});
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);
		galleryButton.disabled = jukeboxButton.disabled = !TrinketsState.instance.allowInput;
	}
}

class TalkMenu extends FlxSpriteGroup {
	var bg:FlxSprite;
	var questionButtons:FlxTypedSpriteGroup<SuffTextButton> = new FlxTypedSpriteGroup<SuffTextButton>();
	var leftButton:SuffButton;
	var pageFooterTxt:FlxText;
	var rightButton:SuffButton;

	static final questions:Array<String> = [
		'whoAreYou',
		'whereAreWe',
		'offers',
		'favoriteItem',
		'maxPressure',
		'shopAge',
		'knowWhoIAm',
		'whatYouBuying',
		'tipsAndTricks',
		'whoIsAjuniga',
		'berryJuice',
		'inflateYourself',
		'source',
		'discounts'
	];
	static final questionsPerPage:Int = 9;
	static final buttonHoverSound:String = 'ui/extras/gallery/envelopeHover';
	static final buttonClickSound:String = 'ui/extras/gallery/envelopeClick';

	var curPage:Int = 0;
	var maxPage:Int = 0;

	public var enabled(default, set):Bool = false;

	function set_enabled(value:Bool):Bool {
		if (value)
			curPage = 0;
		FlxTween.cancelTweensOf(this);
		FlxTween.tween(this, {y: value ? 40 : -bg.height}, 0.75, {
			ease: FlxEase.quadInOut
		});
		return enabled = value;
	}

	public function new() {
		super();

		bg = new FlxSprite().loadGraphic(Paths.getImage('ui/menus/trinkets/talk/bg'));

		maxPage = Math.ceil(questions.length / questionsPerPage) - 1;

		leftButton = new SuffButton(60, 0, Paths.getImage('ui/menus/trinkets/talk/arrow'), 35, 70, false);
		leftButton.hoverSound = buttonHoverSound;
		leftButton.clickSound = buttonClickSound;
		leftButton.y = bg.height - leftButton.height - 60;
		leftButton.onClick = function() {
			curPage = Std.int(Math.max(0, curPage - 1));
			loadPage();
		}

		pageFooterTxt = new FlxText(0, 0, bg.width, '', 32);
		pageFooterTxt.color = 0xFF2D1E10;
		pageFooterTxt.alignment = CENTER;
		pageFooterTxt.y = leftButton.y + (leftButton.height - pageFooterTxt.height) / 2;

		rightButton = new SuffButton(60, 0, Paths.getImage('ui/menus/trinkets/talk/arrow'), 35, 70, false);
		rightButton.hoverSound = buttonHoverSound;
		rightButton.clickSound = buttonClickSound;
		rightButton.flipX = true;
		rightButton.x = bg.width - rightButton.width - 60;
		rightButton.y = bg.height - rightButton.height - 60;
		rightButton.onClick = function() {
			curPage = Std.int(Math.min(maxPage, curPage + 1));
			loadPage();
		}

		loadPage();

		add(bg);
		add(questionButtons);
		add(leftButton);
		add(pageFooterTxt);
		add(rightButton);

		this.x = FlxG.width - bg.width - 40 - ScreenSafeZone.X;
		this.y = -bg.height;
	}


	function loadPage() {
		for (question in questionButtons) {
			question.kill();
			question.destroy();
		}
		questionButtons.clear();
		for (i in 0...questionsPerPage) {
			var question:Null<String> = questions[curPage * questionsPerPage + i];
			if (question == null)
				continue;
			var button:SuffTextButton = new SuffTextButton(60, 60 + 48 * i, Language.getPhrase('trinketsMenu.talk.question.format', [Language.getPhrase('trinketsMenu.talk.question.' + question)]), 32);
			button.btnTextColor = 0xFF2D1E10;
			button.btnTextColorDisabled = 0xFF4C3C32;
			button.hoverSound = buttonHoverSound;
			button.clickSound = buttonClickSound;
			button.onClick = function() {
				var queue:Array<String> = Language.getPhraseArray('trinketsMenu.dialogue.talk.' + question).copy();
				if (queue.length >= 4 && Trinkets.shopkeeperAskedQuestions.contains(question))
					queue.unshift(Language.getPhraseFromRandom('trinketsMenu.dialogue.talkRepeated'));
				Trinkets.shopkeeperAskedQuestions.push(question);
				FlxG.save.data.shopkeeperAskedQuestions = Trinkets.shopkeeperAskedQuestions;
				FlxG.save.flush();
				TrinketsState.instance.allowInput = false;
				TrinketsState.instance.dialogueBox.setQueue(queue);
			}
			questionButtons.add(button);
		}
		// Update footer text. Index starts at 0. +1 for normal 1-based indexing.
		pageFooterTxt.text = Language.getPhrase('trinketsMenu.talk.pageFooter', [curPage + 1, maxPage + 1]);
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);

		// Not really an optimized solution but whatever
		// We disable instead of guard clause to stop playing the hover noises.
		leftButton.disabled = rightButton.disabled = !TrinketsState.instance.allowInput;
		for (question in questionButtons) {
			if (question == null || !question.exists || !question.alive)
				continue;
			question.disabled = !TrinketsState.instance.allowInput;
		}
	}
}

class MenuNavigationButton extends SuffButton {
	var bg:FlxSprite;
	var text:FlxText;

	public var enabled(default, set):Bool = false;

	function set_enabled(value:Bool):Bool {
		bg.animation.play(value ? 'open' : 'closed');
		return this.enabled = value;
	}

	public function new(x:Float, y:Float, label:String = 'unnamed label lol', ?flipX:Bool = false) {
		super(x, y, '', 240, 80, false);

		var bgGraphic = Paths.getImage('ui/menus/trinkets/sideMenuButton');
		bg = new FlxSprite().loadGraphic(bgGraphic, true, bgGraphic.width, Std.int(bgGraphic.height / 2));
		bg.flipX = flipX;
		bg.animation.add('closed', [0]);
		bg.animation.add('open', [1]);
		bg.animation.play('closed');

		text = new FlxText(16, 0, label, 48);
		if (text.width > 170) {
			text.scale.set(170 / text.width, 1);
			text.updateHitbox();
		} else {
			if (flipX)
				text.x = 52;
			else
				text.x = 16 + 170 - text.width;
		}
		text.y = Std.int((bg.height - text.height) / 2);


		add(bg);
		add(text);
	}
}