package irr.backend;

import irr.backend.Gamemode;
import tjson.TJSON;
import irr.backend.typedefs.CharacterCosmeticData;
import flixel.FlxG;
import sys.FileSystem;
import irr.backend.enums.EarningMode;

using StringTools;

class Gameplay {
	public static var globalCharacterList:Array<String> = [];
	public static var unlockedCharacterList:Array<String> = [];
	public static var currentCharacterList:Array<String> = ['goober', 'goober', 'goober', 'goober'];

	public static var cpuControlled:Array<Bool> = [false, true, true, true];
	public static var cpuLevel:Array<Int> = [2, 2, 2, 2];

	public static var globalStageList:Array<String> = ['reloaded'];
	public static var unlockedStageList:Array<String> = ['reloaded'];
	public static var currentStage:String = 'reloaded';

	public static var defaultGamemode:Gamemode;
	public static var currentGamemode:Gamemode;

	// public static var defaultStageRules:StageRules;
	public static var currentStageRules:StageRules;

	public static var globalFillerList:Array<String> = ['air'];
	public static var unlockedFillerList:Array<String> = ['air'];
	public static var currentFiller:Filler;

	public function new() {
		// ass
	}

	public static function filterCharacterList() {
		for (char in unlockedCharacterList) {
			if (!Paths.fileExists(Paths.getPath('data/characters/$char/stats.json'), TEXT) && !FileSystem.exists(Paths.getAddonsPath('data/characters/$char/stats.json'))) {
				// If the character is not in the base game or any addons, remove it from the list
				trace('Character $char is missing stats.json, removing from list');
				unlockedCharacterList.remove(char);
			}
		}
	}

	public static function initialize() {
		globalCharacterList = Paths.readFolderDirectories('data/characters', 'data/characters/characterList.txt', 'stats.json');
		filterCharacterList();
		trace('Loaded characters: ' + globalCharacterList);
		setPlayerCount(4);

		defaultGamemode = new Gamemode('reloaded');
		currentGamemode = new Gamemode('reloaded');

		currentFiller = new Filler('air');
		globalFillerList = Paths.readDirectories('data/fillers', 'data/fillers/fillerList.txt', 'json');
		trace('Loaded fillers: ' + globalFillerList);

		currentStage = 'reloaded';
		globalStageList = Paths.readDirectories('data/stages', 'data/stages/stageList.txt', 'json');
		trace('Loaded stages: ' + globalStageList);

		validateTrinkets();
	}

	public static function validateTrinkets() {
		unlockedCharacterList = globalCharacterList.copy();
		unlockedFillerList = globalFillerList.copy();
		unlockedStageList = globalStageList.copy();
		for (trinketID in Trinkets.IDs) {
			if (Trinkets.progress.get(trinketID))
				continue;
			trace('Trinket $trinketID not purchased yet.');
			if (trinketID.startsWith('contract')) {
				var itemID = trinketID.replace('contract', '').toLowerCase();
				unlockedCharacterList.remove(itemID);
				trace('Removing $itemID from character list.');
			} else if (trinketID.startsWith('canister')) {
				var itemID = trinketID.replace('canister', '').toLowerCase();
				unlockedFillerList.remove(itemID);
				trace('Removing $itemID from filler list.');
			} else if (trinketID.startsWith('permit')) {
				var itemID = trinketID.replace('permit', '').toLowerCase();
				unlockedStageList.remove(itemID);
				trace('Removing $itemID from stage list.');
			}
		}
	}

	public static function precacheSprites() {
		for (i in unlockedCharacterList) {
			precacheSpriteSheets(i);
		}
		precacheResultsAssets();
	}

	public static function precacheResultsAssets() {
		Paths.getMusic('resultsStart');
		Paths.getMusic('resultsLoop');
		for (i in unlockedCharacterList) {
			Paths.getSparrowAtlas('ui/menus/results/characters/$i');
		}
	}

	public static function precacheSpriteSheets(char:String) {
		var rawJson:CharacterCosmeticData = cast TJSON.parse(Paths.getTextFromFile('data/characters/$char/cosmetic.json'));
		for (i in rawJson.spriteSheets) {
			var sheet = 'game/characters/$char/$i';
			Paths.getSparrowAtlas(sheet);
			trace('Cached sprite sheet: $sheet');
		}
	}

	public static function parseRandomCharacters() {
		// Make a copy of the list excluding "random"
		var list = [for (i in unlockedCharacterList) if (!currentCharacterList.contains(i) && i != 'random') i];
		// If list is empty (full of randoms)
		if (list.length <= 0) list = unlockedCharacterList.copy();
		for (i in 0...currentCharacterList.length) {
			if (currentCharacterList[i] == 'random') {
				var picked = FlxG.random.getObject(list);
				currentCharacterList[i] = picked;
				list.remove(picked);
				if (list.length <= 0)
					list = unlockedCharacterList.copy();
			}
		}
	}

	public static function setPlayerCount(value:Int = 4) {
		currentCharacterList = [for (i in 0...value) 'goober'];
		cpuControlled = [for (i in 0...value) true];
		cpuControlled[0] = false;
		cpuLevel = [for (i in 0...value) 2];
	}

	inline public static function getHumanPlayers() {
		return [for (i in cpuControlled) if (!i) i].length;
	}

	inline public static function getCpuPlayers() {
		return cpuControlled.length - getHumanPlayers();
	}

	public static function isMultiplayer() {
		return getHumanPlayers() > 1;
	}

	public static function getCurrentEarningMode():EarningMode {
		if (isMultiplayer()) return MULTIPLAYER;
		if (getHumanPlayers() == 1) return SINGLEPLAYER;
		return AUTOPLAY;
	}
}
