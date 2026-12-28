package irr.backend;

import irr.backend.enums.ScoreGrade;
import irr.objects.Character;
import irr.backend.typedefs.ResultData;
import flixel.math.FlxMath;
import irr.states.ResultsState;

class ScoringUtil {
	public static final MAX_WIN_BONUS:Int = 1800;
	public static final MAX_EDGING_BONUS:Int = 6400;
	public static final MAX_SKILL_BONUS:Int = 1800;

	public static function getMaxScore() {
		return
			MAX_WIN_BONUS * Gameplay.currentGamemode.scoreWinBonusMultiplier +
			MAX_EDGING_BONUS * Gameplay.currentGamemode.scoreEdgingBonusMultiplierRange[1] +
			MAX_SKILL_BONUS * Gameplay.currentGamemode.scoreSkillBonusMultiplier;
	}

	public static function getMinScore() {
		return getMinEdgingBonus();
	}

	public static function judgeWinBonus(char:Character):Int {
		return Math.round((char.currentPressure <= char.maxPressure) ? MAX_WIN_BONUS * Gameplay.currentGamemode.scoreWinBonusMultiplier : 0);
	}

	public static function judgeEdgingBonus(char:Character):Int {
		// If character did not win, give them some pity points.
		// If character did not inflate at all, give them full edging bonus.
		// Else give them a fraction of the edging bonus based on how much they inflated.
		if (char.getPressurePercentage() > 1)
			return getMinEdgingBonus();
		if (char.currentPressure == 0)
			return Math.round(MAX_EDGING_BONUS);
		return Math.round(FlxMath.lerp(Gameplay.currentGamemode.scoreEdgingBonusMultiplierRange[0], Gameplay.currentGamemode.scoreEdgingBonusMultiplierRange[1], char.getPressurePercentage()) * MAX_EDGING_BONUS);
	}

	public static function getMinEdgingBonus() {
		return Math.round(MAX_EDGING_BONUS * Gameplay.currentGamemode.scoreEdgingBonusMultiplierRange[0]);
	}

	public static function judgeSkillBonus(char:Character):Int {
		return Math.round(Math.min(char.skillUseCount, Gameplay.currentGamemode.scoreSkillBonusRequirement) / Gameplay.currentGamemode.scoreSkillBonusRequirement * MAX_SKILL_BONUS * Gameplay.currentGamemode.scoreSkillBonusMultiplier);
	}

	public static function judgeCharacter(char:Character):ResultData {
		var totalScore:Int = 0;
		var winBonus:Int = judgeWinBonus(char);
		totalScore += winBonus;
		var edgingBonus:Int = judgeEdgingBonus(char);
		totalScore += edgingBonus;
		var skillBonus:Int = judgeSkillBonus(char);
		totalScore += skillBonus;
		return {
			charID: char.id,
			cpuControlled: char.cpuControlled,
			charPressurePercent: char.getPressurePercentage(),
			winBonus: winBonus,
			edgingBonus: edgingBonus,
			skillBonus: skillBonus
		}
	}

	public static function calculateScoreToPercent(score:Int, multiplied:Bool = false):Float {
		return FlxMath.roundDecimal(score / getMaxScore(), 2) * (multiplied ? 100 : 1);
	}

	public static function calculateScoreToGrade(score:Int):ScoreGrade {
		return gradePercent(calculateScoreToPercent(score));
	}

	public static function gradePercent(percent:Float):ScoreGrade {
		return switch (percent) {
			case (_ >= 1) => true: // 100%
				ScoreGrade.P;
			case (_ >= 0.9) => true: // 90% - 99%
				ScoreGrade.S;
			case (_ >= 0.8) => true: // 80% - 89%
				ScoreGrade.A;
			case (_ >= 0.7) => true: // 70% - 79%
				ScoreGrade.B;
			case (_ >= 0.6) => true: // 60% - 69%
				ScoreGrade.C;
			case (_ >= 0.5) => true: // 50% - 59%
				ScoreGrade.D;
			default: // 0% - 49%
				ScoreGrade.F;
		}
	}

