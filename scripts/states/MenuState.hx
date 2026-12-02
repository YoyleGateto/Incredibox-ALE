import flixel.util.FlxAxes;
import incredibox.IncrediUtil;
import incredibox.MaterialButton;

var stopInput = true;
var gameCam = new Camera();
var meta = IncrediUtil.getMetadata();
var cover:FlxSprite;
var grads:FlxSprite;
var title:FlxText;
var play:MaterialButton;
var menu:MaterialButton;
var mix:MaterialButton;

function postCreate() {	
	FlxG.cameras.reset(gameCam);
	
	gameCam.zoom = 1.5;
	FlxG.camera.flash(FlxColor.BLACK,0.5);
	
	var coverImage = meta.coverImage;
	
	cover = new FlxSprite();
	if (coverImage != null) {
		cover.loadGraphic(Paths.image("ui/"+coverImage));
		cover.scale.set((FlxG.width/cover.width)*1.2, (FlxG.width/cover.width)*1.2);
		cover.updateHitbox();
	} else {
		cover.makeGraphic(FlxG.width, FlxG.height, FlxColor.fromString("#CDCDCD"));
	}
	cover.screenCenter().y = FlxG.height-cover.height;
	add(cover);
	
	grads = new FlxSprite();
	grads.loadGraphic(Paths.image("ui/grads"));
	grads.scale.set((FlxG.width/grads.width), (FlxG.height/grads.height));
	grads.updateHitbox();
	add(grads);
	
	title = new FlxText(0, FlxG.height-200, FlxG.width);
	title.setFormat(Paths.font("Allan-Regular.ttf"), 96, FlxColor.WHITE, "center");
	title.text = meta.name;
	title.alpha = 0;
	add(title);
	
	play = new MaterialButton(0, FlxG.height-160,"play", () -> {
		if (!stopInput) {
			FlxG.camera.fade(FlxColor.BLACK,0.5);
			new FlxTimer().start(0.5, () -> {
				CoolUtil.switchState(new CustomState("GameState"), true, true);
			});
			stopInput = true;
			play.enabled = false;
		}
	});
	play.alpha = 0;
	play.setSize(0.85);
	play.screenCenter(FlxAxes.X);
	play.circ.color = meta.materialColor;
	add(play);
	
	menu = new MaterialButton(FlxG.width - 125, 50,"menu", function() {
		if (!stopInput) {
			openSubState(new CustomSubState("OptionsSubState"));
		}
	});
	menu.alpha = 0;
	menu.setSize(0.5);
	add(menu);
	
	mix = new MaterialButton(FlxG.width - 175, FlxG.height - 160,"mix", function() {
		if (!stopInput) {
			openSubState(new CustomSubState("MixesSubState"));
		}
	});
	mix.alpha = 0;
	mix.setSize(0.85);
	add(mix);
	
	var daTween = FlxTween.tween(FlxG.camera, {zoom: 1}, 1, {ease: FlxEase.expoOut});
	debugTrace(daTween);
	FlxTween.tween(title, {alpha: 1, y: FlxG.height-275}, 1, {ease: FlxEase.expoOut});
	
	var time = FlxTimer.wait(0.5, () -> {
		for (spr in [play, menu, mix]) {
			spr.circ.scale.x /= 10;
			spr.circ.scale.y /= 10;
			spr.icon.scale.x /= 10;
			spr.icon.scale.y /= 10;
			FlxTween.tween(spr, {alpha: 1}, 0.75, {
				ease: FlxEase.expoOut
			});
			FlxTween.tween(spr.circ.scale, {x: spr.circ.scale.x*10, y: spr.circ.scale.y*10}, 0.5, {
				ease: FlxEase.backOut
			});
			FlxTween.tween(spr.icon.scale, {x: spr.icon.scale.x*10, y: spr.icon.scale.y*10}, 0.5, {
				ease: FlxEase.backOut
			});
		}
		stopInput = false;
	});
	debugTrace(time);
}

function onUpdate(e) {
	
}