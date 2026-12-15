#ifndef __TEXTCACHE_H__
#define __TEXTCACHE_H__

#include "sdl.h"

// Renders text through a bounded LRU cache. The returned surface is owned by
// the cache and must NOT be freed or modified by the caller.
SDL_Surface* TextCache_render(TTF_Font* font, const char* text, SDL_Color color);

// Returns the TTF width of text plus padding, memoized by (font, text, padding).
int TextCache_getTextWidth(TTF_Font* font, const char* text, int padding);

// Frees all cached surfaces and measurements. Call when fonts are reloaded
// or theme colors change.
void TextCache_clear(void);

#endif
