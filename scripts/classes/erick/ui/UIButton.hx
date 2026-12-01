package erick.ui;

import flixel.math.FlxMath;
import erick.ui.UIUtil;

class UIButton extends FlxTypedSpriteGroup
{
	public var bg:FlxSprite;
	public var text:FlxText;
	
	public var callback:Void -> Void;
	
	public function new(X:Float = 0.0, Y:Float = 0.0, Text:String = "", ?Callback:Void -> Void, Width:Float = 240.0, Height:Float = 50.0)
	{
		super(X, Y);
		
		if (Callback != null)
			callback = Callback;
		
		var boxWidth = Math.floor(Width);
		var boxHeight = Math.floor(Height);
		
		bg = new FlxSprite().makeGraphic(boxWidth, boxHeight, FlxColor.TRANSPARENT);
		UIUtil.roundedRectGraphic(bg, boxWidth, boxHeight, UIUtil.roundedSize);
		bg.color = UIUtil.mainColor;
		add(bg);
		
		text = new FlxText().setFormat(UIUtil.font, 25, FlxColor.WHITE, "left");
		text.color = UIUtil.textColor;
		text.text = Text;
		add(text);
	}

	override function update(elapsed:Float)
	{
		if (FlxG.mouse.justReleased && FlxG.mouse.overlaps(bg))
		{
			alpha = 0.5;
			if (callback != null)
				callback();
			UIUtil.playSnd("click");
		}
		alpha = FlxMath.lerp(alpha, FlxG.mouse.overlaps(bg) ? 0.75 : 1, 0.1);
		bg.alpha = alpha;
		text.x = x + ((bg.width-text.width)/2);
		text.y = y + ((bg.height-text.height)/2);
		super.update(elapsed);
	}
}