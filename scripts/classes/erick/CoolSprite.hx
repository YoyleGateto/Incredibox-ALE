package erick;

import haxe.ds.StringMap;
import flixel.math.FlxPoint;

class CoolSprite extends FlxSprite {
	var animOffsets:StringMap = new StringMap();
	
	public function addOffset(Name:String, X:Float = 0.0, Y:Float = 0.0) {
		animOffsets.set(Name, FlxPoint.get(X, Y));
	}
	
	public function resetOffsets() {
		animOffsets.clear();
	}
	
	override function new(X:Float = 0.0, Y:Float = 0.0, ?Path:String) {
		super(X, Y);
		if (Path != null) {
			loadSprite(Path);
		}
	}
	
	public function loadSprite(Path:String, ?Animated:Bool, GridWidth:Int = 0, GridHeight:Int = 0) {
		super.loadGraphic(Paths.image(Path), Animated ?? false, GridWidth, GridHeight);
	}
	
	public function loadAtlas(Path:String) {
		frames = Paths.getAtlas(Path);
	}
	
	public function addAnimation(Name:String, Prefix:String, Fps:Int = 24, ?Loop:Bool, ?Indices:Array<Int>) {
		if (Indices != null && Indices.length > 0)
			animation.addByIndices(Name, Prefix, Indices, null, Fps, Loop ?? false);
		else
			animation.addByPrefix(Name, Prefix, Fps, Loop ?? false);
	}
	
	public function playAnimation(Name:String, ?Force:Bool) {
		animation.play(Name, Force ?? false);
		applyOffset();
	}
	
	public function getAnimOffset() {
        return animOffsets.get(animation.name) ?? FlxPoint.get(0,0);
	}
	
    public function applyOffset(?Base) {
        var pos = Base ?? getAnimOffset();

        var sx = pos.x ?? 0;
        var sy = pos.y ?? 0;
        
        offset.x = sx * Math.abs(scale.x);
        offset.y = sy * Math.abs(scale.y);
    }
}