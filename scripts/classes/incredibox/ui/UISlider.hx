package gato.ui;

import flixel.math.FlxMath;
import gato.GatoUtil;
import gato.ui.UIVars;

class UISlider extends scripting.haxe.ScriptedFlxSpriteGroup
{
	public var bg:FlxSprite;
	public var slide:FlxSprite;
	
	var holdingSlide:Bool = false;
	public var holding(get,never):Bool;
	function get_holding() {
		return holdingSlide;
	}
	
	public var value = 0;
	
	var roundedSize = 0;
	
	var boxWidth = 0;
	
	var minVal = 0;
	
	var maxVal = 100;
	
	public var holdCallback = null;
	public var releaseCallback = null;
	
	public var floor = false;
	
	public function new(?X:Float, ?Y:Float, ?Width:Float, ?Value:Float, ?Min:Float, ?Max:Float)
	{
		super(X,Y);
		
		value = Value ?? 0;
		minVal = Min ?? 0;
		maxVal = Max ?? 100;
		boxWidth = Math.floor(Width ?? 300);
		
		bg = new FlxSprite();
		GatoUtil.roundedRectGraphic(bg, boxWidth, 25, UIVars.roundedSize, FlxColor.WHITE, !UIVars.basicGraphic, !UIVars.basicGraphic ? 3 : 0);
		bg.color = UIVars.mainColor;
		add(bg);
		
		slide = new FlxSprite();
		GatoUtil.roundedRectGraphic(slide, 25, 50, UIVars.roundedSize/2, FlxColor.WHITE, !UIVars.basicGraphic, !UIVars.basicGraphic ? 3 : 0);
		slide.color = UIVars.textColor;
		add(slide);
	}

	override function update(?elapsed)
	{
		if (FlxG.mouse.justPressed && FlxG.mouse.overlaps(slide))
		{
			holdingSlide = true;
			if (holdCallback != null)
				holdCallback();
			if(UIVars.useSnd)
				UIVars.snd.click.play(true);
		}
		slide.scale.set(FlxMath.lerp(slide.scale.x, (FlxG.mouse.overlaps(slide) || holdingSlide) ? 1.2 : 1, 0.1),FlxMath.lerp(slide.scale.y, (FlxG.mouse.overlaps(slide) || holdingSlide) ? 1.2 : 1, 0.1));
		if (!holdingSlide) {
			slide.x = x + FlxMath.lerp(0, bg.width-25, GatoUtil.inverseLerp(minVal, maxVal, value));
		} else {
			slide.x = Math.min(Math.max(FlxG.mouse.x, x), x + (bg.width-25));
			value = FlxMath.lerp(minVal, maxVal, GatoUtil.inverseLerp(0, (bg.width-25), slide.x - x));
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