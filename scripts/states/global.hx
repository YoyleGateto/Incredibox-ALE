import flixel.util.FlxSave;
import openfl.system.Capabilities;
import haxe.Json;

var defaultSettings = [
	"darkMode" => false,
];

function setGameResolution(realWidth:Int, realHeight:Int, ?keepScale:Bool = false){
	var scale:Float = keepScale ? Math.min(Capabilities.screenResolutionX/1280, Capabilities.screenResolutionY/720) : 1;
	var width:Int = Math.floor(realWidth/scale);
	var height:Int = Math.floor(realHeight/scale);
    CoolUtil.resizeGame(width, height);
}

if (CoolVars.mobile) {
	setGameResolution(Capabilities.screenResolutionX, Capabilities.screenResolutionY, true);
}

function onDestroy() {
	setGameResolution(1280, 720);
}

function onHotReloadingConfig()
{
    for (folder in ['scripts/classes', 'scripts/classes/gato', 'scripts/classes/gato/ui', 'scripts/classes/incredibox'])
        for (file in Paths.readDirectory(folder))
            addHotReloadingFile(folder + '/' + file);
}