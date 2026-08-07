module ugh;

import rl;

Mesh generalLabelMesh;

fn void initLabelMeshes() {
	generalLabelMesh = rl::genMeshPlane(0.1f, 0.15f, 1, 1);
}

struct Label {
	inline Soul soul;
	RenderTexture texture;
	union {
		LabelGeneralInfo* generalInfo;
		LabelEarthCustoms* earthCustoms;
	}
	BoundingBox boundingBox;
	LabelType type;
	bool textureDirty;
}

enum LabelType : char {
	GENERAL_INFO,
	EARTH_CUSTOMS
}

struct LabelGeneralInfo {
	Location src;
	Location dest;
	Company courier;
}

struct LabelEarthCustoms {
	Cargo cargo;
	int quantity;
	Unit unit;
}

enum Cargo : char {
	FOOD,
	MINERALS,
	TECHNOLOGY,
	WEAPONS,
	DRUGS,
	ANIMALS,
	PLANTS,
	ARTIFACTS
}

enum Unit : char {

	COUNT,
	CASES,
	KITS,

	TONNES,
	KILOGRAMS,
	GRAMS,
	MILLIGRAMS,

	KILOLITERS,
	LITERS,
	MILLILITERS,

	CUBIC_METERS,
	CUBIC_DECIMETERS,
	CUBIC_CENTIMETERS,

}

enum Location : char (String name) {
	EARTH { "Earth" },
	LUNA { "Luna" },
	MARS { "Mars" },
	TIGOT { "Tigot" },
	ADRIAN { "Adrian" },
	PROXIMA_CENTAURI_B { "Proxima Centauri B" },
	KEPLER_22_B { "Kepler 22 B" },
	INTL_SPACE_STATION { "International Space Station" },
	KAZAYNA { "Kazayna" },
	LUNAR_GATEWAY { "Lunar Gateway" },
	UNITY { "Unity" },
	DUNA { "Duna" },
	BEACON { "Beacon" },
	COVFEFE { "Covfefe" },
	BACONIA { "Baconia" },
	GRIMP { "Grimp" },
	GURPLE { "Gurple" },
	C3 { "C3" },
	HYVINKA { "Hyvinka" },
	OMICRON_PERSEI_8 { "Omicron Persei 8" },
	RAYSAN_5 { "Raysan 5" },
	SEALTH { "Sealth" },
	BBJ_1344 { "BBJ 1344" },
	K8M3A { "K8M3A" },
	AI4JU8 { "AI4JU8" },
	FJ2N9S { "FJ2N9S" },
	FJ20MA { "FJ20MA" },
	CNAO0C { "CNAO0C" },
	O0O0GH { "O0O0GH" },
	WONDER { "Wonder" },
	SPACE_STATION_1 { "Space Station 1" },
	SPACE_STATION_2 { "Space Station 2" },
	SPACE_STATION_3 { "Space Station 3" },
	SPACE_STATION_4 { "Space Station 4" }
}

enum Company : char {
	ORBITAL_TRANSPORTATION_CORP,
	ORBITAL_DELIVERY_CORP,
	ORBITAL_LOGISTICS_CORP,
	ASTRONAUTICS_CORP,
	INTERSTELLAR_EXPEDITIONS,
	INTERSTELLAR_UNION_DEPT_OF_TRANSPORTATION,
	UNITED_NATIONS_SPACE_AGENCY,
	SPACE_EXPLORATION_CORP,
	SPACE_TRANSPORTATION_CORP,
	SPACE_DELIVERY_CO,
	SPACE_LOGISTICS_CORP,
	SPACE_EXPEDITIONS_LTD,
	ESCAPE_VELOCITY,
	INITECH,
	YELLOW_ORBITAL
}
