package gato.ui;

import gato.GatoUtil;

/*
	feel free to change
	this variables to
	whatever you like :3
*/

class UIVars {
	public static var font = Paths.font("SerifFLF.otf");
	public static var mainColor = 0xFF444444;
	public static var textColor = 0xFFFFFFFF;
	public static var roundedSize = 10;
	public static var basicGraphic = true;
	public static var useSnd = false;
	public static var snd = {
		key: FlxG.sound.load(Paths.sound("key_down")),
		space: FlxG.sound.load(Paths.sound("key_space")),
		del: FlxG.sound.load(Paths.sound("key_delete")),
		contextOpen: FlxG.sound.load(Paths.sound("context_open")),
		contextClose: FlxG.sound.load(Paths.sound("context_close")),
		click: FlxG.sound.load(Paths.sound("click"))
	};
}