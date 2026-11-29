package erick;

import haxe.ds.StringMap;
import flixel.math.FlxPoint;

class CoolSprite extends FlxSprite {
	public var globalOffset:FlxPoint = FlxPoint.get(0, 0);
	var animOffsets:StringMap = new StringMap();
	
	public function addOffset(Name:String, X:Float = 0.0, Y:Float = 0.0) {
		animOffsets.set(Name, {x: X, y: Y});
	}
	
	public function resetOffsets() {
		animOffsets.clear();
		globalOffset.set(0, 0);
	}
	
	override function new(X:Float = 0.0, Y:Float = 0.0, ?Path:String) {
		super(X ?? 0, Y ?? 0);
		if (Path != null)
			loadSprite(Path);
		animation.callback = (a, b, c) -> applyOffset();
	}
	
	public function loadSprite(ImagePath:String, Animated:Bool = false, GridWidth:Int = 0, GridHeight:Int = 0) {
		loadGraphic(Paths.image(ImagePath), Animated, GridWidth, GridHeight);
		return this;
	}
	
	public function loadAtlas(AtlasPath:String) {
		frames = Paths.getAtlas(AtlasPath) ?? Paths.getAnimateAtlas(AtlasPath);
		return this;
	}
	
	public function addAnimation(Name:String, Prefix:String, Fps:Int = 24, Loop:Bool = false, ?Indices:Array<Int>) {
		if (Indices != null && Indices.length > 0)
			animation.addByIndices(Name, Prefix, Indices, null, Fps, Loop);
		else
			animation.addByPrefix(Name, Prefix, Fps, Loop);
	}
	
	public function playAnimation(Name:String, Force:Bool = false) {
		animation.play(Name, Force);
	}
	
	public function getAnimOffset() {
        return animOffsets.get(animation.name) ?? {x: 0, y: 0};
	}
	
    public function applyOffset(?Base:Dynamic) {
        var pos = Base ?? getAnimOffset();

        var sx = (pos.x ?? 0) * scale.x;
        var sy = (pos.y ?? 0) * scale.y;
        
        sx += globalOffset.x;
        sy += globalOffset.y;
        
        offset.x = sx;
        offset.y = sy;
    }
    
    override function updateHitbox()
    {
    	super.updateHitbox();
  	  if (globalOffset.x != offset.x || globalOffset.y != offset.y)
   	 {
	    	globalOffset.set(offset.x, offset.y);
	    	applyOffset();
        }
    }
    
    override function update(elapsed:Float)
    {
    	super.update(elapsed);
    }
    
    override function destroy()
    {
    	super.destroy();
    	globalOffset.put();
    	animOffsets.clear();
    }
}