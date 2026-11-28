package gato.ui;

import gato.GatoUtil;
import flixel.group.FlxTypedGroup;
import gato.ui.UITopBarMenu;
import gato.ui.UIVars;

class UITopBar extends scripting.haxe.ScriptedFlxSpriteGroup
{
	public var curMenu = -1;
	
	var boxHeight:Int;
	var roundedSize:Int;
	
	public var bg:FlxSprite;
	public var textGroup:Array<FlxText> = [];
	public var textSprGroup:Array<FlxSprite> = [];
	public var menu:UITopBarMenu;
	
	public var data = null;
	
	override public function new(?Data:Array<Dynamic>, ?Height:Float, ?Bottom:Bool = false)
	{
		super(0,0);
		
		if (Data != null)
			data = Data;
		
		boxHeight = Math.floor(Height ?? 50);
		y = Bottom ? FlxG.height-boxHeight : 0;
		
		bg = new FlxSprite();
		GatoUtil.roundedRectGraphic(bg, FlxG.width, boxHeight, Bottom ? [UIVars.roundedSize, UIVars.roundedSize, 0, 0] : [0, 0, UIVars.roundedSize, UIVars.roundedSize], FlxColor.WHITE, !UIVars.basicGraphic, !UIVars.basicGraphic ? 3 : 0);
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
				GatoUtil.roundedRectGraphic(bg, text.width+10, text.height+10, text.height/2, FlxColor.GRAY, false, 0);
				textSprGroup.push(bg);
				insert(members.indexOf(text),bg);
			}
	}

	override function update(?elapsed)
	{
		var width = 0;
		for (i=>text in textGroup) {
			text.x = x + 20 + width;
			text.y = y + ((bg.height-text.height)/2);
			if (textSprGroup[i] != null) {
				var bg = textSprGroup[i];
				bg.x = text.x-5;
				bg.y = text.y-5;
				bg.alpha = i != curMenu ? CoolUtil.fpsLerp(FlxG.mouse.overlaps(bg) ? 0.25 : 0, 0.15) : 0.5;
				if (FlxG.mouse.overlaps(bg) && FlxG.mouse.justReleased) {
					curMenu = i;
					if (menu != null) {
						menu.destroy();
						menu = null;
					}
					openMenu();
				}
			}
			width += 20 + text.width;
		}
		if (menu != null && !FlxG.mouse.overlaps(menu) && !FlxG.mouse.overlaps(bg) && FlxG.mouse.justReleased) closeMenu();
		super.update(elapsed);
	}
	
	public function openMenu() {
		if (menu == null && data[curMenu] != null && data[curMenu].childs != null && data[curMenu].childs.length > 0) {
			menu = new UITopBarMenu(textGroup[curMenu].x,0,data[curMenu].childs);
			menu.alpha = 0;
			FlxTween.tween(menu, {alpha: 1}, 0.1);
			insert(0, menu);
			menu.buttonCallback = () -> {
				menu.active = false;
				FlxTween.tween(menu, {alpha: 0}, 0.1, {onComplete: () -> {
					menu.destroy();
					menu = null;
				}});
			};
			menu.y = (y >= FlxG.height/2) ? y - menu.height - 10 : y + 60;
			if(UIVars.useSnd)
				UIVars.snd.contextOpen.play(true);
		}
	}
	
	public function closeMenu() {
		if (menu != null) {
			menu.active = false;
			FlxTween.tween(menu, {alpha: 0}, 0.1, {onComplete: () -> {
				menu.destroy();
				menu = null;
			}});
			if(UIVars.useSnd)
				UIVars.snd.contextClose.play(true);
		}
	}
	
	override function destroy()
	{
		super.destroy();
	}
}