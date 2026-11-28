package incredibox;

import incredibox.IncrediUtil;
import erick.Utils;

class MaterialButton extends FlxTypedSpriteGroup {
	public var hoverMult:Bool = 1.1;
	public var func:Void -> Void;
	public var enabled:Bool = true;
	public var col:FlxColor = FlxColor.WHITE;
	public var circ:FlxSprite;
	public var icon:FlxSprite;
	public var size(default, set):Float = 1;
	function set_size(v):Float
	{
		if (circ != null) {
			circ.scale.set(v, v);
			circ.updateHitbox();
		}
		if (icon != null) {
			icon.scale.set(v*0.75, v*0.75);
			icon.updateHitbox();
		}
		return v;
	}
	
	override function new(X:Float = 0.0,Y:Float = 0.0,Icon:String,Func:Void -> Void) {
		super(X,Y);
		circ = new FlxSprite().loadGraphic(Paths.image("ui/buttons/material/base"));
		add(circ);
		icon = new FlxSprite().loadGraphic(Paths.image("ui/buttons/material/"+Icon));
		add(icon);
		func = Func;
		size = 1;
		col = IncrediUtil.getMetadata().materialColor;
	}
	
	public function setSize(size) {
		this.size = size;
	}
	
	override function update(elapsed:Float)
	{
		var f = enabled ? ((FlxG.mouse.overlaps(circ) && (!CoolVars.touch || FlxG.mouse.pressed)) ? -32 : 0) : 0;
		circ.color = Utils.adjustColorBrightness(col, f);
		if (enabled)
			if (FlxG.mouse.justReleased && FlxG.mouse.overlaps(circ) && func != null)
				func();
		icon.x = x + (circ.width - icon.width)/2;
		icon.y = y + (circ.height - icon.width)/2;
		super.update(elapsed);
	}
}