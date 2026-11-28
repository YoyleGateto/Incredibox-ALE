import gato.ui.UIButton;
import gato.ui.UIVars;
import gato.GatoUtil;

var data = {};
function new(iconPath, label, message, buttons)
	data = {
		label: label ?? "Label",
		txt: message ?? "Message",
		btn: buttons ?? [],
		icon: iconPath ?? "appIcon",
	};
var substateCam:FlxCamera = new FlxCamera();

function onCreate() {
	
	FlxG.cameras.add(substateCam, false).bgColor = 0x88000000;
	substateCam.alpha = 0;
	alphaTween = FlxTween.tween(substateCam, {alpha: 1}, 0.5);
	
	spr = new FlxSprite(30,30).loadGraphic(Paths.image(data.icon));
	spr.setGraphicSize(100,100);
	spr.updateHitbox();
	spr.camera = substateCam;
	add(spr);
	
	label = new FlxText(150,30,0,data.label).setFormat(UIVars.font, 30, FlxColor.WHITE, "left");
	label.camera = substateCam;
	add(label);
	
	txt = new FlxText(0,150,FlxG.width,data.txt).setFormat(UIVars.font, 30, FlxColor.WHITE, "center");
	txt.camera = substateCam;
	add(txt);
	
	for (i => btn in data.btn) {
		var btn = new UIButton(10+(250*i),FlxG.height-60,240,50, btn.name, btn.callback ?? null);
		btn.camera = substateCam;
		add(btn);
	}
}

function onDestroy() substateCam.alpha = 0;