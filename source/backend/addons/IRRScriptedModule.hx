package backend.addons;

import tea.SScript;

class IRRScriptedModule extends SScript {
	public function new(path:String) {
		super(Paths.getAddonsPath(path));

		this.set("FlxG", FlxG);

		this.hscriptExtraBlockedClasses = ["backend.Achievements", "backend.ScoringUtil", "backend.RecordingUtil"];
	}
}
