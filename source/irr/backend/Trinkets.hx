package irr.backend;

import irr.backend.typedefs.TrinketData;
import flixel.FlxG;

class Trinkets {
	public static var IDs:Array<String> = [];
	public static var list:Map<String, TrinketData> = [];
	public static var progress:Map<String, Bool> = [];

	public static var currency:Int = 0;

	public function new() {}

	static function initTrinket(id:String, data:TrinketData) {
		IDs.push(id);
		var leData:TrinketData = data;
		leData.id = id;
		list.set(id, leData);
		progress.set(id, false);

		trace('Initialized trinket: $id');
	}

	public static function purchaseTrinket(id:String) {
		var trinketPrice:Int = list.get(id).price;
		if (currency < trinketPrice) {
			trace('Cannot buy trinket $id. Not enough currency');
			return;
		}
		currency -= trinketPrice;
		progress.set(id, true);
	}

	public static function initialize() {
		IDs = [];
		list = [];

		if (FlxG.save.data == null || FlxG.save.data.currency == null)
			FlxG.save.data.currency = 0;
		currency = FlxG.save.data.currency;

		initTrinket('contractSynda', {
			price: 60,
			type: CHARACTER
		});
		initTrinket('contractJacob', {
			price: 60,
			type: CHARACTER
		});
		initTrinket('contractDrey', {
			price: 70,
			type: CHARACTER
		});
		initTrinket('contractLephore', {
			price: 70,
			type: CHARACTER
		});
		initTrinket('contractBun', {
			price: 80,
			type: CHARACTER
		});
		initTrinket('permitBeach', {
			price: 30,
			type: STAGE
		});
		initTrinket('permitLab', {
			price: 40,
			type: STAGE
		});
		initTrinket('permitStripclub', {
			price: 30,
			type: STAGE
		});
		initTrinket('canisterWater', {
			price: 30,
			type: STAGE
		});
		initTrinket('canisterSoda', {
			price: 30,
			type: STAGE
		});
		initTrinket('canisterSlime', {
			price: 40,
			type: STAGE
		});
		initTrinket('canisterBerry', {
			price: 40,
			type: STAGE
		});
		initTrinket('artifactStageSpecificMusic', {
			price: 40,
			type: STAGE
		});
		initTrinket('artifactRubbing', {
			price: 70,
			type: STAGE
		});
		initTrinket('artifactPlayerCountSlider', {
			price: 60,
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
