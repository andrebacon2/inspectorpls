module ugh;

import rl;
import std::collections::list;

struct CachedTexture {
	String shortPath;
	Texture2D texture;
	int refCount;
	bool ignoreRefCount;
}

struct TextureCache {
	List { CachedTexture } cache;
	bool initialized;
}

TextureCache globalTextureCache = { .initialized = false };

Texture2D atlasTexture;

CachedTexture errorCachedTexture @local;
bool errorTextureLoaded @local = false;

<*
	@require !errorTextureLoaded
*>
fn void loadErrorTexture() @local {
	Texture2D errorTexture = rl::loadTextureFromImage(rl::genImageChecked(2, 2, 1, 1, rl::BLACK, rl::MAGENTA));
	always_assert(errorTexture.isValid(), "Could not create fallback texture. All hope is lost.");
	errorCachedTexture = { "resources/ErrorTexture.png", errorTexture, 0, true };
	errorTextureLoaded = true;
}

<*
	@param [init] self
	@require !self.initialized
*>
fn void TextureCache.init(&self) {
	self.cache.init(mem);
	self.initialized = true;
}

<*
	@require self.initialized
*>
fn void TextureCache.free(&self) {
	self.cache.free();
	self.initialized = false;
}

<*
	@param [in] fullPath
	@require self.initialized
	@ensure return != null
*>
fn CachedTexture* TextureCache.aquireTexture(&self, String fullPath = "resources/ErrorTexture.png") {

	String shortPath = fullPath.strip_prefix("resources_/");

	// search for texture
	for (int i = 0; i < self.cache.len(); ++i) {
		if (shortPath.native_path_compare_to(self.cache[i].shortPath)) {
			++self.cache[i].refCount;
			return self.cache.get_ref(i);
		}
	}

	// if not found, try to load texture
	Texture2D newTexture = rl::loadTexture(fullPath.zstr_tcopy());
	if (newTexture.isValid()) {
		self.cache.push({ shortPath, newTexture, 1, false });
		return self.cache.get_ref(self.cache.len()-1);
	}

	// if cannot load, use fallback error texture instead
	if (!errorTextureLoaded) loadErrorTexture();
	++errorCachedTexture.refCount;
	return &errorCachedTexture;

}
<* @param [in] other *> fn int String.native_path_compare_to(&self, String other) @if(env::POSIX) => self.compare_to(other);
<* @param [in] other *> fn int String.native_path_compare_to(&self, String other) @if(env::WIN32) => self.compare_to_ignore_case(other);

<*
	@param [&in] texture
	@require self.initialized
*>
fn void TextureCache.relinquishTexture(&self, CachedTexture* texture) {
	// remove texture
	for (int i = 0; i < self.cache.len(); ++i) {
		if (texture == &self.cache[i]) {
			--self.cache[i].refCount;
			return;
		}
	}
}

<*
	@require self.initialized
*>
fn void TextureCache.update(&self) {
	// remove textures with reference counts at zero or less
	for (int i = 0; i < self.cache.len(); ++i) {
		if (self.cache[i].refCount <= 0 && !self.cache[i].ignoreRefCount) {
			rl::unloadTexture(self.cache[i].texture);
			self.cache.remove_at(i--);
		}
	}
}
