package irr.backend;

#if android
import extension.androidtools.Permissions;
import extension.androidtools.os.Environment;
import extension.androidtools.Tools;
import extension.androidtools.Settings;
import flixel.FlxG;
import sys.FileSystem;
#end

class AndroidUtil {
	public static var androidDirectory:String = '';

	public static function getPath():String {
		#if android
		if (androidDirectory != null && androidDirectory.length > 0)
			return androidDirectory + '/';
		else {
			androidDirectory = Environment.getExternalStorageDirectory() + '/.' + FlxG.stage.application.meta.get('file');
			trace('Android directory: $androidDirectory');
			if (!FileSystem.exists(androidDirectory))
				FileSystem.createDirectory(androidDirectory);
			return androidDirectory + '/';
		}
		#else
		return '';
		#end
	}

	inline public static function checkAllFilesPermission():Bool {
		#if android
		return Environment.isExternalStorageManager();
		#else
		return true;
		#end
	}

	inline public static function requestAllFilesPermission() {
		#if android
		Settings.requestSetting('android.settings.MANAGE_APP_ALL_FILES_ACCESS_PERMISSION');
		#end
	}
}
