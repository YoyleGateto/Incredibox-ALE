import flixel.text.FlxTextBorderStyle;
import sys.io.File;
import sys.FileSystem;
import haxe.Json;
import incredibox.EmptyPolo;
import incredibox.ButtonSprite;
import incredibox.PoloIcon;
import incredibox.Polo;
import incredibox.IncrediUtil;
import incredibox.MusicInfo;
import erick.Utils;
import flixel.ui.FlxBar;

var gameCam = new Camera();

var IncrediSave = IncrediUtil.save;

var meta:Dynamic = IncrediUtil.getMetadata();
var darkMode(get,never):Bool;
function get_darkMode()
	return (meta.lockDarkMode != null && meta.lockDarkMode == true) ? false : IncrediSave.data.darkMode;
var beatLength(get,never);
function get_beatLength()
	return MusicInfo.crochet * meta.beats;
	
public var bottomBarY = 0;

var mixPath = "";
var mixPathFull = "";

var isPlayingMix = false;
var mixTime = 0;
var curMixSection = 0;

var mixData = {
	sections: [],
	length: 0
}

var isPlaying = false;
var isRecording = false;
var shouldStopRecordMode = false;

var blinkElapsed = 0;
var beforeBeatElapsed = 0;
var beatElapsed = 0;
var curSection = 0;

var bg:FlxSprite;
var bar:FlxBar;
var topBar:FlxSprite;
var bottomBar:FlxSprite;
var backButton:ButtonSprite;
var resetButton:ButtonSprite;
var homeButton:ButtonSprite;
var settingsButton:ButtonSprite;
var recButton:ButtonSprite;
var timerText:FlxText;
var titleText:FlxText;
var authorText:FlxText;
var emptyPolos:FlxTypedGroup<EmptyPolo> = new FlxTypedGroup<EmptyPolo>();
var poloIcons:FlxTypedGroup<PoloIcon> = new FlxTypedGroup<PoloIcon>();
var emptyPolosBlinkSeconds:Array<Float> = [];
var emptyPolosOffset:Array<Float> = [];
var polos:Array<Polo> = [];

var onMenuThing:Bool = false;

function new(?_mixPath) {
	var mixExists = _mixPath != null;
	if (mixExists) {
		mixPath = ("mixes/" + Std.string(_mixPath));
		mixPathFull = ("mods/" + Paths.mod + "mixes/" + Std.string(_mixPath) + ".json");
		isPlayingMix = true;
		mixData = Paths.json(mixPath);
	}
}

function openMenu() {
	onMenuThing = true;
	FlxTween.tween(resetButton, {y: -100}, 0.5, {ease: FlxEase.sineIn});
	for (b in [homeButton, settingsButton, recButton]) {
		FlxTween.tween(b, {y: 20}, 0.5, {ease: FlxEase.sineOut});
	}
	backButton.loadGraphic(Paths.image("ui/buttons/backToGameButton"));
}

function closeMenu() {
	onMenuThing = false;
	FlxTween.tween(resetButton, {y: 20}, 0.5, {ease: FlxEase.sineOut});
	for (b in [homeButton, settingsButton, recButton]) {
		FlxTween.tween(b, {y: -100}, 0.5, {ease: FlxEase.sineIn});
	}
	backButton.loadGraphic(Paths.image("ui/buttons/gameMenuButton"));
}

