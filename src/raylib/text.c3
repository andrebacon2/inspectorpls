module rl;

//------------------------------------------------------------------------------------
// Font Loading and Text Drawing Functions (Module: text)
//------------------------------------------------------------------------------------

// Font loading/unloading functions
//------------------------------------------------------------------------------------

<*
 Get the default Font
*>
extern fn Font getFontDefault() @cname("GetFontDefault");

<*
 Load font from file into GPU memory (VRAM)
*>
extern fn Font loadFont(ZString file_name) @cname("LoadFont");

<*
 Load font from file with extended parameters, use NULL for codepoints and 0 for codepointCount to load the default character set, font size is provided in pixels height
*>
extern fn Font loadFontEx(ZString file_name, CInt font_size, CInt* codepoints, CInt codepoint_count) @cname("LoadFontEx");

<*
 Load font from Image (XNA style)
*>
extern fn Font loadFontFromImage(Image image, Color key, CInt first_char) @cname("LoadFontFromImage");

<*
 Load font from memory buffer, fileType refers to extension: i.e. '.ttf'
*>
extern fn Font loadFontFromMemory(ZString file_type, ZString file_data, CInt data_size, CInt fontSize, CInt *codepoints, CInt codepoint_count) @cname("LoadFontFromMemory");

<*
 Check if a font is valid (font data loaded, WARNING: GPU texture not checked)
*>
extern fn bool Font.isValid(Font font) @cname("IsFontValid");
alias isFontValid = Font.isValid;

// TODO: review
<*
 Load font data for further use
*>
extern fn GlyphInfo* loadFontData(ZString file_data, CInt data_size, CInt font_size, CInt *codepoints, CInt codepoint_count, FontType type) @cname("LoadFontData");

// TODO: glyphs/glyph_count as GlyphInfo[]
<*
 Generate image font atlas using chars info
*>
extern fn Image genImageFontAtlas(GlyphInfo* glyphs, Rectangle **glyph_recs, CInt glyph_count, CInt fontSize, CInt padding, CInt pack_method) @cname("GenImageFontAtlas");

<*
 Unload font chars info data (RAM)
 @require glyphs.len <= CInt::max
*>
fn void unloadFontData(GlyphInfo[] glyphs) @inline {
    __unload_font_data(glyphs.ptr, (CInt)glyphs.len);
}

<*
 Unload font from GPU memory (VRAM)
*>
extern fn void Font.unload(Font font) @cname("UnloadFont");
alias unloadFont = Font.unload;

<*
 Export font as code file, returns true on success
*>
extern fn bool Font.exportAsCode(Font font, ZString file_name) @cname("ExportFontAsCode");
alias exportFontAsCode = Font.exportAsCode;

// Text drawing functions
//------------------------------------------------------------------------------------

<*
 Draw current FPS
*>
extern fn void drawFps(CInt pos_x, CInt pos_y) @cname("DrawFPS");

<*
 Draw text (using default font)
*>
extern fn void drawText(ZString text, CInt pos_x, CInt pos_y, CInt font_size, Color color) @cname("DrawText");

<*
 Draw text using font and additional parameters
*>
extern fn void drawTextEx(Font font, ZString text, Vector2 position, float font_size, float spacing, Color tint) @cname("DrawTextEx");

<*
 Draw text using Font and pro parameters (rotation)
*>
extern fn void drawTextPro(Font font, ZString text, Vector2 position, Vector2 origin, float rotation, float font_size, float spacing, Color tint) @cname("DrawTextPro");

<*
 Draw one character (codepoint)
*>
extern fn void drawTextCodepoint(Font font, CInt codepoint, Vector2 position, float font_size, Color tint) @cname("DrawTextCodepoint");

<*
 Draw multiple character (codepoint)
*>
extern fn void drawTextCodepoints(Font font, CInt* codepoints, CInt codepoint_count, Vector2 position, float font_size, float spacing, Color tint) @cname("DrawTextCodepoints");

// Text font info functions
//------------------------------------------------------------------------------------

<*
 Set vertical line spacing when drawing with line-breaks
*>
extern fn void setTextLineSpacing(CInt spacing) @cname("SetTextLineSpacing");

<*
 Measure string width for default font
*>
extern fn CInt measureText(ZString text, CInt font_size) @cname("MeasureText");

<*
 Measure string size for Font
*>
extern fn Vector2 measureTextEx(Font font, ZString text, float font_size, float spacing) @cname("MeasureTextEx");

<*
 Get glyph index position in font for a codepoint (unicode character), fallback to '?' if not found
*>
extern fn CInt getGlyphIndex(Font font, CInt codepoint) @cname("GetGlyphIndex");

<*
 Get glyph font info data for a codepoint (unicode character), fallback to '?' if not found
