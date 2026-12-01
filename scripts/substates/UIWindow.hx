import erick.ui.UIUtil;
import flixel.group.FlxTypedSpriteGroup;

var subCam:Camera;
var alphaTween:FlxTween;
var windowGroup:FlxTypedSpriteGroup;
var box:FlxSprite;
var bar:FlxSprite;
var label:FlxText;

var data = {};
function new(?label:String, ?width:Int, ?height:Int, ?scriptPath:String, ?other:Dynamic)
{
	data = {
		label: label ?? "Label",
		width: width ?? 640,
		height: height ?? 320,
		other: other ?? null
	};
	if (scriptPath != null)
	{
		scriptsManager.load("scripts/substates/" + scriptPath);
	}
	scriptsManager.call("getArgs", [data]);
}

function onCreate() {
	subCam = new FlxCamera();
	subCam.bgColor = 0xAA000000;
	FlxG.cameras.add(subCam, false);
	
	subCam.alpha = 0;
	subCam.zoom = 0.01;
	alphaTween = FlxTween.tween(subCam, {zoom: 1, alpha: 1}, 0.5, {ease: FlxEase.backOut});
	
	windowGroup = new FlxTypedSpriteGroup();
	
	bar = new FlxSprite(0, 0);
	UIUtil.roundedRectGraphic(bar, data.width, 50, UIUtil.roundedSize, FlxColor.GRAY);
	bar.color = UIUtil.mainColor;
	
	label = new FlxText(10, 10, 0, data.label).setFormat(UIUtil.font, 30, FlxColor.WHITE, "left");
	
	box = new FlxSprite(0, 0);
	UIUtil.roundedRectGraphic(box, data.width, data.height, UIUtil.roundedSize);
	box.color = UIUtil.mainColor;
	
	windowGroup.add(box);
	windowGroup.add(bar);
	windowGroup.add(label);
	windowGroup.camera = subCam;
	windowGroup.screenCenter();
	add(windowGroup);
	
	UIUtil.playSnd("popup");
}

function onDestroy() {
	subCam.alpha = 0;
}