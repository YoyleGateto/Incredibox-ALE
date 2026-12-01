package erick;

import flixel.util.FlxSave;
import haxe.ds.StringMap;
import flixel.util.FlxSpriteUtil;
import flixel.util.FlxGradient;

class Utils {
	public static function takeScreenshot(?fileName:String)
	{
		if (!FileSystem.exists("screenshots"))
	        FileSystem.createDirectory("screenshots");
	    
	    var width = FlxG.stage.stageWidth;
	    var height = FlxG.stage.stageHeight;
	    
	    var bitmap = new BitmapData(width, height, true, FlxColor.BLACK);
		bitmap.draw(FlxG.stage);
	    var byteArray = bitmap.encode(bitmap.rect, new openfl.display.PNGEncoderOptions());
	    File.saveBytes("screenshots/" + (fileName ?? ("Screenshot_" + Date.now().toString().replace(":", "-").replace("-", "_") + ".png")), byteArray);
	}
	
	public static function inverseLerp(a, b, x) {
		return (x-a) / (b-a);
    }
    
    static function adjust(c:Int, f:Float):Int
        return f > 0 ? Std.int(c + (255 - c) * f) : Std.int(c * (1 + f));
	
	public static function adjustColorBrightness(color:FlxColor, factor:Float) { // me lo prestas ale? :3
        var f = factor / 100;

        return FlxColor.fromRGB(adjust(color >> 16 & 0xFF, f), adjust(color >> 8 & 0xFF, f), adjust(color & 0xFF, f));
    }
    
    public static function roundedRectGraphic(spr, width:Int, height:Int, ?roundSize:OneOfTwo<Int, Array> = 0, ?color:FlxColor = FlxColor.WHITE)
    {
    	spr.makeGraphic(width, height, FlxColor.TRANSPARENT);
        if (roundSize[0] == null)
        	FlxSpriteUtil.drawRoundRect(spr, t/2, t/2, width-t, height-t, roundSize, roundSize, color);
        else
        	FlxSpriteUtil.drawRoundRectComplex(spr, t/2, t/2,width-t, height-t, roundSize[0], roundSize[1], roundSize[2], roundSize[3], color);
    }
	
	public static function playSound(path, ?force = false) {
		var sound = FlxG.sound.load(Paths.sound(path));
		sound.play(force);
		return sound;
	}
	
	static var musicID:String = "";
	public static function playMusic(path, ?volume = 1, ?loop = false, ?force = false) if (musicID != path || force) {
		if (FlxG.sound.music != null) FlxG.sound.music.stop();
		FlxG.sound.playMusic(Paths.music(path), volume, loop);
		musicID = path;
		return musicID;
	}
	
	public static function reverseMin(v, max) {
		if(v > max) {
			return max + (max - v);
		} else {
			return v;
		}
	}
	
	public static function reverseMax(v, min) {
		if(v < max) {
			return min + (v - min);
		} else {
			return v;
		}
	}
	
	public static function getFramerate() {
		return Math.floor(FlxG.rawElapsed == 0 ? 30 : (1 / FlxG.rawElapsed));
	}
	
	public static function durationByFrames(fps, frames) {
		return (1 / fps) * frames;
	}
	
	public static function getColorFromRGBArray(c) {
		return FlxColor.fromRGB(c[0], c[1], c[2]);
	}
	
	static var saves:StringMap = new StringMap();
	public static function getSave(name) {
		if (saves.exists(name)) {
			return saves.get(name);
		} else {
			var save = new FlxSave();
			save.bind(name);
			saves.set(name, save);
			return save;
		}
	}
}