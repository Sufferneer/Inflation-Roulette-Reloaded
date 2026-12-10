package irr.states.easterEggStartups;
import irr.ui.objects.SuffVideoSprite;
import irr.backend.WindowUtil;
import irr.ui.SuffState;
import irr.backend.Preferences;
import flixel.addons.transition.FlxTransitionableState;
import irr.backend.Paths;
import flixel.FlxG;
import irr.backend.Controls;

class YouReBoringMeStartupState extends SuffState {
	var allowToSkip:Bool = false;
	var video:SuffVideoSprite;

	public override function create() {
		super.create();

		WindowUtil.setTitle('DO YOU WANT TO PLAY WITH ME?');

		video = new SuffVideoSprite(0, 0);
		video.onFormat(function() {
			video.setGraphicSize(640);
			video.updateHitbox();
			video.screenCenter();
			video.volume = Preferences.data.musicVolume;
		});
		video.onEnd(function() {
			skipIntro();
		});
		add(video);

		if (video.load(Paths.getVideo('obituary'))) {
			video.start();
			allowToSkip = true;
		}
	}

	function skipIntro() {
		if (!allowToSkip)
			return;

		video.skip();

		FlxTransitionableState.skipNextTransIn = true;
		SuffState.switchState(new MainMenuState());
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);

		if (Controls.justPressed('exit') || FlxG.mouse.justPressed) {
			skipIntro();
		}
	}
}
