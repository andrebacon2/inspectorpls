module ugh;

import rl;
import std::collections::list;
import std::math;
import std::io;

struct Chara {
	float[<3>] position;
	float[<2>] velocity;
	float yaw;
	float pitch;
	Camera camera;
	BoundingBox boundingBox;
	Ray[CHARA_RINGS*CHARA_SLICES] rays;
}

extern fn void updateCharaCamera(float mouseDeltaX, float mouseDeltaY, 
	float *cameraPitch, float *cameraYaw,
	Camera *camera, Vector3 position) @cname("updateCharaCamera");
//

const float CHARA_HEIGHT = 1.8f;
const float CHARA_RADIUS = 0.3f;
const float CHARA_RADIUS_LEEWAY = 0.05f;

fn void handleCharaMovement(World* world) {

	Chara* chara = &world.chara;

	float acceleration = 0.85f*60.0f;

    float theta = chara.yaw.to_radians();
    float theta2 = (chara.yaw+90.0f).to_radians();

	if (rl::isKeyDown(rl::KEY_W)) {
        chara.velocity.x += acceleration*delta_time()*math::sin(theta);
        chara.velocity.y -= acceleration*delta_time()*math::cos(theta);
    }
    if (rl::isKeyDown(rl::KEY_A)) {
        chara.velocity.x -= acceleration*delta_time()*math::sin(theta2);
        chara.velocity.y += acceleration*delta_time()*math::cos(theta2);
    }
    if (rl::isKeyDown(rl::KEY_S)) {
        chara.velocity.x -= acceleration*delta_time()*math::sin(theta);
        chara.velocity.y += acceleration*delta_time()*math::cos(theta);
    }
    if (rl::isKeyDown(rl::KEY_D)) {
        chara.velocity.x += acceleration*delta_time()*math::sin(theta2);
        chara.velocity.y -= acceleration*delta_time()*math::cos(theta2);
    }

	float dragPerSecond = 0.00001f; //0.000035f;
    
    float damping = math::pow(dragPerSecond, delta_time());
	
	chara.velocity.x *= damping;
    chara.velocity.y *= damping;
    
    if (rl::floatEquals(chara.velocity.x, 0.0f)) {
		chara.velocity.x = 0.0f;
	}
	if (rl::floatEquals(chara.velocity.y, 0.0f)) {
		chara.velocity.y = 0.0f;
	}

	float oldPositionX = chara.position.x;
	chara.position.x += chara.velocity.x*delta_time();
	for (int i = 0; i < world.entities.size; ++i) {
		if (!rl::checkCollisionBoxes(chara.boundingBox, world.entities[i].fencesBox)) continue;
		for (int j = 0; j < world.entities[i].fences.size; ++j) {
			if (!rl::checkCollisionBoxes(chara.boundingBox, world.entities[i].fences[j].boundingBox)) continue;
			chara.position.x = oldPositionX;
			chara.velocity.x = 0.0f;
			break;
		}
	}
	float oldPositionZ = chara.position.z;
	chara.position.z += chara.velocity.y*delta_time();
	for (int i = 0; i < world.entities.size; ++i) {
		if (!rl::checkCollisionBoxes(chara.boundingBox, world.entities[i].fencesBox)) continue;
		for (int j = 0; j < world.entities[i].fences.size; ++j) {
			if (!rl::checkCollisionBoxes(chara.boundingBox, world.entities[i].fences[j].boundingBox)) continue;
			chara.position.z = oldPositionZ;
			chara.velocity.y = 0.0f;
			break;
		}
	}
	float oldPositionY = chara.position.y;

	updateCharaCamera(rl::getMouseDelta().x, rl::getMouseDelta().y, &chara.pitch, &chara.yaw, &chara.camera, chara.position.to_rl());

	if (rl::vector3Equals({ ...chara.position }, { oldPositionX, oldPositionY, oldPositionZ })) return;

	chara.boundingBox = { 
		{ chara.position.x-CHARA_RADIUS-CHARA_RADIUS_LEEWAY, chara.position.y, chara.position.z-CHARA_RADIUS-CHARA_RADIUS_LEEWAY },
		{ chara.position.x+CHARA_RADIUS+CHARA_RADIUS_LEEWAY, chara.position.y+CHARA_HEIGHT, chara.position.z+CHARA_RADIUS+CHARA_RADIUS_LEEWAY }
	};
	updateCharaRings(chara);

}

struct World {
	List {Entity} entities;
	Chara chara;
}

// Initialize the world with a character at a given position.
// The character will always start facing north.
fn void World.init(&self, float[<3>] charaPos = { 0.0f, 0.0f, 0.0f}) {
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
		},
		.rays = createCharaRings(charaPos)
	};
}

const int CHARA_RINGS = 4;
const int CHARA_SLICES = 8;

fn Ray[CHARA_RINGS*CHARA_SLICES] createCharaRings(float[<3>] charaPos) {
	float angle = (float)(math::PI/(double)(CHARA_SLICES));
	Ray[CHARA_RINGS*CHARA_SLICES] rays;
	for (int i = 0; i < CHARA_RINGS; ++i) {
		float ringHeight = (CHARA_HEIGHT/(float)(CHARA_RINGS-1))*(float)i;
		for (int j = 0; j < CHARA_SLICES; ++j) {
			float sliceAngleRad = (math::TWO_PI/(float)CHARA_SLICES)*(float)j;
			rays[i*CHARA_SLICES+j] = { 
				.position = { CHARA_RADIUS*math::sin(sliceAngleRad), ringHeight, CHARA_RADIUS*math::cos(sliceAngleRad) },
				.direction = { (float)math::sin(sliceAngleRad+math::HALF_PI+angle), 0.0f, (float)math::cos(sliceAngleRad+math::HALF_PI+angle) }
			};
		}
	}
	for (int i = 0; i < rays.len; ++i) {
		rays[i].position.x += charaPos.x;
		rays[i].position.y += charaPos.y;
		rays[i].position.z += charaPos.z;
	}
	return rays;
}

fn void updateCharaRings(Chara* chara) {
	float angle = (float)(math::PI/(double)(CHARA_SLICES));
	for (int i = 0; i < CHARA_RINGS; ++i) {
		float ringHeight = (CHARA_HEIGHT/(float)(CHARA_RINGS-1))*(float)i;
		for (int j = 0; j < CHARA_SLICES; ++j) {
			float sliceAngleRad = (math::TWO_PI/(float)CHARA_SLICES)*(float)j;
			chara.rays[i*CHARA_SLICES+j] = { 
				.position = { CHARA_RADIUS*math::sin(sliceAngleRad), ringHeight, CHARA_RADIUS*math::cos(sliceAngleRad) },
				.direction = { (float)math::sin(sliceAngleRad+math::HALF_PI+angle), 0.0f, (float)math::cos(sliceAngleRad+math::HALF_PI+angle) }
			};
		}
	}
	for (int i = 0; i < chara.rays.len; ++i) {
		chara.rays[i].position.x += chara.position.x;
		chara.rays[i].position.y += chara.position.y;
		chara.rays[i].position.z += chara.position.z;
	}
}

fn void World.free(&self) {
	for (sz i = self.entities.size-1; i >= 0; --i) {
		self.entities[i].free();
		self.entities.pop()!!;
	}
	self.entities.free();
}
