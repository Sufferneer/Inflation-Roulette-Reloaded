package irr.states;

#if _ALLOW_EASTER_EGGS
import irr.states.easterEggStartups.*;
#end
#if android
import irr.backend.AndroidUtil;
import irr.states.AndroidPermissionsState;
#end
import irr.states.StartupState;
import flixel.addons.transition.FlxTransitionableState;
import flixel.util.FlxTimer;
import flixel.FlxG;
import irr.ui.SuffState;
import irr.backend.CommonUtil;

class InitStartupState extends SuffState {
	public override function create() {
		// CursorHandler.cursorVisible = false;

		super.create();

		FlxTransitionableState.skipNextTransIn = true;
		FlxTransitionableState.skipNextTransOut = true;
		new FlxTimer().start(1.5, function(tmr:FlxTimer) {
			var startupState = '';
			#if (_ALLOW_ADDONS && android)
			if (!AndroidUtil.checkAllFilesPermission() && !AndroidPermissionsState.deniedPermissions) {
				SuffState.switchState(new AndroidPermissionsState());
				return;
			}
			#end
			#if _ALLOW_EASTER_EGGS
			FlxG.save.bind('preferences', CommonUtil.getSavePath());
			if (FlxG.save.data != null && FlxG.save.data.easterEggStartup != null)
				startupState = FlxG.save.data.easterEggStartup;
			else {
				FlxG.save.data.easterEggStartup = '';
			}
			#end
			FlxG.save.flush();
			FlxG.save.bind('game', CommonUtil.getSavePath());
			switch (startupState) {
				#if _ALLOW_EASTER_EGGS
				case 'imhighoncrack':
					SuffState.switchState(new ImHighOnCrackStartupState());
				case 'snakemold':
					SuffState.switchState(new SnakeMoldStartupState());
				case 'princesspower':
					SuffState.switchState(new PrincessPowerStartupState());
				case 'roomoneohone':
					SuffState.switchState(new RoomOneOhOneStartupState());
				case 'ibeesbees':
					SuffState.switchState(new IBeesBeesStartupState());
				case 'cogitoergosum':
					SuffState.switchState(new CogitoErgoSumStartupState());
				case 'youreboringme':
					SuffState.switchState(new YouReBoringMeStartupState());
				case 'ifuckyourmother':
					SuffState.switchState(new ClassicStartupState());
				#end
				default:
					SuffState.switchState(new StartupState());
			}
		});
	}
}
