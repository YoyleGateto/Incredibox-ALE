package gato;

import flixel.text.FlxTextBorderStyle;

class GatoText extends scripting.haxe.ScriptedFlxText {
	public function new(?X, ?Y, ?Width, ?Text, ?Size) {
		super(X ?? 0, Y ?? 0, Width ?? 0, Text ?? "", Size ?? 16);
	}
	override public function setFormat(font, ?size, ?color, ?alignment, ?outline = false, ?outlineColor) {
		super.setFormat(Paths.font(font), size ?? 16, color ?? FlxColor.WHITE, alignment ?? "left", outline ? FlxTextBorderStyle.OUTLINE : FlxTextBorderStyle.NONE, outlineColor ?? FlxColor.BLACK);
	}
}