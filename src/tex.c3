module ugh;

import rl;

<*
	@require pos.x >= 0
	@require pos.y >= 0
	@require pos.x < texture.width
	@require pos.y < texture.height
*>
fn float[<2>] getTextureCoord(int[<2>] pos, Texture texture) {
	return { (float)pos.x/(float)texture.width, (float)pos.y/(float)texture.height };
}