function postCreate() {
	FlxG.cameras.reset(gameCam);
	
	gameCam.flash(FlxColor.BLACK,0.5);
	
	var bottomBarImage = meta.bars.bottomImage;
	var topBarImage = meta.bars.topImage;
	var bgImage = meta.bg.image;
	
	bg = new FlxSprite();
	if (bgImage != null) {
		bg.loadGraphic(Paths.image("ui/"+bgImage));
		bg.scale.set(FlxG.width/bg.width, FlxG.width/bg.width);
		bg.updateHitbox();
	} else {
		bg.makeGraphic(FlxG.width, FlxG.height, FlxColor.GRAY);
	}
	bg.cameras = [gameCam];
	add(bg);
	topBar = new FlxSprite();
	if (topBarImage != null) {
		topBar.loadGraphic(Paths.image("ui/"+topBarImage));
		topBar.scale.set(FlxG.width/topBar.width,1);
	} else {
		topBar.makeGraphic(FlxG.width, 108, FlxColor.WHITE);
	}
	bar = new FlxBar(0, topBar.y + topBar.height, FlxBar.FILL_LEFT_TO_RIGHT, FlxG.width, 16, null, "", 0, 1);
	bar.numDivisions = 100000;
	bar.createFilledBar(0x99CDCDCD, 0xFF36B460);
	bottomBar = new FlxSprite();
	if (bottomBarImage != null) {
		bottomBar.loadGraphic(Paths.image("ui/"+bottomBarImage));
		bottomBar.scale.set(FlxG.width/bottomBar.width,1);
	} else {
		bottomBar.makeGraphic(FlxG.width, 237, FlxColor.WHITE);
	}
	resetButton = new ButtonSprite(FlxG.width - 120, 20, () -> {
		for (p in polos) {
			p.poloSlot = null;
		}
	});
	resetButton.size = resetButton.scale.x = resetButton.scale.y = 0.5;
	resetButton.updateHitbox();
	resetButton.offset.set(154/4,154/4);
	resetButton.frames = Paths.getAtlas(!darkMode ? "ui/buttons/resetButton" : "ui/buttons/resetButtonDark");
	resetButton.animation.addByPrefix("disabled", "disabled", 24, true);
	resetButton.animation.addByPrefix("enabled", "enabled", 24, true);
	for (s in 0...2) {
		for (i in 0...8) {
			resetButton.animation.addByIndices("beat"+s+"_"+i, (s+1)+"_beat", [i], null, 24, true);
		}
	}
	backButton = new ButtonSprite(55, 20, () -> {
		if (!onMenuThing) {
			openMenu();
		} else {
			closeMenu();
		}
	}).loadGraphic(Paths.image("ui/buttons/gameMenuButton"));
	homeButton = new ButtonSprite(backButton.x+80, -100, () -> {
		FlxG.camera.fade(FlxColor.BLACK,0.5);
		new FlxTimer().start(0.5, () -> CoolUtil.switchState(new CustomState("MenuState"), true, true));
	}).loadGraphic(Paths.image("ui/buttons/homeButton"));
	settingsButton = new ButtonSprite(homeButton.x+80, -100, () -> {
		openSubState(new CustomSubState("OptionsSubState"));
	}).loadGraphic(Paths.image("ui/buttons/settingsButton"));
	recButton = new ButtonSprite(settingsButton.x+80, -100, () -> {
		closeMenu();
		for (p in polos) {
			p.poloSlot = null;
			p.update(0); // to prevent code conflicts
		}
		if (!isRecording) {
			isRecording = true;
			mixData.sections = [];
			mixData.length = 0;
		}
	}).loadGraphic(Paths.image("ui/buttons/recButton"));
	
	for (b in [backButton,homeButton,settingsButton,recButton]) {
		b.size = b.scale.x = b.scale.y = 0.664;
		b.updateHitbox();
		b.offset.y -= 5;
	}
	
	bottomBarY = bottomBar.y = FlxG.height-bottomBar.height;
	
	var scale = meta.polos.scale;
	var width = meta.polos.xSpacing*scale;
	var height = meta.polos.yHeight*scale;
	var totalWidth = width*7;
	
	for (i in 0...7) {
		var polo = new EmptyPolo(0,0);
		polo.frames = Paths.getAtlas("polos/emptyPolo");
		polo.addAnimation("idle", "idle", 12, false);
		polo.addAnimation("blink", "blink", 12, false);
		polo.scale.set(scale,scale);
		polo.updateHitbox();
		polo.animation.play("idle");
		polo.x = ((FlxG.width-totalWidth)/2)+(width*i);
		polo.y = bottomBarY;
		emptyPolos.add(polo);
		polo.blinkWait = FlxG.random.int(1,5);
		polo.activeY = bottomBarY-height+FlxG.random.int(0,32);
		polo.inactiveY = bottomBarY;
		polo.timer = new FlxTimer().start(0.25 + (0.025*i), () -> {
			polo.tween = FlxTween.tween(polo, {y: polo.activeY}, 0.5, {ease: FlxEase.backOut});
		});
	}
	
	add(emptyPolos);
	
	for (a in 0...meta.poloList.length) {
		for (b in 0...meta.poloList[a].length) {
			var polo = new Polo(0, bottomBarY, meta.poloList[a][b]);
			polo.updateHitbox();
			add(polo);
			polos.push(polo);
			var icon = new PoloIcon(((FlxG.width-(95*9))/2)+(50*(a-1))+(95*b), bottomBarY+20+(100*a), polo);
			icon.polo = polo;
			icon.setGraphicSize(80,80);
			icon.updateHitbox();
			poloIcons.add(icon);
		}
	}
	
	timerText = new FlxText(10, 30).setFormat(Paths.font("vcr-med.ttf"), 32, FlxColor.WHITE, "center");
	timerText.borderSize = 2;
	timerText.text = "";
	timerText.fieldWidth = FlxG.width;
	
	titleText = new FlxText(20, bottomBarY + 10).setFormat(Paths.font("vcr-med.ttf"), 48, FlxColor.WHITE, "center");
	titleText.borderSize = 2;
	titleText.text = mixData.name ?? "";
	titleText.alpha = 0;
	
	authorText = new FlxText(20, titleText.y + titleText.size + 10).setFormat(Paths.font("vcr-med.ttf"), 32, FlxColor.WHITE, "center");
	authorText.borderSize = 2;
	authorText.text = mixData.author ?? "";
	authorText.alpha = 0;
	
	add(topBar);
	add(bar);
	add(resetButton);
	add(backButton);
	add(homeButton);
	add(settingsButton);
	add(recButton);
	
	add(bottomBar);
	add(poloIcons);
	
	add(timerText);
	add(titleText);
	add(authorText);
	
	
	
}

