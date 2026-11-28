package gato;

import flixel.math.FlxRect;

class GatoBar extends scripting.haxe.ScriptedFlxSpriteGroup {
	public var leftBar:FlxSprite;
	public var rightBar:FlxSprite;
	public var percent:Float;
	public function new(?X = 0, ?Y = 0, ?Percent = 0.5) {
		super(X,Y);
		percent = percent;
		leftBar = new FlxSprite().makeGraphic(320,25,FlxColor.WHITE);
		leftBar.color = FlxColor.LIME;
		leftBar.clipRect = FlxRect.get(0, 0, leftBar.width, leftBar.height);
		add(leftBar);
		rightBar = new FlxSprite().makeGraphic(320,25,FlxColor.WHITE);
		rightBar.color = FlxColor.RED;
		rightBar.clipRect = FlxRect.get(0, 0, rightBar.width, rightBar.height);
		add(rightBar);
	}
	public function loadGraphicBar(leftGraphic, ?rightGraphic, ?leftColor = FlxColor.WHITE, ?rightColor = FlxColor.WHITE) {
		leftBar.loadGraphic(leftGraphic);
		rightBar.loadGraphic(rightGraphic ?? leftGraphic);
		leftBar.color = leftColor;
		leftBar.clipRect = FlxRect.get(0, 0, leftBar.width, leftBar.height);
		rightBar.color = rightColor;
		rightBar.clipRect = FlxRect.get(0, 0, rightBar.width, rightBar.height);
	}
	public function makeGraphicBar(width, height, ?leftColor = FlxColor.LIME, ?rightColor = FlxColor.RED) {
		leftBar.makeGraphic(width, height, FlxColor.WHITE);
		rightBar.makeGraphic(width, height, FlxColor.WHITE);
		leftBar.color = leftColor;
		leftBar.clipRect = FlxRect.get(0, 0, leftBar.width, leftBar.height);
		rightBar.color = rightColor;
		rightBar.clipRect = FlxRect.get(0, 0, rightBar.width, rightBar.height);
	}
	override function update(elapsed) {
		super.update(elapsed);
		if (percent > 1) {
			percent = 1;
		}
		leftBar.clipRect = FlxRect.get(0, 0, leftBar.width*percent, leftBar.height);
		rightBar.clipRect = FlxRect.get(rightBar.width-(rightBar.width*(1-percent)), 0, (rightBar.width*(1-percent)), rightBar.height);
	}
}








