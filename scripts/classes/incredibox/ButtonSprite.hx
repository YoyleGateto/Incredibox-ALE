package incredibox;

class ButtonSprite extends FlxSprite {
	public var size:Float = 1;
	public var hoverMult:Float = 1.1;
	public var func:Void -> Void;
	public var enabled:Bool = true;

	override function new(X:Float = 0.0,Y:Float = 0.0,Func:Void -> Void) {
		super(X,Y);
		func = Func;
	}
	
	override function update(elapsed:Float)
	{
		if (enabled) {
			var scale = FlxG.mouse.overlaps(this) ? size * hoverMult : size;
			this.scale.set(CoolUtil.fpsLerp(this.scale.x, scale, 0.1), CoolUtil.fpsLerp(this.scale.y, scale, 0.1));
			if (FlxG.mouse.justReleased && FlxG.mouse.overlaps(this) && func != null)
				func();
		} else {
			var scale = size;
			this.scale.set(CoolUtil.fpsLerp(this.scale.x, scale, 0.1), CoolUtil.fpsLerp(this.scale.y, scale, 0.1));
		}
		super.update(elapsed);
	}
}