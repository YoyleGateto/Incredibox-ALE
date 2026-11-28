package gato.ui;

import flixel.group.FlxTypedGroup;
import gato.ui.UIVars;
import gato.GatoUtil;

class UITopBarMenu extends scripting.haxe.ScriptedFlxSpriteGroup
{
	var boxHeight:Int;
	var roundedSize:Int;
	
	public var bg:FlxSprite;
	public var textGroup:Array<FlxText> = [];
	public var textSprGroup:Array<FlxSprite> = [];
	
	public var data = null;
	
	public var buttonCallback = null;
	
	override public function new(?X:Float, Y:Float, ?Data:Array<Dynamic>, ?Width:Float)
	{
		super(X ?? 0, Y ?? 0);
		
		if (Data != null)
			data = Data;
		
		boxHeight = 50 * data.length;
		boxWidth = Math.floor(Width ?? 320);
		
		bg = new FlxSprite();
		bg.updateHitbox();
		GatoUtil.roundedRectGraphic(bg, boxWidth, boxHeight, [10, 10, UIVars.roundedSize, UIVars.roundedSize], FlxColor.WHITE, !UIVars.basicGraphic, !UIVars.basicGraphic ? 3 : 0);
		bg.color = UIVars.mainColor;
		add(bg);
		
		if (data != null)
			for (thing in data) {
				var text = new FlxText().setFormat(UIVars.font, 25, FlxColor.WHITE, "left");
				text.color = UIVars.textColor;
				text.text = thing.name;
				textGroup.push(text);
				add(text);
				var bg = new FlxSprite();
				GatoUtil.roundedRectGraphic(bg, boxWidth-25, text.height+10, text.height/2, FlxColor.GRAY);
				textSprGroup.push(bg);
				insert(members.indexOf(text),bg);
			}
	}

	override function update(?elapsed)
	{
		var height = 0;
		for (i=>text in textGroup) {
			text.x = x + 20;
			text.y = y + ((50-text.height)/2) + height;
			if (textSprGroup[i] != null) {
				var bg = textSprGroup[i];
				bg.x = text.x-5;
				bg.y = text.y-5;
				bg.alpha = CoolUtil.fpsLerp(FlxG.mouse.overlaps(bg) ? 0.25 : 0, 0.15);
				if (FlxG.mouse.overlaps(bg) && FlxG.mouse.justReleased) {
					if(data[i].callback != null)
						data[i].callback();
					if (buttonCallback != null)
						buttonCallback();
				}
			}
			height += 50;
		}
		super.update(elapsed);
	}

	override function destroy()
	{
		super.destroy();
	}
}