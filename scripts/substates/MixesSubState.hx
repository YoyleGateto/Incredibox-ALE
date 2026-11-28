import incredibox.MixText;
import gato.ui.UIButton;
import sys.FileSystem;

var mixes = Paths.readDirectory("mixes", "unique");
var list = [];

if (mixes.length > 0) {
	for (mixFilename in mixes) {
		var text = new MixText(mixFilename);
		list.push(text);
	}
}

var substateCam:FlxCamera = new FlxCamera();
var alphaTween:FlxTween;
var curSelected:Int = 0;

var authorText = null;

function onCreate() {
	FlxG.state.persistentUpdate = !(FlxG.state.persistentDraw = true);
	
	FlxG.cameras.add(substateCam, false).bgColor = 0x88000000;//darkMode ? 0x88000000 : 0x88FFFFFF;
	substateCam.alpha = 0;
	substateCam.scroll.y = -60;
	alphaTween = FlxTween.tween(substateCam, {alpha: 1}, 0.5, {ease: FlxEase.expoOut});
	scrollTween = FlxTween.tween(substateCam.scroll, {y: 0}, 0.5, {ease: FlxEase.expoOut});
	
	for (i=>text in list) {
		text.scrollFactor.x = 0;
		text.cameras = [substateCam];
		add(text);
	}
	
	authorText = new FlxText(20, 20, FlxG.width-40, "").setFormat(Paths.font("vcr.ttf"), 32, FlxColor.WHITE, "right");
	authorText.fieldWidth = FlxG.width-40;
	authorText.cameras = [substateCam];
	add(authorText);
	
	emptyText = new FlxText(0, (FlxG.height - 32) / 2, FlxG.width, "No Mixes Found!").setFormat(Paths.font("vcr.ttf"), 32, FlxColor.WHITE, "center");
	emptyText.cameras = [substateCam];
	add(emptyText);
	
	backButton = new UIButton(25, 25, 75, 75, "<", () -> {
		end();
	});
	backButton.text.size = 50;
	backButton.cameras = [substateCam];
	add(backButton);
	
	delButton = new UIButton(backButton.x + 100, 25, 75, 75, "Del", () -> {
		if (list.length > 0) {
			FileSystem.deleteFile("mods/"+Paths.mod+"/mixes/"+list[curSelected].fileName+".json");
			var text = list[curSelected];
			list.remove(text);
			text.destroy();
		}
	});
	delButton.text.size = 25;
	delButton.cameras = [substateCam];
	add(delButton);
}

var lerpSelect = 0;

function onUpdate() {
	emptyText.visible = list.length <= 0;
	authorText.visible = list.length > 0;
	if (list.length > 0) {
		var sel = list[curSelected];
		
		lerpSelect = CoolUtil.fpsLerp(lerpSelect, curSelected, 0.15);
		
		authorText.text = "Created by: " + (sel.author ?? "???");
		
		for (i=>text in list) {
			var x = 75 + (curSelected == i ? 25 : 0);
			text.x = FlxMath.lerp(text.x, x, 0.32);
			text.y = (FlxG.height - 50) / 2 + (50*(i-lerpSelect));
			text.color = (i == curSelected) ? FlxColor.WHITE : FlxColor.GRAY;
			if (FlxG.mouse.overlaps(text) && FlxG.mouse.justReleased)
				if (i == curSelected) {
					CoolUtil.switchState(new CustomState("GameState", [text.fileName]), true, true);
				} else curSelected = i;
		}
	}
}

function end() {
	alphaTween.cancel();
	scrollTween.cancel();
	alphaTween = FlxTween.tween(substateCam, {alpha: 0, zoom: 0.75}, 0.2, {ease: FlxEase.backIn, onComplete: () -> close()});
	scrollTween = FlxTween.color(substateCam.bgColor, FlxColor.TRANSPARENT, 0.1, {ease: FlxEase.backIn});
}