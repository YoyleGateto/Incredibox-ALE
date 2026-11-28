import haxe.io.Path;
import sys.io.File;
import sys.FileSystem;
import haxe.Json;
import gato.ui.UIInputBox;
import gato.ui.UIButton;
import flixel.util.FlxAxes;
import incredibox.IncrediUtil;

var IncrediSave = IncrediUtil.getSave();

var substateCam = new FlxCamera();
var alphaTween = null;
var scrollTween = null;
var mixData:Dynamic = {}

function new(data) {
	mixData = data;
}

var darkMode(get,never):Bool;
function get_darkMode()
	return (meta.lockDarkMode != null && meta.lockDarkMode == true) ? false : IncrediSave.data.darkMode;

function onCreate() {
	FlxG.state.persistentUpdate = !(FlxG.state.persistentDraw = true);
	
	FlxG.cameras.add(substateCam, false).bgColor = darkMode ? 0x88000000 : 0x88FFFFFF;
	substateCam.alpha = 0;
	substateCam.scroll.y = -60;
	alphaTween = FlxTween.tween(substateCam, {alpha: 1}, 0.5, {ease: FlxEase.expoOut});
	scrollTween = FlxTween.tween(substateCam.scroll, {y: 0}, 0.5, {ease: FlxEase.expoOut});
	
	header = new FlxText(0, 20, FlxG.width, "Save Mix");
	header.setFormat(Paths.font("vcr.ttf"), 30, FlxColor.WHITE, "center");
	header.camera = substateCam;
	add(header);
	
	name = new UIInputBox(30, 180, 450, 75, "", "Name");
	name.screenCenter(FlxAxes.X);
	name.camera = substateCam;
	add(name);
	
	author = new UIInputBox(name.x, name.y + 100, 450, 75, IncrediSave.data.defAuthor ?? "", "Author");
	author.camera = substateCam;
	add(author);
	
	closeButton = new UIButton(25, FlxG.height - 75, null, null, "Close", () -> {
		end();
	});
	closeButton.camera = substateCam;
	add(closeButton);
	
	saveButton = new UIButton(closeButton.x + 266, closeButton.y, null, null, "Save", function() {
		if (name.value == "") return;
		mixData.name = name.value;
		if (mixData.author == "") mixData.author =  "";
		else mixData.author = IncrediSave.data.defAuthor = author.value;
		IncrediSave.flush();
		if (!FileSystem.exists("mods/"+Paths.mod+"/mixes/")) FileSystem.createDirectory("mods/"+Paths.mod+"/mixes/");
		File.saveContent("mods/"+Paths.mod+"/mixes/"+name.value+".json", Json.stringify(mixData, null, "\t"));
		end();
	});
	saveButton.camera = substateCam;
	add(saveButton);
	
}

function end() {
	alphaTween.cancel();
	scrollTween.cancel();
	alphaTween = FlxTween.tween(substateCam, {alpha: 0, zoom: 0.75}, 0.2, {ease: FlxEase.backIn, onComplete: () -> close()});
	scrollTween = FlxTween.color(substateCam.bgColor, FlxColor.TRANSPARENT, 0.1, {ease: FlxEase.backIn});
}