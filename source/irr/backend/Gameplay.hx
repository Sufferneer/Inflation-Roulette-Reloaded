package irr.backend;

import irr.backend.Gamemode;
import tjson.TJSON;
import irr.backend.typedefs.CharacterCosmeticData;
import flixel.FlxG;
import sys.FileSystem;
import irr.backend.enums.EarningMode;

class Gameplay {
	public static var globalCharacterList:Array<String> = [];
	public static var currentCharacterList:Array<String> = ['goober', 'goober', 'goober', 'goober'];

	public static var cpuControlled:Array<Bool> = [false, true, true, true];
	public static var cpuLevel:Array<Int> = [2, 2, 2, 2];

	public static var currentStage:String = 'reloaded';
	public static var globalStageList:Array<String> = ['reloaded'];

	public static var defaultGamemode:Gamemode;
	public static var currentGamemode:Gamemode;

	// public static var defaultStageRules:StageRules;
	public static var currentStageRules:StageRules;

	public static var currentFiller:Filler;
	public static var globalFillerList:Array<String> = ['air'];

	public function new() {
		// ass
	}

	public static function filterCharacterList() {
		for (char in globalCharacterList) {
			if (!Paths.fileExists(Paths.getPath('data/characters/$char/stats.json'), TEXT) && !FileSystem.exists(Paths.getAddonsPath('data/characters/$char/stats.json'))) {
				// If the character is not in the base game or any addons, remove it from the list
				trace('Character $char is missing stats.json, removing from list');
				globalCharacterList.remove(char);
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
	}

	public static function precacheSprites() {
		for (i in globalCharacterList) {
			precacheSpriteSheets(i);
		}
		precacheResultsAssets();
	}

	public static function precacheResultsAssets() {
		Paths.getMusic('resultsStart');
		Paths.getMusic('resultsLoop');
		for (i in globalCharacterList) {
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
		var list = [for (i in globalCharacterList) if (!currentCharacterList.contains(i) && i != 'random') i];
		// If list is empty (full of randoms)
		if (list.length <= 0) list = globalCharacterList.copy();
		for (i in 0...currentCharacterList.length) {
			if (currentCharacterList[i] == 'random') {
				var picked = FlxG.random.getObject(list);
				currentCharacterList[i] = picked;
				list.remove(picked);
				if (list.length <= 0)
					list = globalCharacterList.copy();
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