function time(e) {
	var s = Math.floor(e) % 60;
	var seconds = (s < 10 ? "0" : "") + Std.string(s);
    var minutes = Std.string(Math.floor(e / 60));
    return minutes + ":" + seconds;
}

function updateVisuals() {
	for (b in [topBar, bottomBar]) {
		b.color = Utils.adjustColorBrightness(meta.bars.color, darkMode ? -90 : 0);
		b.alpha = meta.bars.alpha;
	}
	for (b in [backButton, homeButton, settingsButton]) 
		b.color = darkMode ? 0xFFAAAAAA : FlxColor.WHITE;
	for (b in [titleText, authorText, timerText])
		b.color = darkMode ? FlxColor.WHITE : FlxColor.BLACK;
	bg.color = meta.bg.color;
	bg.alpha = meta.bg.alpha;
}

var onSolo = false;
function soloUpdate()
{
	if (onSolo)
	{
		for (polo in polos) 
			polo.mute = !polo.solo;
			
		var stillSolo = false;
		for (polo in polos) 
			if (polo.solo) stillSolo = true;
			
		if (!stillSolo && onSolo)
		{
			for (polo in polos) polo.mute = false;
			onSolo = false;
		}
	} else {
		for (polo in polos) 
			if (polo.solo && !onSolo) onSolo = true;
	}
}