*>
extern fn GlyphInfo getGlyphInfo(Font font, CInt codepoint) @cname("GetGlyphInfo");

<*
 Get glyph rectangle in font atlas for a codepoint (unicode character), fallback to '?' if not found
*>
extern fn Rectangle getGlyphAtlasRec(Font font, CInt codepoint) @cname("GetGlyphAtlasRec");

// Text codepoints management functions (unicode characters)
//------------------------------------------------------------------------------------

<*
 Load UTF-8 text encoded from codepoints array
*>
extern fn CChar* loadUTF8(CInt *codepoints, CInt length) @cname("LoadUTF8");

<*
 Unload UTF-8 text encoded from codepoints array
*>
extern fn void unloadUTF8(CChar* text) @cname("UnloadUTF8");

<*
 Load all codepoints from a UTF-8 text string, codepoints count returned by parameter
*>
extern fn CInt* loadCodepoints(ZString text, CInt *count) @cname("LoadCodepoints");

<*
 Unload codepoints data from memory
*>
extern fn void unloadCodepoints(CInt* codepoints) @cname("UnloadCodepoints");

<*
 Get total number of codepoints in a UTF-8 encoded string
*>
extern fn CInt getCodepointCount(ZString text) @cname("GetCodepointCount");

<*
 Get next codepoint in a UTF-8 encoded string, 0x3f('?') is returned on failure
*>
extern fn CInt getCodepoint(ZString text, CInt *codepoint_size) @cname("GetCodepoint");

<*
 Get next codepoint in a UTF-8 encoded string, 0x3f('?') is returned on failure
*>
extern fn CInt getCodepointNext(ZString text, CInt *codepoint_size) @cname("GetCodepointNext");

<*
 Get previous codepoint in a UTF-8 encoded string, 0x3f('?') is returned on failure
*>
extern fn CInt getCodepointPrevious(ZString text, CInt *codepoint_size) @cname("GetCodepointPrevious");

<*
 Encode one codepoint into UTF-8 byte array (array length returned as parameter)
*>
extern fn ZString codepointToUTF8(CInt codepoint, CInt *utf8_size) @cname("CodepointToUTF8");

// Text strings management functions (no UTF-8 strings, only byte chars)
// NOTE: Some strings allocate memory internally for returned strings, just be careful!
//------------------------------------------------------------------------------------

<*
 Copy one string to another, returns bytes copied
*>
extern fn CInt textCopy(ZString dst, ZString src) @cname("TextCopy");

<*
 Check if two text string are equal
*>
extern fn bool textIsEqual(ZString text1, ZString text2) @cname("TextIsEqual");

<*
 Get text length, checks for '\0' ending
*>
extern fn CUInt textLength(ZString text) @cname("TextLength");

<*
 Text formatting with variables (sprintf() style)
*>
extern fn ZString textFormat(ZString text, ...) @cname("TextFormat");

<*
 Get a piece of a text string
*>
extern fn ZString textSubtext(ZString text, CInt position, CInt length) @cname("TextSubtext");

<*
 Replace text string (WARNING: memory must be freed!)
*>
extern fn CChar *textReplace(ZString text, ZString replace, ZString by) @cname("TextReplace");

<*
 Insert text in a position (WARNING: memory must be freed!)
*>
extern fn CChar* textInsert(ZString text, ZString insert, CInt position) @cname("TextInsert");

<*
 Join text strings with delimiter
*>
extern fn ZString textJoin(ZString* text_list, CInt count, ZString delimiter) @cname("TextJoin");

<*
 Split text into multiple strings
*>
extern fn ZString *textSplit(ZString text, CChar delimiter, CInt* count) @cname("TextSplit");

<*
 Append text at specific position and move cursor!
*>
extern fn void textAppend(CChar* text, ZString append, CInt* position) @cname("TextAppend");

<*
 Find first text occurrence within a string
*>
extern fn CInt textFindIndex(ZString text, ZString find) @cname("TextFindIndex");

<*
 Get upper case version of provided string
*>
extern fn ZString textToUpper(ZString text) @cname("TextToUpper");

<*
 Get lower case version of provided string
*>
extern fn ZString textToLower(ZString text) @cname("TextToLower");

<*
 Get Pascal case notation version of provided string
*>
extern fn ZString textToPascal(ZString text) @cname("TextToPascal");

<*
 Get Snake case notation version of provided string
*>
extern fn ZString textToSnake(ZString text) @cname("TextToSnake");

<*
 Get Camel case notation version of provided string
*>
extern fn ZString textToCamel(ZString text) @cname("TextToCamel");

<*
 Get integer value from text (negative values not supported)
*>
extern fn CInt textToInteger(ZString text) @cname("TextToInteger");

<*
 Get float value from text (negative values not supported)
*>
extern fn float textToFloat(ZString text) @cname("TextToFloat");
