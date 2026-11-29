package incredibox;

import flixel.math.FlxPoint;
import incredibox.Polo;

class PoloIcon extends FlxSprite {
	public var basePos:FlxPoint = FlxPoint.get(0,0);
	public var polo(default, set):Polo;
	function set_polo(val:Polo):Polo
	{
		loadGraphic(Paths.image("icons/" + val.icon));
		polo = val;
		return val;
	}
	public var holding:Bool = false;
	var tween:FlxTween;
	
	override function new(X:Float = 0.0, Y:Float = 0.0, Polo:Polo) {
		super(X, Y);
		basePos.set(X, Y);
		polo = Polo;
	}
	
	override function update(?elapsed) {
		if (polo.enabled) {
			x = basePos.x;
			y = basePos.y;
			color = 0xFFAAAAAA;
			alpha = 0.5;
			holding = false;
			return;
		} else {
			color = FlxColor.WHITE;
			alpha = 1;
		}
		if (holding)  {
			x = FlxG.mouse.x-35;
			y = FlxG.mouse.y-35;
			if (!FlxG.mouse.pressed) {
				tween = FlxTween.tween(this, {x: basePos.x, y: basePos.y}, 0.25, {ease: FlxEase.expoOut});
				holding = false;
			}
		} else {
			if (FlxG.mouse.justPressed && FlxG.mouse.overlaps(this)) {
				holding = true;
				if (tween != null) tween.cancel();
			}
		}
		super.update(elapsed);
	}
}