var curHold:Null<PoloIcon> = null;
function onUpdate(e) {
	gameCam.zoom = CoolUtil.fpsLerp(gameCam.zoom, 1, 0.05);
	gameCam.scroll.x = CoolUtil.fpsLerp(gameCam.scroll.x, IncrediSave.data.camMouseMovement ? (FlxG.mouse.x-FlxG.width/2)*0.01 : 0, 0.05);
	gameCam.scroll.y = CoolUtil.fpsLerp(gameCam.scroll.y, IncrediSave.data.camMouseMovement ? (FlxG.mouse.y-FlxG.width/2)*0.01 : 0, 0.05);
	
	updateVisuals();
	
	if (isPlayingMix) {
		isPlaying = true;
		beforeBeatElapsed = beforeBeatElapsed < 0.03 ? 0.03 : beforeBeatElapsed;
	} else {
		var isPlayin = false;
		for (p in polos) if (p.enabled) isPlayin = true;
		isPlaying = isPlayin;
	}
	
	if (beforeBeatElapsed >= 0.03 && isPlaying && isRecording) {
		mixData.length += e;
        timerText.text = "[" + time(mixData.length) + "]";
	} else if (beforeBeatElapsed >= 1 && isPlayingMix && isPlaying) {
		mixTime += e;
        timerText.text = time(mixTime) + " / " + time(mixData.length);
        timerText.color = 0xFF36B460;
        bar.value = mixTime/mixData.length;
	} else {
		timerText.text = "";
	}
	
	if (isPlaying) {
		if (isRecording)
			shouldStopRecordMode = true;
		beforeBeatElapsed += e;
		if (beforeBeatElapsed >= 0.03) {
			MusicInfo.curPos = beatElapsed;
			if (beatElapsed <= beatLength) {
				if (beatElapsed % MusicInfo.crochet <= 0.05 && IncrediSave.data.camBop) cam.zoom = 1.01;
				if (beatElapsed == 0) {
					if(IncrediSave.data.camBop) cam.zoom = 1.01;
					if (isPlayingMix) {
						FlxTween.tween(titleText, {alpha: 1}, 0.5);
						FlxTween.tween(authorText, {alpha: 0.5}, 0.5);
						if (mixData.sections[curMixSection] == 0) {
							for (p in polos) {
								p.poloSlot = null;
								p.update(e); 
							}
							gameCam.fade(FlxColor.BLACK,0.5);
							new FlxTimer().start(0.5, () -> CoolUtil.switchState(new CustomState("MenuState"), true, true));
						} else {
							for (polo in polos)
								polo.poloSlot = null;
							for (polo in mixData.sections[curMixSection])
								for (polo2 in polos)
									if (polo[0] == polo2.curPolo) {
										polo2.poloSlot = emptyPolos.members[polo[1]];
										polo2.poloID = polo[1];
									}
							for (polo in polos)
								polo.update(e); // to prevent code conflicts
						}
						curMixSection++;
					}
					if (isRecording) {
						var array = [];
						for (polo in emptyPolos) for (polo2 in polos) if (polo2.poloSlot == polo)
							array.push([polo2.curPolo, polo2.poloID]);
						mixData.sections.push(array);
					}
					for (polo in polos) {
						if (polo.enabled) {
							polo.playBeat(curSection);
						}
					}
				}
				beatElapsed += e;
			} else {
				beatElapsed = MusicInfo.curPos = 0;
				curSection = (curSection + 1) % 2;
			}
		}
	} else {
		beatElapsed = beforeBeatElapsed = curSection = 0;
		if (shouldStopRecordMode && !isPlayingMix && isRecording) {
			isRecording = shouldStopRecordMode = false;
			mixData.length = (beatLength * mixData.sections.length);
			mixData.sections.push(0);
			CoolUtil.openSubState(new CustomSubState("UIWindow", ["Save Mix", 960, 520, "MixSaveSubState", mixData]));
		}
	}
	
	if (isPlaying) {
		if (beforeBeatElapsed > 1) {
			var animIndice = Math.floor((beatElapsed/beatLength)*8);
			resetButton.animation.play("beat"+curSection+"_"+animIndice);
		} else {
			resetButton.animation.play("enabled");
		}
		resetButton.enabled = !isPlayingMix;
	} else {
		resetButton.enabled = false;
		resetButton.animation.play("disabled");
	}
	
	blinkElapsed += e;
	
	var canGlow = true;
	if (curHold != null) {
		var charPolo = curHold.polo;
		if (charPolo.poloSlot == null) {
			if (!isPlayingMix) for (polo in emptyPolos) {
				var color = FlxColor.GRAY;
				if (curHold.overlaps(polo) && curHold.y < bottomBarY && polo.enabled && canGlow) {
					if (FlxG.mouse.justReleased)
					{
						charPolo.poloSlot = polo;
						charPolo.poloID = emptyPolos.indexOf(polo); // only for deh tweens
					}		
					color = FlxColor.WHITE;
					canGlow = false;
				}
				polo.color = color;
			}
		}
		if (!curHold.holding)
			curHold = null;
	} else {
		for (polo in emptyPolos)
			polo.color = FlxColor.GRAY;
		for (icon in poloIcons.members) if(icon.holding)
		{
			curHold = icon;
			debugTrace("PoloIcon");
		}
	}
	
	for (polo in emptyPolos) {
		var needToEnable = true;
		for (polo2 in polos) {
			if (polo2.poloSlot == polo) {
				if (polo.enabled) polo.enabled = false;
				if (polo.tween != null) polo.tween.cancel();
				if (polo.timer != null) polo.timer.cancel();
				polo.y = polo.inactiveY;
				needToEnable = false;
			}
		}
		if (needToEnable && !polo.enabled) {
			polo.enabled = true;
			polo.timer = new FlxTimer().start(0.5 + (0.025 * emptyPolos.indexOf(polo)), () -> {
				polo.tween = FlxTween.tween(polo, {y: polo.activeY}, 0.5, {ease: FlxEase.backOut});
			});
		}
		if (blinkElapsed >= polo.blinkWait) {
			polo.playAnimation("blink");
			blinkElapsed = 0;
			polo.blinkWait = FlxG.random.int(1,5);
		}
	}
	
	for (polo in polos) 
		polo.input = !isPlayingMix;
	soloUpdate();
	
	for (b in [resetButton, recButton]) 
		b.visible = !isPlayingMix;
	
	bar.visible = isPlayingMix;
	recButton.enabled = !isPlayingMix;
	
	for (icon in poloIcons.members)
		icon.visible = icon.active = !isPlayingMix;
}