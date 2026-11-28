package gato.mobile;

import flixel.math.FlxPoint;
import flixel.input.touch.FlxTouch;
import gato.GatoSprite;

class VirtualJoystick extends scripting.haxe.ScriptedFlxSpriteGroup
{
	public var center:FlxPoint = FlxPoint.get();
	public var thumb:FlxSprite;
	public var base:FlxSprite;
	public var stick:FlxPoint = FlxPoint.get();
	public var deadzone:Float = 0.5;
	public var radius:Float = 1280.0;
	public var button:FlxSprite;
	var dragging = false;
	public var disableInput = false;
	var joystickTouch:FlxTouch;
	
	public var UP = false;
	public var UP_P = false;
	public var DOWN = false;
	public var DOWN_P = false;
	public var LEFT = false;
	public var LEFT_P = false;
	public var RIGHT = false;
	public var RIGHT_P = false;
	
	public function new(?x = 0.0, ?y = 0.0, ?Radius = 1280.0, ?baseGraphic:String, ?thumbGraphic:String)
	{
		super(x, y);
		base = new GatoSprite();
		if (baseGraphic != null) {
			base.loadSprite(baseGraphic);
		}
		add(base);
		thumb = new GatoSprite();
		if (thumbGraphic != null) {
			thumb.loadSprite(thumbGraphic);
		}
		add(thumb);
		button = new GatoSprite().makeGraphic(1,1,FlxColor.TRANSPARENT);
		add(button);
		radius = Radius;
	}
	
	public function setPosition(X, Y) {
		this.x = X;
		this.y = Y;
	}
	
	override function update(elapsed)
	{
		
		thumb.scale.set(scale.x/2, scale.y/2);
		thumb.offset.set(thumb.width/2, thumb.height/2);
		
		base.scale.set(scale.x, scale.y);
		base.updateHitbox();
		
		// centerrrrrrrrr
		center.x = base.x + (base.width/2);
		center.y = base.y + (base.height/2);
		
		// radius
		button.scale.set(radius, radius);
		button.updateHitbox();
		button.x = center.x - (radius/1.5);
		button.y = center.y - (radius/2.5);
		
		if (!disableInput) {
			// cool update
			if (dragging) {
				pos = joystickTouch.getScreenPosition(camera);
				thumb.x = FlxMath.bound(pos.x, base.x, base.x+base.width);
				thumb.y = FlxMath.bound(pos.y, base.y, base.y+base.height);
				stick.x = (thumb.x - center.x) / (base.width/scale.y);
				stick.y = (thumb.y - center.y) / (base.height/scale.x);
				if (!(pos.x > button.x && pos.x < (button.x + button.width) && pos.y > button.y && pos.y < (button.y + button.height)) || !joystickTouch.pressed) dragging = false;
			} else {
				thumb.x = center.x;
				thumb.y = center.y;
				stick.x = stick.y = 0;
				for (touch in FlxG.touches.list) {
					pos = touch.getScreenPosition(camera);
					if (pos.x > button.x && pos.x < (button.x + button.width) && pos.y > button.y && pos.y < (button.y + button.height) && touch.pressed) {
						joystickTouch = touch;
						dragging = true;
					}
				}
			}
			
			// stupid key spaghetti code
			if (!UP) {
				if (stick.y < -deadzone) {
					UP_P = true;
					UP = true;
				}
			} else {
				if (UP_P) UP_P = false;
				if (stick.y > -deadzone) {
					UP = false;
				}
			}
			if (!DOWN) {
				if (stick.y > deadzone) {
					DOWN_P = true;
					DOWN = true;
				}
			} else {
				if (DOWN_P) DOWN_P = false;
				if (stick.y < deadzone) {
					DOWN = false;
				}
			}
			if (!LEFT) {
				if (stick.x < -deadzone) {
					LEFT_P = true;
					LEFT = true;
				}
			} else {
				if (LEFT_P) LEFT_P = false;
				if (stick.x > -deadzone) {
					LEFT = false;
				}
			}
			if (!RIGHT) {
				if (stick.x > deadzone) {
					RIGHT_P = true;
					RIGHT = true;
				}
			} else {
				if (RIGHT_P) RIGHT_P = false;
				if (stick.x < deadzone) {
					RIGHT = false;
				}
			}
		} else {
			thumb.x = center.x;
			thumb.y = center.y;
			stick.x = stick.y = 0;
		}
		
		super.update(elapsed);
	}
}