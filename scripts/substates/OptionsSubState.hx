import incredibox.OptionText;
import incredibox.IncrediUtil;
import flixel.util.FlxAxes;

var IncrediSave = IncrediUtil.getSave();

var list:FlxTypedGroup<OptionText> = [
	new OptionText("[ VISUAL ]"),
	new OptionText("Dark Mode", "bool", null, IncrediSave.data, "darkMode"),
	new OptionText("Camera Bops", "bool", null, IncrediSave.data, "camBop"),
	new OptionText("Camera Mouse Offset", "bool", null, IncrediSave.data, "camMouseMovement"),
];

var substateCam:FlxCamera = new FlxCamera();
var alphaTween:FlxTween;

var realListFunny:FlxTypedGroup<OptionText> = [];

var curSelected:Int = 0;

function onCreate() {
	
	FlxG.state.persistentUpdate = !(FlxG.state.persistentDraw = true);
	
	FlxG.cameras.add(substateCam, false).bgColor = 0x88000000;
	substateCam.alpha = 0;
	alphaTween = FlxTween.tween(substateCam, {alpha: 1}, 0.5, {ease: FlxEase.sineOut});
	
	for (i=>text in list) {
		if (text.type == "int" || text.type == "float" || text.type == "string" || text.type == "bool" || text.func != null) realListFunny.push(text);
		text.scrollFactor.x = 0;
		text.cameras = [substateCam];
		add(text);
	}
	
	MobileAPI.createButtons(FlxG.width - 300, FlxG.height - 200, [{label: 'A', keys: ClientPrefs.controls.ui.accept}, {label: 'B', keys: ClientPrefs.controls.ui.back}], null, true);
	
	MobileAPI.createButtons(100, FlxG.height - 300, [
		{label: 'R', keys: ClientPrefs.controls.ui.right},
		{label: 'D', keys: ClientPrefs.controls.ui.down},
		{label: 'L', keys: ClientPrefs.controls.ui.left},
		{label: 'U', keys: ClientPrefs.controls.ui.up},
	], null, true);
	
}

function onUpdate() {

	var sel = realListFunny[curSelected];
	
	substateCam.follow(sel, null, 0.32);
	
	for (i=>text in list) {
		text.update();
		if (text.type == "int" || text.type == "float" || text.type == "string" || text.type == "bool" || text.func != null) {
			var x = 75 + ((curSelected+1) == i ? 25 : 0);
			text.x = FlxMath.lerp(text.x, x, 0.32);
		} else text.screenCenter(FlxAxes.X);
		text.y = 30 + (50*i);
	}
	
	for (i=>text in realListFunny) text.color = (i == curSelected) ? FlxColor.WHITE : FlxColor.GRAY;
	
	if (Controls.UI_UP_P)
		changeSelection(-1);
	
	if (Controls.UI_DOWN_P)
		changeSelection(1);
	
	if (sel.type == "int" || sel.type == "float" || sel.type == "string") {
		if (Controls.UI_LEFT_P)
			sel.stepNum(-1);
		if (Controls.UI_RIGHT_P)
			sel.stepNum(1);
	}
			
	if ((Controls.UI_LEFT_P || Controls.UI_RIGHT_P) && sel.type == "bool")
		sel.swapBool();
		
	if (Controls.ACCEPT && sel.type != "int" && sel.type != "float" && sel.type != "string" && sel.func != null)
		sel.func();
		
	if (Controls.BACK) {
		IncrediSave.flush();
		alphaTween.cancel();
		substateCam.alpha = 0;
		close();
	}
	
}

function changeSelection(number:Int = 0){
	curSelected = FlxMath.wrap(curSelected + number, 0, realListFunny.length-1);
}

function onDestroy()
{
    MobileAPI.destroyButtons(true);
    MobileAPI.toggleButtons(false, true);
}