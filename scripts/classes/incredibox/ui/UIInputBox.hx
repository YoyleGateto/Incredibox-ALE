package gato.ui;

import flixel.input.keyboard.FlxKey;
import lime.system.Clipboard;
import openfl.events.KeyboardEvent;
import flixel.math.FlxRect;
import gato.ui.UIVars;
import gato.GatoUtil;

using StringTools;

class UIInputBox extends scripting.haxe.ScriptedFlxSpriteGroup
{
	public static var curObj = null;
	
	var boxWidth:Int;
	var boxHeight:Int;
	
	public var bg:FlxSprite;
	public var text:FlxText;
	
	public var value = "";
	public var def = "";
	
	public var typing:Bool = false;
	
	var roundedSize = 0;
	
	public var focusCallback:Null;
	public var unfocusCallback:Null;
    public var typeCallback:Null;
	
	public function new(?X:Float, ?Y:Float, ?Width:Float, ?Height:Float, ?defValue:String, ?emptyText:String)
	{
		UIVars.snd.del.pitch = 0.75;
		
		super(X,Y);
		
		boxWidth = Math.floor(Width ?? 320);
		boxHeight = Math.floor(Height ?? 50);

		value = defValue ?? "";
		def = emptyText ?? "";

		bg = new FlxSprite().makeGraphic(boxWidth, boxHeight, FlxColor.TRANSPARENT);
		GatoUtil.roundedRectGraphic(bg, boxWidth, boxHeight, UIVars.roundedSize, FlxColor.WHITE, !UIVars.basicGraphic, !UIVars.basicGraphic ? 3 : 0);
		bg.color = UIVars.mainColor;
		bg.flipY = true;
		add(bg);
		
		text = new FlxText().setFormat(UIVars.font, 25, FlxColor.WHITE, "left");
		text.color = UIVars.textColor;
		add(text);
		
		FlxG.stage.addEventListener('keyDown', onKeyDown, false, 1);

		FlxG.stage.window.onTextInput.add(onTextInput);
	}

	override function update(?elapsed)
	{
		if (FlxG.mouse.justReleased)
		{
			if (FlxG.mouse.overlaps(bg))
			{
				if (!typing) {
					typing = true;
					FlxG.stage.window.textInputEnabled = true;
					curObj = super;
					if (focusCallback != null)
						focusCallback();
					UIVars.snd.click.play(true);
				}
			} else {
				if (typing) {
					typing = false;
					if (curObj == super) {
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
					if(UIVars.useSnd)
						UIVars.snd.space.play(true);
				typing = false;
				FlxG.stage.window.textInputEnabled = false;
				if (unfocusCallback != null)
					unfocusCallback();
			
			case FlxKey.BACKSPACE:
				if (value != "") {
					value = value.substring(0, value.length-1);
					if(UIVars.useSnd)
						UIVars.snd.del.play(true);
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
			if(UIVars.useSnd)
				UIVars.snd.space.play(true);
		else {
			UIVars.snd.key.pitch = FlxG.random.float(0.70, 0.75);
			if(UIVars.useSnd)
				UIVars.snd.key.play(true);
		}
		
		if (typeCallback != null)
			typeCallback(toAdd);
	}
}