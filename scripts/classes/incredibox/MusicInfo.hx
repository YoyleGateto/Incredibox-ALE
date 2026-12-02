package incredibox;

import incredibox.IncrediUtil;

class MusicInfo {
	public static var stepCrochet(get, never):Float;
	static function get_stepCrochet():Float
	{
		return 15 / IncrediUtil.getMetadata().bpm;
	}
	public static var crochet(get, never):Float;
	static function get_crochet():Float
	{
		return stepCrochet * 4;
	}
	public static var sectionCrochet(get, never):Float;
	function get_sectionCrochet():Float
	{
		return stepCrochet * 4 * 4;
	}
	public static var curPos:Float = 0;
}