	public static function judgeGame(arr:Array<Character>):Array<ResultData> {
		var scores:Array<ResultData> = [];
		for (char in arr) {
			scores.push(judgeCharacter(char));
		}
		return scores;
	}

	public static final GRADE_EARNING_BONUS:Map<ScoreGrade, Float> = [
		P => 50,
		S => 20,
		A => 10,
		B => 0,
		C => 0,
		D => 0,
		F => 0
	];
	public static final POSITION_EARNING_BONUS:Map<Int, Float> = [
		0 => 0,
		1 => 5,
		2 => 10,
		3 => 20
	];
	public static final PLAYER_COUNT_EARNING_BONUS:Map<Int, Float> = [
		2 => -20,
		3 => -5,
		4 => 0,
		5 => 10,
		6 => 20
	];
	public static final CPU_SKILL_EARNING_BONUS:Map<Int, Float> = [
		1 => 0,
		2 => 5,
		3 => 10
	];

	public static function judgeEarnings() {
		final earningMode = Gameplay.getCurrentEarningMode();
		var coinFloat:Float = 0;
		switch (earningMode) {
			case SINGLEPLAYER:
				var playerPosition:Int = Gameplay.cpuControlled.indexOf(false);
				trace('Player position: $playerPosition');

				// Get your total score percentage, multiplied by 100.
				trace(ResultsState.totalScores);
				var baseVal = ScoringUtil.calculateScoreToPercent(ResultsState.totalScores[playerPosition]) * 100;
				coinFloat += baseVal;
				trace('Base earnings: $baseVal');

				// Get the position of the human player. Depending on your position, you earn a bonus.
				// If you are eliminated, the bonus is reduced by 75%.
				var posBonus = POSITION_EARNING_BONUS.get(playerPosition);
				coinFloat += posBonus * (ResultsState.data[playerPosition].charPressurePercent > 1 ? 0.25 : 1);
				trace('Player position bonus: $playerPosition');

				// Get the amount of players, and assign bonuses/penalties accordingly.
				var countBonus = PLAYER_COUNT_EARNING_BONUS.get(Gameplay.cpuControlled.length) ?? 0;
				coinFloat += countBonus;
				trace('Player count bonus: $countBonus');

				// Get the average skill level of all CPUs. Assign bonuses accordingly.
				var averageCpuSkill:Float = 0;
				for (index => skill in Gameplay.cpuLevel) {
					if (index == playerPosition)
						continue;
					averageCpuSkill += skill;
				}
				averageCpuSkill /= 3;
				trace('Average CPU skill level: $averageCpuSkill');
				coinFloat += CPU_SKILL_EARNING_BONUS.get(Std.int(averageCpuSkill)) ?? 0;
			case MULTIPLAYER:
				var winningPlayerPosition:Int = ResultsState.highestScoreIndices[0];
				// Get the winning player's percentage, multiplied by 100.
				// If winning player is CPU-controlled, skip this.
				if (!Gameplay.cpuControlled[winningPlayerPosition])
					coinFloat += ScoringUtil.calculateScoreToPercent(ResultsState.totalScores[winningPlayerPosition]) * 100;

				// Iterate through the percentage of other human players, multiplied by 20.
				for (index => score in ResultsState.totalScores) {
					if (Gameplay.cpuControlled[index]) continue;
					coinFloat += ScoringUtil.calculateScoreToPercent(ResultsState.totalScores[index]) * 20;
				}
			case AUTOPLAY:
				// 16. Take it or leave it.
				coinFloat += 16;
				
		}
		var coinInt = Std.int(Math.max(0, coinFloat));
		trace('Earning mode: $earningMode, earnings: $coinFloat, rounded earnings: $coinInt');
		// Round everything down to an integer.
		return coinInt;
	}
}