package erick.ui;

import flixel.math.FlxMath;
import erick.ui.UIUtil;

class UICheckbox extends FlxTypedSpriteGroup
{
	public var bg:FlxSprite;
	public var ch:FlxSprite;
	public var text:FlxText;
	
	public var value = false;
	public var callback:Void -> Void;
	
	override function new(X:Float = 0.0, Y:Float = 0.0, Label:String = "", Value:Bool = false)
	{
		super(X, Y);
		
		value = Value;
		
		bg = new FlxSprite();
		UIUtil.roundedRectGraphic(bg, 50, 50, UIUtil.roundedSize);
		bg.color = UIUtil.mainColor;
		add(bg);
		
		text = new FlxText().setFormat(UIUtil.font, 25, FlxColor.WHITE, "left");
		text.color = UIUtil.textColor;
		text.text = Label;
		add(text);
		
		ch = new FlxSprite();
		UIUtil.roundedRectGraphic(ch, 25, 25, UIUtil.roundedSize/2);
		ch.color = UIUtil.textColor;
		add(ch);
	}

	override function update(elapsed:Floay)
	{
		if (FlxG.mouse.justReleased && FlxG.mouse.overlaps(bg))
		{
			alpha = 0.5;
			if (callback != null)
				callback();
			value = !value;
			UIUtil.playSnd("click");
		}
		alpha = FlxMath.lerp(alpha, FlxG.mouse.overlaps(bg) ? 0.75 : 1, 0.1);
		text.alpha = bg.alpha = alpha;
		text.x = x + 60;
		text.y = y + ((bg.height-text.height)/2);
		ch.x = x + ((bg.width-ch.width)/2);
		ch.y = y + ((bg.height-ch.height)/2);
		ch.visible = value;
		super.update(elapsed);
	}
}