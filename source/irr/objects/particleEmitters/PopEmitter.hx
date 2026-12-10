package irr.objects.particleEmitters;

import irr.objects.particles.Puff;
import irr.states.PlayState;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.util.FlxColor;
import flixel.FlxG;
import irr.backend.Constants;

class PopEmitter extends FlxObject {
	public function new(x, y, floorY:Float = 690, particle:Class<FlxSprite>, color:FlxColor = 0xFFFFFFFF) {
		super(x, y);
		
		for (i in 0...20) {
			var puff = Type.createInstance(particle ?? Puff, [x, y, floorY]);
			puff.color = color;
			var direction = FlxG.random.float(-180, 180);
			var force = FlxG.random.float(720, 1080);
			puff.velocity.x = Math.cos(direction * Constants.TO_RADIANS) * force;
			puff.velocity.y = Math.sin(direction * Constants.TO_RADIANS) * force;
			PlayState.instance.particleGroup.add(puff);
		}
		if (PlayState.instance != null)
			PlayState.instance.particleGroup.remove(this, true);
		FlxG.state.remove(this, true);
		this.destroy();
	}

	public override function update(elapsed:Float) {
		super.update(elapsed);
	}
}