module ugh;

import rl;
import std::collections::list;
import std::io;
import std::math;

const float IN_PER_YD = (float)(1.0/36.0);

struct Chara {
	float[<3>] position;
	float[<2>] velocity;
	float yaw;
	float pitch;
	Camera camera;
	BoundingBox boundingBox;
}

extern fn void updateCharaCamera(float mouseDeltaX, float mouseDeltaY, 
	float *cameraPitch, float *cameraYaw,
	Camera *camera, Vector3 position) @cname("updateCharaCamera");
//

const float CHARA_HEIGHT = 1.8f;
const float CHARA_RADIUS = 0.3f;

fn void handleCharaMovement(Chara *chara) {

	float acceleration = 0.85f*60.0f;

    float theta = chara.yaw.to_radians();
    float theta2 = (chara.yaw+90.0f).to_radians();

	if (rl::isKeyDown(rl::KEY_W)) {
        chara.velocity.x += acceleration*@delta_time()*math::sin(theta);
        chara.velocity.y -= acceleration*@delta_time()*math::cos(theta);
    }
    if (rl::isKeyDown(rl::KEY_A)) {
        chara.velocity.x -= acceleration*@delta_time()*math::sin(theta2);
        chara.velocity.y += acceleration*@delta_time()*math::cos(theta2);
    }
    if (rl::isKeyDown(rl::KEY_S)) {
        chara.velocity.x -= acceleration*@delta_time()*math::sin(theta);
        chara.velocity.y += acceleration*@delta_time()*math::cos(theta);
    }
    if (rl::isKeyDown(rl::KEY_D)) {
        chara.velocity.x += acceleration*@delta_time()*math::sin(theta2);
        chara.velocity.y -= acceleration*@delta_time()*math::cos(theta2);
    }

	float dragPerSecond = 0.00001f; //0.000035f;
    
    float damping = math::pow(dragPerSecond, @delta_time());
	
	chara.velocity.x *= damping;
    chara.velocity.y *= damping;
    
    if (rl::floatEquals(chara.velocity.x, 0.0f)) {
		chara.velocity.x = 0.0f;
	}
	if (rl::floatEquals(chara.velocity.y, 0.0f)) {
		chara.velocity.y = 0.0f;
	}

	chara.position.x += chara.velocity.x*@delta_time();
	chara.position.z += chara.velocity.y*@delta_time();

	chara.boundingBox = { 
		{ chara.position.x-CHARA_RADIUS, chara.position.y, chara.position.z-CHARA_RADIUS },
		{ chara.position.x+CHARA_RADIUS, chara.position.y+CHARA_HEIGHT, chara.position.z+CHARA_RADIUS }
	};

	updateCharaCamera(rl::getMouseDelta().x, rl::getMouseDelta().y, &chara.pitch, &chara.yaw, &chara.camera, chara.position.to_rl());

}

struct Soul {
	Matrix transform;
	bool dirty;
	bool active;
}

struct Entity {
	inline Soul soul;
	List {Fence} fences;
	List {Veneer} veneers;
	BoundingBox fencesBox;
	BoundingBox veneersBox;
}

<*
	@param [init] self
*>
fn void Entity.init(&self, Matrix transform = rl::matrixIdentity()) {
	self.transform = transform;
	self.fences.init(mem);
	self.veneers.init(mem);
	self.dirty = true;
}

// macro @foreach_component(Entity* entity; @body(in)) {
// 	for (int i = 0; i < entity.fences.size; ++i) { @body(c); }
// 	foreach (c : entity.veneers) { @body(c); }
// 	io::printfn("fdfbs!!! %b", entity.veneers[0].dirty);
// }
macro @entity_update_components(Entity* entity) {
	for (int i = 0; i < entity.fences.size; ++i) {
		entity.fences[i].dirty = true;
	}
	for (int i = 0; i < entity.veneers.size; ++i) {
		entity.veneers[i].dirty = true;
	}
}

fn void Soul.rotateAxis(&self, float[<3>] axis, float angleDegrees) {
	self.transform *= rl::matrixRotate({ ...axis }, angleDegrees.to_radians());
	self.dirty = true;
}
fn void Entity.rotateAxis(&self, float[<3>] axis, float angleDegrees) {
	self.soul.rotateAxis(axis, angleDegrees);
	@entity_update_components(self);
}

