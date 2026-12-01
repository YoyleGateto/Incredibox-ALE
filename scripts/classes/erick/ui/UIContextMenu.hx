package erick.ui;

import flixel.group.FlxTypedGroup;
import erick.ui.UIUtil;

class UIContextMenu extends FlxTypedSpriteGroup
{
	public var block:Bool = false;
	
	public var bg:FlxSprite;
	public var textGroup:Array<FlxText> = [];
	public var textSprGroup:Array<FlxSprite> = [];
	
	public var data:Array<Dynamic>;
	
	public var buttonCallback:Void -> Void;
	
	override function new(X:Float = 0.0, Y:Float = 0.0, Data:Array<Dynamic>, Width:Float = 320.0)
	{
		super(X, Y);
		
		data = Data;
		
		var boxHeight = 50 * data.length;
		var boxWidth = Math.floor(Width);
		
		bg = new FlxSprite();
		bg.updateHitbox();
		UIUtil.roundedRectGraphic(bg, boxWidth, boxHeight, [10, 10, UIUtil.roundedSize, UIUtil.roundedSize]);
		bg.color = UIUtil.mainColor;
		add(bg);
		
		if (data != null)
			for (thing in data) {
				var text = new FlxText().setFormat(UIUtil.font, 25, FlxColor.WHITE, "left");
				text.color = UIUtil.textColor;
				text.text = thing.name;
				textGroup.push(text);
				add(text);
				var bg = new FlxSprite();
				UIUtil.roundedRectGraphic(bg, boxWidth-25, text.height+10, text.height/2, FlxColor.GRAY);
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
				if (!block && FlxG.mouse.overlaps(bg) && FlxG.mouse.justReleased) {
					if(data[i].callback != null)
						data[i].callback();
					if (buttonCallback != null)
						buttonCallback();
					UIUtil.playSnd("click");
				}
			}
			height += 50;
		}
		super.update(elapsed);
	}
}