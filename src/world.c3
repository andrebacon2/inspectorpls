module ugh;

import rl;
import std::collections::list;

struct World {
	List {Entity} entities;
	Chara chara;
}

// Initialize the world with a character at a given position.
// The character will always start facing north.
fn void World.init(&self, float[<3>] charaPos) {
	self.entities.init(mem);
	self.chara = { 
		.position = { ...charaPos }, 
		.velocity = { 0.0f, 0.0f },
		.yaw = 0.0f,
		.pitch = 90.0f,
		.camera = { 
			.position = { ...charaPos }, 
			.target = { 0.0f, 1.0f, 4.0f },
			.up = { 0.0f, 1.0f, 0.0f },
			.fovy = 90.0f,
			.projection = rl::CAMERA_PERSPECTIVE
		},
		.boundingBox = { 
			{ charaPos.x-CHARA_RADIUS, charaPos.y, charaPos.z-CHARA_RADIUS },
			{ charaPos.x+CHARA_RADIUS, charaPos.y+CHARA_HEIGHT, charaPos.z+CHARA_RADIUS }
		}
	};
}