fn void Soul.move(&self, float[<3>] posi) {
	self.transform *= rl::matrixTranslate( ...posi );
	self.dirty = true;
}
fn void Entity.move(&self, float[<3>] posi) {
	self.soul.move(posi);
	@entity_update_components(self);
}

fn void Soul.scale(&self, float[<3>] scalars) {
	self.transform *= rl::matrixScale( ...scalars );
	self.dirty = true;
}
fn void Entity.scale(&self, float[<3>] scalars) {
	self.soul.scale(scalars);
	@entity_update_components(self);
}

fn void Soul.transformByMatrix(&self, Matrix matrix) {
	self.transform *= matrix;
	self.dirty = true;
}
fn void Entity.transformByMatrix(&self, Matrix matrix) {
	self.soul.transformByMatrix(matrix);
	@entity_update_components(self);
}

fn void updateEntity(Entity *entity) {
	defer {
		entity.dirty = false;
	}
	for (int i = 0; i < entity.fences.size; ++i) {
		if (!entity.fences[i].dirty) continue;
		entity.fences[i].dirty = false;
	}
	for (int i = 0; i < entity.veneers.size; ++i) {

		if (!entity.veneers[i].dirty) continue;

		BoundingBox newBox = { { float::max, float::max, float::max }, { -float::max, -float::max, -float::max } };

		for (int j = 0; j < entity.veneers[i].mesh.vertex_count; j += 3) {
			float[<3>] newPos = { 
				entity.veneers[i].mesh.vertices[j], 
				entity.veneers[i].mesh.vertices[j+1], 
				entity.veneers[i].mesh.vertices[j+2]
			};
			newPos = 
				rl::vector3Transform(rl::vector3Transform({...newPos}, entity.veneers[i].transform), entity.transform).to_vecf();
			if (newPos.x > newBox.max.x) {
				newBox.max.x = newPos.x;
			} else if (newPos.x < newBox.min.x) {
				newBox.min.x = newPos.x;
			}
			if (newPos.y > newBox.max.y) {
				newBox.max.y = newPos.y;
			} else if (newPos.y < newBox.min.y) {
				newBox.min.y = newPos.y;
			}
			if (newPos.z > newBox.max.z) {
				newBox.max.z = newPos.z;
			} else if (newPos.z < newBox.min.z) {
				newBox.min.z = newPos.z;
			}
		}
		entity.veneers[i].boundingBox = newBox;
	}

	if (!entity.dirty) return;

	if (entity.veneers.size == 1) {
		entity.veneersBox = entity.veneers[0].boundingBox;
		return;
	}

	BoundingBox newBox = { { float::max, float::max, float::max }, { -float::max, -float::max, -float::max } };

	foreach (fence : entity.fences) {

		if (fence.boundingBox.max.x > newBox.max.x) newBox.max.x = fence.boundingBox.max.x;
		if (fence.boundingBox.max.y > newBox.max.y) newBox.max.y = fence.boundingBox.max.y;
		if (fence.boundingBox.max.z > newBox.max.z) newBox.max.z = fence.boundingBox.max.z;

		if (fence.boundingBox.min.x < newBox.min.x) newBox.min.x = fence.boundingBox.min.x;
		if (fence.boundingBox.min.y < newBox.min.y) newBox.min.y = fence.boundingBox.min.y;
		if (fence.boundingBox.min.z < newBox.min.z) newBox.min.z = fence.boundingBox.min.z;

	}
	entity.fencesBox = newBox;
	newBox = { { float::max, float::max, float::max }, { -float::max, -float::max, -float::max } };
	foreach (veneer : entity.veneers) {

		if (veneer.boundingBox.max.x > newBox.max.x) newBox.max.x = veneer.boundingBox.max.x;
		if (veneer.boundingBox.max.y > newBox.max.y) newBox.max.y = veneer.boundingBox.max.y;
		if (veneer.boundingBox.max.z > newBox.max.z) newBox.max.z = veneer.boundingBox.max.z;

		if (veneer.boundingBox.min.x < newBox.min.x) newBox.min.x = veneer.boundingBox.min.x;
		if (veneer.boundingBox.min.y < newBox.min.y) newBox.min.y = veneer.boundingBox.min.y;
		if (veneer.boundingBox.min.z < newBox.min.z) newBox.min.z = veneer.boundingBox.min.z;

	}
	entity.veneersBox = newBox;

}

<*
	@param [drop] self
