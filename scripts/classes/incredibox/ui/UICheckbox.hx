package gato.ui;

import flixel.math.FlxMath;
import gato.GatoUtil;
import gato.ui.UIVars;

class UICheckbox extends scripting.haxe.ScriptedFlxSpriteGroup
{
	public var bg:FlxSprite;
	public var text:FlxText;
	
	public var value = false;
	
	var roundedSize = 0;
	
	public var callback = null;
	
	public function new(?X:Float, ?Y:Float, ?Label:String, ?Value:Float, ?RoundSize:Int)
	{
		super(X,Y);
		
		value = Value ?? false;
		
		bg = new FlxSprite();
		GatoUtil.roundedRectGraphic(bg, 50, 50, UIVars.roundedSize, FlxColor.WHITE, !UIVars.basicGraphic, !UIVars.basicGraphic ? 3 : 0);
		bg.color = UIVars.mainColor;
		add(bg);
		
		text = new FlxText().setFormat(UIVars.font, 25, FlxColor.WHITE, "left");
		text.color = UIVars.textColor;
		text.text = Label ?? "";
		add(text);
		
		ch = new FlxSprite();
		GatoUtil.roundedRectGraphic(ch, 25, 25, UIVars.roundedSize/2, FlxColor.WHITE, !UIVars.basicGraphic, !UIVars.basicGraphic ? 3 : 0);
		ch.color = UIVars.textColor;
		add(ch);
	}

	override function update(?elapsed)
	{
		if (FlxG.mouse.justReleased && FlxG.mouse.overlaps(bg))
		{
			alpha = 0.5;
			if (callback != null)
				callback();
			value = !value;
			if(UIVars.useSnd)
				UIVars.snd.click.play(true);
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