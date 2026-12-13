package irr.substates;

import irr.states.AchievementsState;
import irr.backend.Language;
import irr.ui.SuffState;
import irr.backend.Paths;
import irr.backend.Achievements;

class ResetAchievementPrompt extends DangerChoicePrompt {
	public function new(id:String) {
		super(
			Language.getPhrase('resetAchievementMenu.prompt', [Language.getPhrase('achievement.$id.name')]),
			function () {
				SuffState.playUISound(Paths.getSound('ui/achievements/ominous'), 0.6, 1);
				Achievements.resetProgress(id);
				AchievementsState.instance.lockPlaque(id);
				AchievementsState.instance.changeAchievementText(Achievements.list[id], Achievements.progress[id]);
			}
		);
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);
	}
}