*>
fn void Entity.free(&self) {

	for (sz i = self.veneers.size-1; i > 0; --i) {
		self.veneers[i].free();
		self.veneers.pop()!!;
	}

	self.fences.free();
	self.veneers.free();
	self.dirty = true;

}

struct Fence {
	inline Soul soul;
	BoundingBox boundingBox;
	FenceType type;
}

enum FenceType : ichar {
	STATIC_FLOOR,
	MOBILE_FLOOR,
	WALL
}

struct Veneer {
	inline Soul soul;
	BoundingBox boundingBox;
	Mesh mesh;
}

struct CubeTextureProperties {
	union {
		QuadTextureProperties[6] faces;
		struct {
			QuadTextureProperties backFace;
			QuadTextureProperties frontFace;
			QuadTextureProperties upFace;
			QuadTextureProperties downFace;
			QuadTextureProperties leftFace;
			QuadTextureProperties rightFace;
		}
	}
}

struct QuadTextureProperties {
	int[<2>] minPos;
	int[<2>] maxPos;
}

const int TEX_SIZE = 20;
const QuadTextureProperties GRASS_TEX = { { 20, 0 }, { 20+TEX_SIZE, TEX_SIZE } };
const QuadTextureProperties STONE_TEX = { { 40, 0 }, { 40+TEX_SIZE, TEX_SIZE } };

macro CubeTextureProperties @toCubeTexProp(QuadTextureProperties p) {
	return { .faces = { p, p, p, p, p, p } };
}

fn Veneer newCubeVeneer(float[<3>] dim, CubeTextureProperties properties, 
	Matrix relativeTransform = rl::matrixIdentity(), bool enabled = true) {
	
	Mesh mesh = rl::genMeshCube(dim.x, dim.y, dim.z);
	BoundingBox bb = rl::getMeshBoundingBox(mesh);
	
	for (int i = 0; i < mesh.vertex_count*2; i += 8) {

		float[<2>] minPosi = getTextureCoord(properties.faces[i/8].minPos, atlasTexture);
		float[<2>] maxPosi = getTextureCoord(properties.faces[i/8].maxPos, atlasTexture);

		mesh.texcoords[i+ 0] = minPosi.x;
		mesh.texcoords[i+ 1] = minPosi.y;

		mesh.texcoords[i+ 2] = maxPosi.x;
		mesh.texcoords[i+ 3] = minPosi.y;

		mesh.texcoords[i+ 4] = maxPosi.x;
		mesh.texcoords[i+ 5] = maxPosi.y;

		mesh.texcoords[i+ 6] = minPosi.x;
		mesh.texcoords[i+ 7] = maxPosi.y;	

	}

	rl::updateMeshBuffer(mesh, 1, &mesh.texcoords[0], mesh.vertex_count*2*4, 0);

	return {
		{ relativeTransform, true, enabled },
		bb,
		mesh,
	};

}

fn void Veneer.free(&self) {
	rl::unloadMesh(self.mesh);
	self.active = false;
}

enum Shape {
	CUBE,
	PLANE,
	SPHERE,
	CYLINDER
}

// struct AabbShape {
// 	BoundingBox box;
// 	union {
// 		struct {
// 			Texture2D frontTexture;
// 			Texture2D backTexture;
// 			Texture2D upTexture;
// 			Texture2D downTexture;
// 			Texture2D leftTexture;
// 			Texture2D rightTexture;
// 		}
// 		Texture2D[6] textures;
// 	}
// 	union {
// 		struct {
// 			Color frontColor;
// 			Color backColor;
// 			Color upColor;
// 			Color downColor;
// 			Color leftColor;
// 			Color rightColor;
// 		}
// 		Color[6] colors;
// 	}
// }

// struct BallShape {
// 	float radius;
// 	Color color;
// }

// struct QuadShape {
// 	float width;
// 	float height;
// 	union {
// 		struct {
// 			Texture2D headsTexture;
// 			Texture2D tailsTexture;
// 		}
// 		Texture2D[2] textures;
// 	}
// 	union {
// 		struct {
// 			Color topColor;
// 			Color bottomColor;
// 		}
// 		Color[2] colors;
// 	}
// }

// struct TubeShape {
// 	float height;
// 	uint slices;
// 	union {
// 		struct {
// 			float topRadius;
// 			float bottomRadius;
// 		}
// 		float[2] radii;
// 	}
// }

// enum VeneerType : ichar {
// 	AABB,
// 	BALL,
// 	QUAD,
// 	TUBE,
// 	MESH
// }
