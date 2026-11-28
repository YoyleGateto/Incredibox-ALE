package gato.ui;

import flixel.math.FlxMath;
import gato.ui.UIVars;
import gato.GatoUtil;

class UIButton extends scripting.haxe.ScriptedFlxSpriteGroup
{
	var boxWidth:Int;
	var boxHeight:Int;
	
	public var bg:FlxSprite;
	public var text:FlxText;
	
	var roundedSize = 0;
	
	public var callback = null;
	
	public function new(?X:Float, ?Y:Float, ?Width:Float, ?Height:Float, ?Text:String, ?Callback)
	{
		super(X,Y);
		
		if (Callback != null)
			callback = Callback;
		
		boxWidth = Math.floor(Width ?? 240);
		boxHeight = Math.floor(Height ?? 50);
		
		bg = new FlxSprite().makeGraphic(boxWidth, boxHeight, FlxColor.TRANSPARENT);
		GatoUtil.roundedRectGraphic(bg, boxWidth, boxHeight, UIVars.roundedSize, FlxColor.WHITE, !UIVars.basicGraphic, !UIVars.basicGraphic ? 3 : 0);
		bg.color = UIVars.mainColor;
		add(bg);
		
		text = new FlxText().setFormat(UIVars.font, 25, FlxColor.WHITE, "left");
		text.color = UIVars.textColor;
		text.text = Text ?? "";
		add(text);
	}

	override function update(?elapsed)
	{
		if (FlxG.mouse.justReleased && FlxG.mouse.overlaps(bg))
		{
			alpha = 0.5;
			if (callback != null)
				callback();
			if(UIVars.useSnd)
				UIVars.snd.click.play(true);
		}
		alpha = FlxMath.lerp(alpha, FlxG.mouse.overlaps(bg) ? 0.75 : 1, 0.1);
		bg.alpha = alpha;
		text.x = x + ((bg.width-text.width)/2);
		text.y = y + ((bg.height-text.height)/2);
		super.update(elapsed);
	}
}