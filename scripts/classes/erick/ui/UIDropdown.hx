package erick.ui;

import erick.ui.UIUtil;
import erick.ui.UIButton;
import erick.ui.UIContextMenu;

class UIDropdown extends FlxTypedSpriteGroup
{
	public var menu:UIContextMenu;
	
	public var bg:FlxSprite;
	public var text:FlxText;
	public var open:UIButton;
	
	public var index:Int;
	public var items:Array<String>;
	
	override function new(X:Float = 0.0, Y:Float = 0.0, ?Items:Array<String>, ?Index:String, Width:Float = 240.0)
	{
		super(X, Y);
		
		var boxWidth = Math.floor(Width);
		
		items = Items ?? ["1", "2", "3"];
		index = Math.max(items.indexOf(Index), 0);
		
		bg = new FlxSprite().makeGraphic(boxWidth, 50, FlxColor.TRANSPARENT);
		UIUtil.roundedRectGraphic(bg, boxWidth, 50, UIUtil.roundedSize);
		bg.color = UIUtil.mainColor;
		bg.flipY = true;
		add(bg);
		
		text = new FlxText().setFormat(UIUtil.font, 25, FlxColor.WHITE, "left");
		text.color = UIUtil.textColor;
		add(text);
		
		open = new UIButton(0,0,"v", () -> openMenu(),50,50);
		add(open);
	}

	override function update(elapsed:Float)
	{
		text.text = items[index];
		text.x = x + 20;
		text.y = y + ((bg.height-text.height)/2);
		open.x = x + (bg.width-open.width);
		if (menu != null && !FlxG.mouse.overlaps(menu) && !FlxG.mouse.overlaps(bg) && FlxG.mouse.justReleased) closeMenu();
		super.update(elapsed);
	}
	
	public function openMenu() {
		if (menu == null) {
			var array = [];
			for (id => str in items) array.push({name: str, callback: () -> index = id});
			menu = new UIContextMenu(0, 50, array);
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