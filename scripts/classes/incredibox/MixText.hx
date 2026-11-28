package incredibox;

import haxe.io.Path;

class MixText extends FlxText
{
	public var name = "Test";
	public var author = "Test";
	public var fileName = "Example";
	
	override function new(Filename:String)
	{
		super(-100, -100);
		text = Std.string(Path.withoutExtension(Filename));
		setFormat(Paths.font("vcr-med.ttf"), 50, FlxColor.WHITE, "center");
		if (Paths.exists("mixes/" + Path.withoutExtension(Filename) + ".json")) {
			var json = Paths.json("mixes/" + Path.withoutExtension(Filename));
			fileName = Path.withoutExtension(Filename);
			author = json.author;
			name = text = json.name;
		}
	}
}