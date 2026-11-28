package incredibox;

import flixel.util.FlxSave;
import erick.Utils;

class IncrediUtil {
	public static var save:FlxSave = Utils.getSave("IncrediboxSave");
	public static function getMetadata() {
		var metadata = Paths.json("data/config") ?? {};
		
		metadata.name ??= "Alpha";
		
		metadata.materialColor ??= "6C6C6C";
		metadata.materialColor = CoolUtil.colorFromString("#" + StringTools.replace(metadata.materialColor, "#", ""));
		metadata.lockDarkMode = metadata.disableDarkMode ?? false;
		
		metadata.coverImage ??= "cover";
		
		metadata.bpm ??= 100;
		metadata.beats ??= 8;
		metadata.poloList ??= [["beat1"]];
		
		metadata.polos ??= {};
		metadata.polos.xSpacing ??= 275;
		metadata.polos.yHeight ??= 675;
		metadata.polos.scale ??= 0.55;
		
		metadata.bg ??= {};
		metadata.bg.color ??= "FFFFFF";
		metadata.bg.color = FlxColor.fromString("#" + StringTools.replace(metadata.bg.color, "#", ""));
		metadata.bg.alpha ??= 1;
		metadata.bg.image ??= "background";
		
		metadata.bars ??= {};
		metadata.bars.color ??= "FFFFFF";
		metadata.bars.color = FlxColor.fromString("#" + StringTools.replace(metadata.bars.color, "#", ""));
		metadata.bars.alpha ??= 1;
		metadata.bars.topImage ??= null;
		metadata.bars.bottomImage ??= null;
		
		return metadata;
	}
}