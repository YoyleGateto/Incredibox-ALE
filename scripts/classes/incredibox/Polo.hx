package incredibox;

import flixel.math.FlxPoint;
import incredibox.IncrediUtil;
import erick.CoolSprite;
import incredibox.EmptyPolo;
import incredibox.MusicInfo;
import haxe.ds.StringMap;

class Polo extends CoolSprite {
	public var pos:FlxPoint = FlxPoint.get(0, 0);
	
	public var curPolo:String = "test";
	public var sprite:String = "test";
	public var icon:String = "test";

	public var json:Dynamic;
	
	public var poloSounds:StringMap;
	
	public var poloSlot:Null<EmptyPolo>; 
	public var poloID:Int = 0; // only for deh tweens
	
	public var enabled:Bool = false;
	public var mute:Bool = false;
	public var solo:Bool = false;
	public var stopSolo:Bool = false;
	public var soloTimer:Float = 0;
	public var ignorePoloSlots:Bool = false;
	public var input:Bool = true;
	
	public var tween:FlxTween;
	
	public var inactiveY:Float = 0;
	public var activeY:Float = 0;
	
	public function stopSounds() {
		 for (name in poloSounds.keys()) {
			var sound = poloSounds.get(name).asset;
			if (sound != null) sound.stop();
		}
	}
	
	// 1 = reset the sound, 2 = stop other sounds, 3 = both
	public function playSound(name, ?force = 0) {
		if (!poloSounds.exists(name)) return;
		if (force > 1) stopSounds();
		var sound = poloSounds.get(name).asset;
		sound.play(((force == 1 || force > 2) ? true : false));
	}
	
	public function playBeat(num) {
		playAnimation("beat" + (num > 0 ? "2" : "1"), true);
		playSound("beat" + (num > 0 ? "2" : "1"), 1);//"
	}
	
	override function new(X:Float = 0.0, Y:Float = 0.0, Polo:String = "test")
	{
	
		super(X, Y);
		load(Polo);
		
	}

	override public function update(elapsed:Float) {
		if (!ignorePoloSlots) {
			if (enabled) {
				if (poloSlot == null) {
					FlxTimer.wait((0.025 * poloID), () -> {
						tween = FlxTween.tween(this, {y: inactiveY + pos.y}, 0.5, {ease: FlxEase.quintIn});
					});
					enabled = mute = solo = false;
				} else {
					if(stopSolo && MusicInfo.curPos % MusicInfo.stepCrochet <= 0.05)
					{ 
						solo = false;
						stopSolo = false;
					}
					if (CoolVars.touch) {
						for (t in FlxG.swipes)
							if ((t.endPosition.y - t.startPosition.y) > 150 && t.startPosition.x >= x && t.startPosition.x <= x+width && t.startPosition.y >= y && t.startPosition.y <= y+height && input) poloSlot = null;
						for (t in FlxG.touches.list) {
							if (poloSlot != null && t.justReleased && t.overlaps(this) && input) {
								if (solo)
									stopSolo = true;
								else
								{
									this.mute = !this.mute;
									debugTrace(mute);
								}
							} else if (poloSlot != null && t.pressed && t.overlaps(this) && input) {
								if(MusicInfo.curPos % (MusicInfo.crochet / 2) <= 0.05)
								{
									if (!t.justPressed)
									{
										solo = true;
										mute = false;
										soloTimer = 0;
									}
								}
							}
						}
					} else {
						if (FlxG.mouse.justReleased && FlxG.mouse.overlaps(this) && input) poloSlot = null;
					}
					color = mute ? 0xFF555555 : FlxColor.WHITE;
				}
			} else {
				mute = solo = false;
				if (poloSlot != null) {
					if (tween != null) tween.cancel();
					inactiveY = poloSlot.inactiveY;
					activeY = poloSlot.activeY;
					poloSlot.y = FlxG.height; // trukito chido
					x = poloSlot.x + pos.x;
					y = (activeY - 16) + pos.y;
					if (tween != null) tween.cancel();
					tween = FlxTween.tween(this, {y: activeY + pos.y}, 0.25, {ease: FlxEase.sineOut});
					enabled = true;
				}
				stopSounds();
				playAnimation("idle");
			}
		}
		for (name in poloSounds.keys()) {
			var sound = poloSounds.get(name);
			if (sound.asset != null) {
				sound.asset.volume = mute ? 0 : sound.volume;
				sound.asset.pitch = sound.pitch;
			}
		}
		super.update(elapsed);
	}
	
	public function load(?Polo:String) {
		curPolo = Polo ?? this.curPolo;
		json = Paths.json('data/polos/' + curPolo);
		build(json);
	}

	public function build(json) {
		//if (json != null) {
			flipX = false;
	
			poloSounds = new StringMap();
			resetOffsets();
			animation.destroyAnimations();
			
			sprite = curPolo;
			this.json = json;
			
			if (json.x != null) pos.x = json.x;
			if (json.y != null) pos.y = json.y;
			if (json.flipX != null) flipX = json.flipX;
			if (json.icon != null) icon = json.icon;
			if (json.scale != null) {
				var s = IncrediUtil.getMetadata().polos.scale * json.scale;
				scale.set(s, s);
				updateHitbox();
			} else {
				var s = IncrediUtil.getMetadata().polos.scale;
				scale.set(s, s);
				updateHitbox();
			}
			if (json.antialiasing != null) antialiasing = antialiasing;
			if (json.spritePath != null) sprite = json.spritePath;
			
			loadAtlas('polos/' + sprite);
			for(anim in json.anims) {
				addAnimation(anim.name, anim.prefix, anim.fps ?? 24, anim.loop ?? false, anim.indices ?? []);
				addOffset(anim.name, anim.position[0] ?? 0, anim.position[1] ?? 0);
			}
			for(the_sound in json.sounds) {
				var sound = FlxG.sound.load(Paths.sound("polos/" + the_sound.path));
				sound.volume = the_sound.volume ?? 1;
				poloSounds.set(the_sound.name, {
					asset: sound,
					volume: the_sound.volume ?? 1,
					pitch: the_sound.pitch ?? 1,
				});
			}
			
			playAnimation("idle");
		//}
	}
}
