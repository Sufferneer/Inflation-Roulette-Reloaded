package irr.backend;

import irr.backend.enums.AchievementTier;
import irr.backend.enums.AchievementType;
import irr.backend.typedefs.AchievementData;
import flixel.math.FlxMath;
import irr.ui.plugins.AchievementToast;
import flixel.FlxG;

class Achievements {
	public static var list:Map<String, AchievementData> = new Map<String, AchievementData>();
	public static var IDs:Array<String> = [];

	public static var progress:Map<String, Dynamic> = [];
	public static var enabled:Bool = true;

	// Haxe scrambles all me maps bruh!!!
	private static function createAchievement(id:String, data:AchievementData) {
		var importedData:AchievementData = data;
		importedData.id = id;
		IDs.push(id);
		list.set(id, importedData);

		trace('Created achievement: $id');
	}

	public static function initialize() {
		list = [];
		IDs = [];
		// Experiences
		createAchievement('firstWin', {tier: COMMON, type: BOOLEAN});
		createAchievement('pressurizeYourself', {tier: LAME, type: BOOLEAN});
		#if _ALLOW_UTILITIES
		createAchievement('exportCharacterProject', {
			tier: GOOD,
			type: BOOLEAN
		});
		#end
		createAchievement('noWinners', {tier: LAME, type: BOOLEAN});
		createAchievement('twoPlayers', {tier: COMMON, type: BOOLEAN});
		createAchievement('sixPlayers', {tier: GOOD, type: BOOLEAN});
		// Challenges
		createAchievement('doublePressurize', {tier: GOOD, type: BOOLEAN});
		createAchievement('noPressureWin', {tier: GOOD, type: BOOLEAN});

		createAchievement('fullPressureWin', {tier: COMMON, type: BOOLEAN});
		createAchievement('maximumScore', {tier: EPIC, type: BOOLEAN});
		createAchievement('minimumScore', {tier: LAME, type: BOOLEAN});
		createAchievement('winAgainstStrategicCPUs', {
			tier: GOOD,
			type: BOOLEAN
		});

		createAchievement('rarePolarizeSuccess', {
			tier: GOOD,
			type: BOOLEAN
		});
		createAchievement('eliminateByAssault', {
			tier: COMMON,
			type: BOOLEAN
		});
		createAchievement('intentionalLoseByPolarize', {
			tier: EPIC,
			type: BOOLEAN
		});
		// Milestones
		createAchievement('sabotages', {
			tier: COMMON,
			type: NUMBER,
			target: 50
		});

		createAchievement('liveShots', {
			tier: COMMON,
			type: NUMBER,
			target: 100
		});
		createAchievement('allGameModeWins', {
			tier: COMMON,
			type: LIST,
			items: ['reloaded', 'inequality', 'classic', 'charge', 'fiftyFifty'],
			itemTranslationKey: 'gamemode.%.name'
		});
		createAchievement('allCharacterWins', {
			tier: GOOD,
			type: LIST,
			items: ['goober', 'shib', 'chester', 'asimo', 'synda', 'jacob', 'drey', 'lephore', 'bun'],
			itemTranslationKey: 'character.%.name.short'
		});
		createAchievement('allFillerWins', {
			tier: COMMON,
			type: LIST,
			items: ['air', 'water', 'soda', 'slime', 'berry'],
			itemTranslationKey: 'filler.%.name'
		});
		createAchievement('allTrinketPurchases', {
			tier: GOOD,
			type: LIST,
			items: Trinkets.IDs.copy(),
			itemTranslationKey: 'trinket.%.name'
		});
		createAchievement('earn2000Coins', {
			tier: EPIC,
			type: NUMBER,
			target: 2000
		});

		createAchievement('noLife', {
			tier: LAME,
			type: BOOLEAN,
			hideFromMenu: true,
			resettable: false,
			alwaysAchievable: true
		});

		for (id => data in list) {
			switch (data.type) {
				case BOOLEAN:
					progress.set(id, [false]);
				case NUMBER:
					progress.set(id, [0]);
				case LIST:
					progress.set(id, []);
			}
		}
		if (FlxG.save.data == null || FlxG.save.data.achievements == null) {
			FlxG.save.data.achievements = progress;
			FlxG.save.flush();
		} else {
			for (id => data in list) {
				if (FlxG.save.data.achievements.exists(id)) {
					progress.set(id, FlxG.save.data.achievements.get(id));
				}
			}
		}
	}

	public static function isLocked(id:String) {
		switch (Achievements.list.get(id).type) {
			case BOOLEAN:
				return !progress.get(id)[0];
			case NUMBER:
				return progress.get(id)[0] < Achievements.list.get(id).target;
			case LIST:
				var locked:Bool = false;
				var requirements:Array<String> = progress.get(id);
				for (item in Achievements.list.get(id).items) {
					if (!requirements.contains(item))
						locked = true;
				}
				return locked;
		}
	}

	public static function advanceProgress(id:String, targetProgress:Array<Dynamic>) {
		if (!enabled && Achievements.list[id]?.alwaysAchievable != true) {
			trace('Cannot advance $id; Achievements disabled');
			return;
		}
		if (!Achievements.IDs.contains(id)) {
			trace('Achievement $id does not exist');
			return;
		}
		if (!isLocked(id)) {
			trace('Achievement $id already got. Skipping');
			return;
		}
		var prevLocked:Bool = isLocked(id);
		switch (Achievements.list[id].type) {
			case BOOLEAN:
				progress[id][0] = true;
			case NUMBER:
				progress[id][0] = Std.int(FlxMath.bound(progress[id][0] + targetProgress[0], 0, Achievements.list[id].target));
			case LIST:
				var requirements:Array<String> = progress.get(id);
				for (item in targetProgress) {
					if (!requirements.contains(item))
						requirements.push(item);
				}
		}
		trace('Achievement $id advanced');
		var curLocked:Bool = isLocked(id);
		if (!curLocked)
			trace('Achievement $id got!');
		if (prevLocked != curLocked && !curLocked && prevLocked && Achievements.list[id].silent != true) {
			AchievementToast.enqueue(id);
		}
		FlxG.save.data.achievements = progress;
		FlxG.save.flush();
	}

	public static function resetProgress(id:String) {
		switch (Achievements.list[id].type) {
			case BOOLEAN:
				progress.set(id, [false]);
			case NUMBER:
				progress.set(id, [0]);
			case LIST:
				progress.set(id, []);
		}
		FlxG.save.data.achievements = progress;
		FlxG.save.flush();
	}
}
