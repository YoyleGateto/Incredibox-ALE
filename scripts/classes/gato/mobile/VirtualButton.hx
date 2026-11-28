package gato.mobile;

import gato.GatoSprite;

class VirtualButton extends GatoSprite
{
	public var justPressed = false;
	public var pressed = false;
	public var justReleased = false;
	public var buttonColor:FlxColor = FlxColor.WHITE;
	
	public function new(x = 0.0, y = 0.0, ?graphicPath:String, ?color:FlxColor)
	{
		super(x, y);
		loadSprite(graphicPath);
		if (color != null) {
			buttonColor = color;
		}
	}
	
	override function update(elapsed)
	{
		var touchPressButton = false;
		for (touch in FlxG.touches.list) {
			p = touch.getScreenPosition(cameras[0]);
			if (p.x > this.x && p.x < (this.x + this.width) && p.y > this.y && p.y < (this.y + this.height) && touch.pressed)
				touchPressButton = true;
		}
		if (pressed) {
			if(justPressed) justPressed = false;
			if (!touchPressButton) {
				pressed = false;
				justReleased = true;
			}
			color = buttonColor == FlxColor.YELLOW ? FlxColor.ORANGE : FlxColor.YELLOW;
		} else {
			if(justReleased) justPressed = false;
			if (touchPressButton) {
				justPressed = true;
				pressed = true;
			}
			color = buttonColor;
		}
		super.update(elapsed);
	}
}
