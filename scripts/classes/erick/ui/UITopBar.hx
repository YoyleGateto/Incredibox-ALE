package erick.ui;

import erick.ui.UIContextMenu;
import erick.ui.UIUtil;

class UITopBar extends FlxTypedSpriteGroup
{
	public var curMenu:Int = -1;
	
	public var bg:FlxSprite;
	public var textGroup:Array<FlxText> = [];
	public var textSprGroup:Array<FlxSprite> = [];
	public var menu:UIContextMenu;
	
	public var data:Array<Dynamic>;
	
	override function new(Data:Array<Dynamic>, Height:Float = 50, Bottom:Bool = false)
	{
		super();
		
		data = Data;
		
		var boxHeight = Math.floor(Height);
		y = Bottom ? FlxG.height - boxHeight : 0;
		
		bg = new FlxSprite();
		UIUtil.roundedRectGraphic(bg, FlxG.width, boxHeight, Bottom ? [UIUtil.roundedSize, UIUtil.roundedSize, 0, 0] : [0, 0, UIUtil.roundedSize, UIUtil.roundedSize]);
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
				UIUtil.roundedRectGraphic(bg, text.width+10, text.height+10, text.height/2, FlxColor.GRAY, false, 0);
				textSprGroup.push(bg);
				insert(members.indexOf(text),bg);
			}
	}

	override function update(elapsed:Float)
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
			menu = new UIContextMenu(textGroup[curMenu].x,0,data[curMenu].childs);
			menu.alpha = 0;
			FlxTween.tween(menu, {alpha: 1}, 0.1);
			insert(0, menu);
			menu.buttonCallback = () -> {
				menu.block = true;
				FlxTween.tween(menu, {alpha: 0}, 0.1, {onComplete: () -> {
					menu.destroy();
					menu = null;
				}});
			};
			menu.y = (y >= FlxG.height/2) ? y - menu.height - 10 : y + 60;
			UIUtil.playSnd("contextOpen");
		}
	}
	
	public function closeMenu() {
		if (menu != null) {
			menu.block = true;
			FlxTween.tween(menu, {alpha: 0}, 0.1, {onComplete: () -> {
				menu.destroy();
				menu = null;
			}});
			UIUtil.playSnd("contextClose");
		}
	}
}