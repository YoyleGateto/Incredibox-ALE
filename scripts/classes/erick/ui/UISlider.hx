package erick.ui;

import flixel.math.FlxMath;
import erick.ui.UIUtil;

class UISlider extends FlxTypedSpriteGroup
{
	public var bg:FlxSprite;
	public var slide:FlxSprite;
	
	var holdingSlide:Bool = false;
	public var holding(get,never):Bool;
	function get_holding() {
		return holdingSlide;
	} // read only
	
	public var value:OneOfTwo<Int, Float>;
	
	var minVal:OneOfTwo<Int, Float>;	
	var maxVal:OneOfTwo<Int, Float>;
	
	public var holdCallback:Void -> Void;
	public var releaseCallback:Void -> Void;
	
	public var floor:Bool = false;
	
	override function new(X:Float = 0.0, Y:Float = 0.0, Value:Float = 2, Min:Float = 0, Max:Float = 5, Width:Float = 240.0)
	{
		super(X, Y);
		
		value = Value;
		minVal = Min;
		maxVal = Max;
		
		var boxWidth = Math.floor(Width);
		
		bg = new FlxSprite();
		UIUtil.roundedRectGraphic(bg, boxWidth, 25, UIUtil.roundedSize);
		bg.color = UIUtil.mainColor;
		add(bg);
		
		slide = new FlxSprite();
		UIUtil.roundedRectGraphic(slide, 25, 50, UIUtil.roundedSize/2);
		slide.color = UIUtil.textColor;
		add(slide);
	}

	override function update(elapsed:Float)
	{
		if (FlxG.mouse.justPressed && FlxG.mouse.overlaps(slide))
		{
			holdingSlide = true;
			if (holdCallback != null)
				holdCallback();
			UIUtil.playSnd("click");
		}
		slide.scale.set(FlxMath.lerp(slide.scale.x, (FlxG.mouse.overlaps(slide) || holdingSlide) ? 1.2 : 1, 0.1),FlxMath.lerp(slide.scale.y, (FlxG.mouse.overlaps(slide) || holdingSlide) ? 1.2 : 1, 0.1));
		if (!holdingSlide) {
			slide.x = x + FlxMath.lerp(0, bg.width-25, UIUtil.inverseLerp(minVal, maxVal, value));
		} else {
			slide.x = Math.min(Math.max(FlxG.mouse.x, x), x + (bg.width-25));
			value = FlxMath.lerp(minVal, maxVal, UIUtil.inverseLerp(0, (bg.width-25), slide.x - x));
			if (floor) value = Math.floor(value);
			if (!FlxG.mouse.pressed) {
				if (releaseCallback != null)
					releaseCallback();
				holdingSlide = false; 
			}
		}
		slide.y = y + ((bg.height-slide.height)/2);
		super.update(elapsed);
	}
}