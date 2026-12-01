package erick.ui;

import flixel.input.keyboard.FlxKey;
import lime.system.Clipboard;
import openfl.events.KeyboardEvent;
import flixel.math.FlxRect;
import erick.ui.UIUtil;

using StringTools;

class UIInputBox extends FlxTypedSpriteGroup
{
	public static var selectedBox:UIInputBox;
	
	public var bg:FlxSprite;
	public var text:FlxText;
	
	public var value:String;
	public var def:String;
	
	public var typing:Bool = false;
	
	public var focusCallback:Void -> Void;
	public var unfocusCallback:Void -> Void;
    public var typeCallback:Void -> Void;
	
	override function new(X:Float = 0.0, Y:Float = 0.0, defValue:String = "", emptyText:String = "", Width:Float = 240.0, Height:Float = 50.0)
	{
		super(X,Y);
		
		var boxWidth = Math.floor(Width);
		var boxHeight = Math.floor(Height);

		value = defValue;
		def = emptyText;

		bg = new FlxSprite();
		UIUtil.roundedRectGraphic(bg, boxWidth, boxHeight, UIUtil.roundedSize);
		bg.color = UIUtil.mainColor;
		bg.flipY = true;
		add(bg);
		
		text = new FlxText().setFormat(UIUtil.font, 25, FlxColor.WHITE, "left");
		text.color = UIUtil.textColor;
		add(text);
		
		FlxG.stage.addEventListener('keyDown', onKeyDown, false, 1);

		FlxG.stage.window.onTextInput.add(onTextInput);
	}

	override function update(elapsed:Float)
	{
		if (FlxG.mouse.justReleased)
		{
			if (FlxG.mouse.overlaps(bg))
			{
				if (!typing) {
					typing = true;
					FlxG.stage.window.textInputEnabled = true;
					selectedBox = this;
					if (focusCallback != null)
						focusCallback();
					UIUtil.playSnd("click");
				}
			} else {
				if (typing) {
					typing = false;
					if (selectedBox == this) {
						FlxG.stage.window.textInputEnabled = false;
					}
					if (unfocusCallback != null)
						unfocusCallback();
				}
			}
		}
		text.text = value != "" ? value : def;
		text.alpha = (value != "" ? 1 : 0.5);
		alpha = FlxMath.lerp(alpha, typing ? 0.75 : 1, 0.1);
		var offset = Math.max(text.width - (bg.width - 20), 0);
		text.x = x + (20-offset);
		text.y = y + ((bg.height-text.height)/2);
		text.clipRect = FlxRect.get(offset, 0, width - 20, height);
		super.update(elapsed);
	}

	override function destroy()
	{
		FlxG.stage.removeEventListener('keyDown', onKeyDown, false);
		FlxG.stage.window.onTextInput.remove(onTextInput);	
		typing = false;
	
		super.destroy();
	}

	function onKeyDown(e:KeyboardEvent)
	{
		if (!typing)
			return;
		
		final key = e.keyCode;
		var toAdd = null;
	
		switch (key)
		{
			case FlxKey.SHIFT, FlxKey.CONTROL, FlxKey.BACKSLASH, FlxKey.ALT:
	
			case FlxKey.ENTER, FlxKey.ESCAPE:
				if (key == FlxKey.ENTER)
					UIUtil.playSnd("space");
				typing = false;
				FlxG.stage.window.textInputEnabled = false;
				if (unfocusCallback != null)
					unfocusCallback();
			
			case FlxKey.BACKSPACE:
				if (value != "") {
					value = value.substring(0, value.length-1);
					UIUtil.playSnd("del", 0.5, 0.5);
				}
				
			case FlxKey.DELETE:
				if (value != "") {
					value = value.substring(1, value.length);
					UIUtil.playSnd("del", 0.5, 0.5);
				}
				
			case FlxKey.SPACE:
				toAdd = ' ';
				
			default:
				if (e.ctrlKey && key == FlxKey.C)
					Clipboard.text = value;
				if (e.ctrlKey && key == FlxKey.V)
					onTextInput(Clipboard.text);
		}
	}

	function onTextInput(toAdd:String)
	{
		if (!typing)
			return;

		value = value + toAdd;
		if (toAdd == " ") 
			UIUtil.playSnd("space");
		else
			UIUtil.playSnd("key", 0.5, FlxG.random.float(0.70, 0.75));
		
		if (typeCallback != null)
			typeCallback(toAdd);
	}
}