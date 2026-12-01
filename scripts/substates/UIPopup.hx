import erick.ui.UIButton;
import erick.ui.UIUtil;

var subCam:Camera;
var alphaTween:FlxTween;
var txt:FlxText;
var box:FlxSprite;
var bar:FlxSprite;
var label:FlxText;

var data = {};
function new(?iconPath, ?label, ?message, ?buttons)
	data = {
		label: label ?? "Label",
		txt: message ?? "Message",
		btn: buttons ?? [
			{
				name: "Close",
				callback: close
			}
		],
	};

function postCreate() {
	subCam = new Camera();
	subCam.bgColor = 0xAA000000;
	FlxG.cameras.add(subCam, false);
	
	subCam.alpha = 0;
	subCam.zoom = 0.01;
	alphaTween = FlxTween.tween(subCam, {zoom: 1, alpha: 1}, 0.5, {ease: FlxEase.backOut});
	
	txt = new FlxText(0,0,640,data.txt).setFormat(UIUtil.font, 30, FlxColor.WHITE, "left");
	txt.color = UIUtil.textColor;
	txt.screenCenter();
	txt.camera = subCam;
	
	box = new FlxSprite(txt.x - 20, txt.y - 20 - UIUtil.roundedSize);
	UIUtil.roundedRectGraphic(box, txt.width + 40, txt.height + 100 + UIUtil.roundedSize, [0,0,UIUtil.roundedSize,UIUtil.roundedSize]);
	box.color = UIUtil.mainColor;
	box.camera = subCam;
	
	bar = new FlxSprite(box.x, box.y - UIUtil.roundedSize);
	UIUtil.roundedRectGraphic(bar, box.width, 50, UIUtil.roundedSize, FlxColor.GRAY);
	bar.color = UIUtil.mainColor;
	bar.camera = subCam;
	
	label = new FlxText(bar.x + 10, bar.y + 10, 0, data.label).setFormat(UIUtil.font, 30, FlxColor.WHITE, "left");
	label.camera = subCam;
	
	add(box);
	add(bar);
	add(label);
	add(txt);
	
	for (i => btn in data.btn) {
		var btn = new UIButton(box.x + 10 + (250*i), (box.y + box.height) - 60, btn.name, btn.callback ?? null, 160, 50);
		btn.camera = subCam;
		add(btn);
	}
	
	UIUtil.playSnd("popup");
}

function onDestroy() {
	subCam.alpha = 0;
}