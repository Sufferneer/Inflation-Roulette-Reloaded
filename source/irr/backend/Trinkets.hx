package irr.backend;

import irr.backend.typedefs.TrinketData;
import flixel.FlxG;

class Trinkets {
	public static var IDs:Array<String> = [];
	public static var list:Map<String, TrinketData> = [];
	public static var progress:Map<String, Bool> = [];

	public static var coins(default, set):Int = 0;
	public static var unlockedTrinketsMenu(default, set):Bool = false;

	static function set_unlockedTrinketsMenu(value:Bool):Bool {
		FlxG.save.data.unlockedTrinketsMenu = value;
		FlxG.save.flush();
		return unlockedTrinketsMenu = value;
	}

	public static var visitedTrinketsMenu(default, set):Bool = false;

	static function set_visitedTrinketsMenu(value:Bool):Bool {
		FlxG.save.data.visitedTrinketsMenu = value;
		FlxG.save.flush();
		return visitedTrinketsMenu = value;
	}

	public static var shopkeeperAskedQuestions(default, set):Array<String> = [];

	static function set_shopkeeperAskedQuestions(value:Array<String>):Array<String> {
		FlxG.save.data.shopkeeperAskedQuestions = value;
		FlxG.save.flush();
		return shopkeeperAskedQuestions = value;
	}

	public function new() {}

	static function initTrinket(id:String, data:TrinketData) {
		IDs.push(id);
		var leData:TrinketData = data;
		leData.id = id;
		list.set(id, leData);
		progress.set(id, false);

		trace('Initialized trinket: $id');
	}

	static function set_coins(value:Int):Int {
		FlxG.save.data.coins = value;
		FlxG.save.flush();
		return coins = value;
	}

	public static function purchaseTrinket(id:String) {
		var trinketPrice:Int = list.get(id).price;
		if (coins < trinketPrice) {
			trace('Cannot buy trinket $id. Not enough coins');
			return;
		}
		coins -= trinketPrice;
		progress.set(id, true);
		FlxG.save.data.trinkets = progress;
		Achievements.advanceProgress('allTrinketPurchases', [id]);
		Gameplay.validateTrinkets();
		FlxG.save.flush();
	}

	public static function initialize() {
		IDs = [];
		list = [];

		if (FlxG.save.data?.coins == null)
			FlxG.save.data.coins = 0;
		coins = FlxG.save.data.coins;
		if (FlxG.save.data?.unlockedTrinketsMenu == null)
			FlxG.save.data.unlockedTrinketsMenu = false;
		unlockedTrinketsMenu = FlxG.save.data.unlockedTrinketsMenu;
		if (FlxG.save.data?.visitedTrinketsMenu == null)
			FlxG.save.data.visitedTrinketsMenu = false;
		visitedTrinketsMenu = FlxG.save.data.visitedTrinketsMenu;
		if (FlxG.save.data?.shopkeeperAskedQuestions == null)
			FlxG.save.data.shopkeeperAskedQuestions = [];
		shopkeeperAskedQuestions = FlxG.save.data.shopkeeperAskedQuestions;

		initTrinket('contractSynda', {
			price: 60,
			type: CHARACTER
		});
		initTrinket('contractJacob', {
			price: 70,
			type: CHARACTER
		});
		initTrinket('contractDrey', {
			price: 80,
			type: CHARACTER
		});
		initTrinket('contractLephore', {
			price: 90,
			type: CHARACTER
		});
		initTrinket('contractBun', {
			price: 100,
			type: CHARACTER
		});
		initTrinket('permitBeach', {
			price: 30,
			type: STAGE
		});
		initTrinket('permitLab', {
			price: 50,
			type: STAGE
		});
		initTrinket('permitStripclub', {
			price: 40,
			type: STAGE
		});
		initTrinket('canisterWater', {
			price: 30,
			type: STAGE
		});
		initTrinket('canisterSoda', {
			price: 40,
			type: STAGE
		});
		initTrinket('canisterSlime', {
			price: 60,
			type: STAGE
		});
		initTrinket('canisterBerry', {
			price: 50,
			type: STAGE
		});
		initTrinket('artifactStageMusic', {
			price: 60,
			type: STAGE
		});
		initTrinket('artifactRubbing', {
			price: 90,
			type: STAGE
		});
		initTrinket('artifactPlayerCountSlider', {
			price: 70,
			type: STAGE
		});
		initTrinket('artifactStageRules', {
			price: 40,
			type: STAGE
		});

		if (FlxG.save.data == null || FlxG.save.data.trinkets == null) {
			FlxG.save.data.trinkets = progress;
		} else {
			for (id in IDs) {
				if (FlxG.save.data.trinkets.exists(id)) {
					progress.set(id, FlxG.save.data.trinkets.get(id));
				}
			}
		}
		FlxG.save.flush();
	}
}
