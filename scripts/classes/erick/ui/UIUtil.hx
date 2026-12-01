package erick.ui;

import flixel.util.FlxSpriteUtil;
import flixel.util.FlxGradient;

class UIUtil {
	public static var font = Paths.font("vcr.ttf");
	public static var mainColor:FlxColor = 0xFF444444;
	public static var textColor:FlxColor = 0xFFFFFFFF;
	public static var roundedSize:Int = 25;
	public static var sounds:Bool = true;
	public static var removeDetails:Bool = false;
	
	public static var sndMap:StringMap<FlxSound> = [
		"key" => FlxG.sound.load(Paths.sound("erickUI/key_down")),
		"space" => FlxG.sound.load(Paths.sound("erickUI/key_space")),
		"del" => FlxG.sound.load(Paths.sound("erickUI/key_delete")),
		"contextOpen" => FlxG.sound.load(Paths.sound("erickUI/context_open")),
		"contextClose" => FlxG.sound.load(Paths.sound("erickUI/context_close")),
		"click" => FlxG.sound.load(Paths.sound("erickUI/click")),
		"popup" => FlxG.sound.load(Paths.sound("erickUI/popup"))
	];
	
	public static function playSnd(id:String, ?vol:Float, ?pitch:Float)
	{
		if (sndMap.exists(id) && sndMap.get(id) != null && sounds)
		{
			var snd = sndMap.get(id);
			snd.pitch = pitch ?? 1;
			snd.volume = vol ?? 0.5;
			snd.play(true);
		}
	}
	
	public static function inverseLerp(a, b, x)
	{
		return (x-a) / (b-a);
    }
	
	public static function adjustColorBrightness(color:FlxColor, factor:Float)
	{ // me lo prestas ale? :3
        var f = factor / 100;

        function adjust(c:Int, f:Float):Int
            return f > 0 ? Std.int(c + (255 - c) * f) : Std.int(c * (1 + f));

        return FlxColor.fromRGB(adjust(color >> 16 & 0xFF, f), adjust(color >> 8 & 0xFF, f), adjust(color & 0xFF, f));
    }
    
    public static function roundedRectGraphic(spr:FlxSprite, width:Int, height:Int, roundSize:OneOfTwo<Int, Array<Int>> = 0, color:FlxColor = FlxColor.WHITE, useGradient:Bool = true, outlineSize:Int = 3, outlineColor:FlxColor = FlxColor.GRAY)
    {
    	var line = outlineSize > 0 ? {
	        thickness: outlineSize,
	        color: outlineColor,
		} : null;
		var t = line != null ? (line.thickness ?? 0) : 0;
    	var gradient = FlxGradient.createGradientFlxSprite(width, height, [color, adjustColorBrightness(color, -50)], 1, 90);
    	spr.makeGraphic(width, height, FlxColor.TRANSPARENT);
        if (roundSize is Array)
        	FlxSpriteUtil.drawRoundRectComplex(spr, t/2, t/2,width-t, height-t, roundSize[0], roundSize[1], roundSize[2], roundSize[3], color);
        else
        	FlxSpriteUtil.drawRoundRect(spr, t/2, t/2, width-t, height-t, roundSize, roundSize, color);
        
        if(!removeDetails)
        {
	        if (useGradient)
	        	FlxSpriteUtil.alphaMask(spr, gradient.pixels, spr.pixels);
	        if (line != null) {
		        if (roundSize is Array)
		        	FlxSpriteUtil.drawRoundRectComplex(spr, t/2, t/2,width-t, height-t, roundSize[0], roundSize[1], roundSize[2], roundSize[3], FlxColor.TRANSPARENT, line);
				else
					FlxSpriteUtil.drawRoundRect(spr, t/2, t/2, width-t, height-t, roundSize, roundSize, FlxColor.TRANSPARENT, line);
	        }
        }
    }
}