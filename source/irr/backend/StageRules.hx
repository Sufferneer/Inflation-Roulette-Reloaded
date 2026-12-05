package irr.backend;

import irr.backend.typedefs.StageRulesData;
import irr.objects.Character;

class StageRules {
	public var allowConfidenceOverflow:Bool = false;
	public var skillTurnCostChange:Float = 0;
	public var timeLimit:Float = -1;
	public var confidenceEliminationFactorChange:Float = 0;
	public var pressureTurnChangeBase:Float = 0;
	public var pressureTurnChangeFactor:Float = 0;

	public function new(data:Null<StageRulesData> = null) {
		allowConfidenceOverflow = data?.allowConfidenceOverflow ?? false;
		skillTurnCostChange = data?.skillTurnCostChange ?? 0;
		timeLimit = data?.timeLimit ?? 0;
		confidenceEliminationFactorChange = data?.confidenceEliminationFactorChange ?? 0;
		pressureTurnChangeBase = data?.pressureTurnChangeBase ?? 0;
		pressureTurnChangeFactor = data?.pressureTurnChangeFactor ?? 0;
	}

	public function toString():String {
		return 'StageRules(allowConfidenceOverflow: $allowConfidenceOverflow, skillTurnCostChange: $skillTurnCostChange, timeLimit: $timeLimit, confidenceEliminationFactorChange: $confidenceEliminationFactorChange)';
	}

	inline public function hasTimeLimit() {
		return (this.timeLimit > 0);
	}

	inline public function getTurnPressureChange(character:Character) {
		return this.pressureTurnChangeBase + character.currentPressure * this.pressureTurnChangeFactor;
	}
}
