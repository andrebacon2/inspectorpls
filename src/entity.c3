module ugh;

import rl;
import std::collections::list;
import std::io;
import std::math;

const float IN_PER_YD = (float)(1.0/36.0);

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
fn void Entity.init(&self, Matrix transform = rl::matrixIdentity(), bool enabled = true) {
	self.transform = transform;
	self.fences.init(mem);
	self.veneers.init(mem);
	self.dirty = true;
	self.active = enabled;
}

macro entity_update_components(Entity* entity) {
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
	entity_update_components(self);
}

fn void Soul.rotateY(&self, float angleDegrees) {
	self.transform *= rl::matrixRotateY(angleDegrees.to_radians());
	self.dirty = true;
}
fn void Entity.rotateY(&self, float angleDegrees) {
	self.soul.rotateY(angleDegrees);
	entity_update_components(self);
}

fn void Soul.move(&self, float[<3>] posi) {
	self.transform *= rl::matrixTranslate( ...posi );
	self.dirty = true;
}
fn void Entity.move(&self, float[<3>] posi) {
	self.soul.move(posi);
	entity_update_components(self);
}

fn void Soul.scale(&self, float[<3>] scalars) {
	self.transform *= rl::matrixScale( ...scalars );
	self.dirty = true;
}
fn void Entity.scale(&self, float[<3>] scalars) {
	self.soul.scale(scalars);
	entity_update_components(self);
}

fn void Soul.transformByMatrix(&self, Matrix matrix) {
	self.transform *= matrix;
	self.dirty = true;
}
fn void Entity.transformByMatrix(&self, Matrix matrix) {
	self.soul.transformByMatrix(matrix);
	entity_update_components(self);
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

		for (int j = 0; j < entity.veneers[i].mesh.vertex_count*3; j += 3) {

			float[<3>] newPos = { 
				entity.veneers[i].mesh.vertices[j], 
				entity.veneers[i].mesh.vertices[j+1], 
				entity.veneers[i].mesh.vertices[j+2]
			};

			newPos = 
				rl::vector3Transform(rl::vector3Transform({...newPos}, entity.veneers[i].transform), entity.transform).to_vecf();
			//

			if (newPos.x > newBox.max.x) newBox.max.x = newPos.x; 
			if (newPos.x < newBox.min.x) newBox.min.x = newPos.x;
			if (newPos.y > newBox.max.y) newBox.max.y = newPos.y;

			if (newPos.y < newBox.min.y) newBox.min.y = newPos.y;
			if (newPos.z > newBox.max.z) newBox.max.z = newPos.z;
			if (newPos.z < newBox.min.z) newBox.min.z = newPos.z;

		}
		// adds a small buffer to the bounding box to prevent it from being flat in any dimension, 
		// which can cause issues with rendering.
		if (rl::floatEquals(newBox.max.x, newBox.min.x)) {
			newBox.max.x += 0.001f;
			newBox.min.x -= 0.001f;
		}
		if (rl::floatEquals(newBox.max.y, newBox.min.y)) {
			newBox.max.y += 0.001f;
			newBox.min.y -= 0.001f;
		}
		if (rl::floatEquals(newBox.max.z, newBox.min.z)) {
			newBox.max.z += 0.001f;
			newBox.min.z -= 0.001f;
		}

		entity.veneers[i].boundingBox = newBox;
		entity.veneers[i].dirty = false;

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

const int TEX_SIZE = 36;
const QuadTextureProperties GRASS_TEX = { { 0, 0 }, { 0+TEX_SIZE, TEX_SIZE } };
const QuadTextureProperties STONE_TEX = { { TEX_SIZE, 0 }, { (TEX_SIZE*2)+TEX_SIZE, TEX_SIZE } };

macro CubeTextureProperties toCubeTexProp(QuadTextureProperties p) {
	return { .faces = { p, p, p, p, p, p } };
}

fn Veneer newCubeVeneer(float[<3>] dim, CubeTextureProperties properties, 
	Matrix relativeTransform = rl::matrixIdentity(), bool enabled = true, uint pixelSize = 0) {

	//TODO: Implement pixelSize to scale the texture coordinates based on the size of the texture atlas.
	
	Mesh mesh = rl::genMeshCube(dim.x, dim.y, dim.z);
	BoundingBox bb = rl::getMeshBoundingBox(mesh);
	
	for (int i = 0; i < mesh.vertex_count*2; i += 8) {

		float[<2>] minPosi = getTextureCoord(properties.faces[i/8].minPos, atlasTexture);
		float[<2>] maxPosi = getTextureCoord(properties.faces[i/8].maxPos, atlasTexture);

		mesh.texcoords[i+0] = minPosi.x;
		mesh.texcoords[i+1] = minPosi.y;

		mesh.texcoords[i+2] = maxPosi.x;
		mesh.texcoords[i+3] = minPosi.y;

		mesh.texcoords[i+4] = maxPosi.x;
		mesh.texcoords[i+5] = maxPosi.y;

		mesh.texcoords[i+6] = minPosi.x;
		mesh.texcoords[i+7] = maxPosi.y;	

	}

	rl::updateMeshBuffer(mesh, 1, &mesh.texcoords[0], mesh.vertex_count*2*(int)float::size, 0);

	return {
		{ relativeTransform, true, enabled },
		bb,
		mesh,
	};

}

fn Veneer newPlaneVeneer(float[<2>] dim, QuadTextureProperties properties, 
	Matrix relativeTransform = rl::matrixIdentity(), bool enabled = true) {
	
	Mesh mesh = rl::genMeshPlane(dim.x, dim.y, 1, 1);
	BoundingBox bb = rl::getMeshBoundingBox(mesh);

	float[<2>] minPosi = getTextureCoord(properties.minPos, atlasTexture);
	float[<2>] maxPosi = getTextureCoord(properties.maxPos, atlasTexture);

	mesh.texcoords[0] = minPosi.x;
	mesh.texcoords[1] = minPosi.y;

	mesh.texcoords[2] = maxPosi.x;
	mesh.texcoords[3] = minPosi.y;

	mesh.texcoords[4] = minPosi.x;
	mesh.texcoords[5] = maxPosi.y;

	mesh.texcoords[6] = maxPosi.x;
	mesh.texcoords[7] = maxPosi.y;

	rl::updateMeshBuffer(mesh, 1, &mesh.texcoords[0], mesh.vertex_count*2*(int)float::size, 0);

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
