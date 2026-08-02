module ugh;

import rl;

fn float[<2>] getTextureCoord(int[<2>] pos, Texture texture) {
	return { (float)pos.x/(float)texture.width, (float)pos.y/(float)texture.height };
}