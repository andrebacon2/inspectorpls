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
	List {Label} labels;
	BoundingBox fencesBox;
	BoundingBox veneersBox;
}

fn Entity createSimpleShippingCrate(Matrix transform = rl::matrixIdentity()) {
	Entity entity;
	entity.init(transform);
	entity.veneers.push(newCubeVeneer({ 1.0f, 1.0f, 1.0f }, toCubeTexProp(STONE_TEX), rl::matrixIdentity(), true));
	entity.fences.push(newVeneerFence( { 1, 1, 1 }, &entity.veneers[0], WALL));

	Label label @noinit;

	label = {  
		.soul = { rl::matrixTranslate(0.1f, 0.5f, -0.15f), true, true },
		.generalInfo = mem::new(LabelGeneralInfo, { 
			EARTH,
			GURPLE,
			YELLOW_ORBITAL
		}),
		.type = GENERAL_INFO,
		.textureDirty = true
	};

	entity.labels.push(label);
	return entity;
}

<*
	@param [init] self
*>
fn void Entity.init(&self, Matrix transform = rl::matrixIdentity(), bool enabled = true) {
	self.transform = transform;
	self.fences.init(mem);
	self.veneers.init(mem);
	self.labels.init(mem);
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

fn void adjustBoundingBoxSoItIsNotFlatInAnyDimension(BoundingBox* box) {
	if (rl::floatEquals(box.max.x, box.min.x)) {
		box.max.x += 0.0001f;
		box.min.x -= 0.0001f;
	}
	if (rl::floatEquals(box.max.y, box.min.y)) {
		box.max.y += 0.0001f;
		box.min.y -= 0.0001f;
	}
	if (rl::floatEquals(box.max.z, box.min.z)) {
		box.max.z += 0.0001f;
		box.min.z -= 0.0001f;
	}
}

fn BoundingBox getBoundingBoxForTransformedMesh(Matrix transform, Mesh* mesh) {

	BoundingBox newBox = { { float::max, float::max, float::max }, { -float::max, -float::max, -float::max } };

	for (int i = 0; i < mesh.vertex_count*3; i += 3) {

		float[<3>] newPos = { 
			mesh.vertices[i], 
			mesh.vertices[i+1], 
			mesh.vertices[i+2]
		};

		newPos = rl::vector3Transform({...newPos}, transform).to_vecf();

		if (newPos.x > newBox.max.x) newBox.max.x = newPos.x; 
		if (newPos.x < newBox.min.x) newBox.min.x = newPos.x;

		if (newPos.y > newBox.max.y) newBox.max.y = newPos.y;
		if (newPos.y < newBox.min.y) newBox.min.y = newPos.y;

		if (newPos.z > newBox.max.z) newBox.max.z = newPos.z;
		if (newPos.z < newBox.min.z) newBox.min.z = newPos.z;

	}
	adjustBoundingBoxSoItIsNotFlatInAnyDimension(&newBox);
	return newBox;

}

fn void updateEntity(Entity *entity) {
	defer {
		entity.dirty = false;
	}
	for (int i = 0; i < entity.veneers.size; ++i) {
		if (!entity.veneers[i].dirty) continue;
		entity.veneers[i].boundingBox = getBoundingBoxForTransformedMesh(entity.transform*entity.veneers[i].transform, &entity.veneers[i].mesh);
		entity.veneers[i].dirty = false;
	}
	for (int i = 0; i < entity.fences.size; ++i) {
		if (!entity.fences[i].dirty) continue;
		if (entity.fences[i].usesVeneer) {
			entity.fences[i].boundingBox = entity.fences[i].veneer.boundingBox;
			adjustBoundingBoxSoItIsNotFlatInAnyDimension(&entity.fences[i].boundingBox);
		} else {
			// TODO: Implement bounding box calculation for fences that don't use veneers
		}
		entity.fences[i].dirty = false;
	}
	for (int i = 0; i < entity.labels.size; ++i) {
		if (entity.labels[i].textureDirty) {
		
			
		
		}
		if (!entity.labels[i].dirty) continue;
		Mesh* labelMesh @noinit;
		switch (entity.labels[i].type) {
			case GENERAL_INFO: labelMesh = &generalLabelMesh;
			case EARTH_CUSTOMS: abort("Not implemented yet");
		}
		entity.labels[i].boundingBox = getBoundingBoxForTransformedMesh(entity.transform*entity.labels[i].transform, labelMesh);
		entity.labels[i].dirty = false;
	}

	if (!entity.dirty) return;

	BoundingBox newBox @noinit;

	if (entity.fences.size != 0) {
		newBox = { { float::max, float::max, float::max }, { -float::max, -float::max, -float::max } };
	} else {
		newBox = { { 0, 0, 0 }, { 0, 0, 0 } };
	}
	foreach (fence : entity.fences) {

		if (fence.boundingBox.max.x > newBox.max.x) newBox.max.x = fence.boundingBox.max.x;
		if (fence.boundingBox.max.y > newBox.max.y) newBox.max.y = fence.boundingBox.max.y;
		if (fence.boundingBox.max.z > newBox.max.z) newBox.max.z = fence.boundingBox.max.z;

		if (fence.boundingBox.min.x < newBox.min.x) newBox.min.x = fence.boundingBox.min.x;
		if (fence.boundingBox.min.y < newBox.min.y) newBox.min.y = fence.boundingBox.min.y;
		if (fence.boundingBox.min.z < newBox.min.z) newBox.min.z = fence.boundingBox.min.z;

	}
	entity.fencesBox = newBox;

	if (entity.veneers.size != 0) {
		newBox = { { float::max, float::max, float::max }, { -float::max, -float::max, -float::max } };
	} else {
		newBox = { { 0, 0, 0 }, { 0, 0, 0 } };
	}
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
		self.veneers[i].free(self);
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
	bool usesVeneer;
	union {
		Veneer *veneer;
		float[<3>] dimensions;
	}
}

<*
	@require veneer != null
*>
fn Fence newVeneerFence(float[<3>] dimensions, Veneer* veneer, FenceType type, Matrix relativeTransform = rl::matrixIdentity(), bool enabled = true) {

	return {
		{ relativeTransform, true, enabled },
		veneer.boundingBox,
		type,
		true,
		veneer
	};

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
const QuadTextureProperties STONE_TEX = { { TEX_SIZE, 0 }, { TEX_SIZE+TEX_SIZE, TEX_SIZE } };

macro CubeTextureProperties toCubeTexProp(QuadTextureProperties p) {
	return { .faces = { p, p, p, p, p, p } };
}

fn Veneer newCubeVeneer(float[<3>] dim, CubeTextureProperties properties, 
	Matrix relativeTransform = rl::matrixIdentity(), bool enabled = true) {

	//TODO: Implement pixelSize to scale the texture coordinates based on the size of the texture atlas.
	
	Mesh mesh = rl::genMeshCube(dim.x, dim.y, dim.z);
	BoundingBox bb = rl::getMeshBoundingBox(mesh);
	
	for (int i = 0; i < mesh.vertex_count*2; i += 8) {

		float[<2>] minPosi = getTextureCoord(properties.faces[i/8].minPos, atlasTexture);;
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

fn void Veneer.free(&self, Entity* parent) {
	rl::unloadMesh(self.mesh);
	self.active = false;
	if (parent != null) {
		for (int i = 0; i < parent.fences.size; ++i) {
			if (parent.fences[i].usesVeneer && parent.fences[i].veneer == self) {
				parent.fences[i].veneer = null;
				parent.fences[i].usesVeneer = false;
				parent.fences[i].dirty = true;
				break;
			}
		}
	}
}

enum Shape {
	CUBE,
	PLANE,
	SPHERE,
	CYLINDER
}
