/* Minimal zlib binding for Lua 5.4 (compression only).
   Declares the stable zlib ABI directly so no zlib headers are needed. */
typedef unsigned long uLong;
typedef unsigned long uLongf;
extern int compress2(unsigned char *dest, uLongf *destLen,
                     const unsigned char *source, uLong sourceLen, int level);
extern uLong compressBound(uLong sourceLen);
extern uLong crc32(uLong crc, const unsigned char *buf, unsigned int len);

#define ZLUA_API __attribute__((visibility("default")))
typedef struct lua_State lua_State;
typedef int (*lua_CFunction)(lua_State *L);
extern void lua_pushlstring(lua_State *L, const char *s, unsigned long len);
extern const char *lua_tolstring(lua_State *L, int idx, unsigned long *len);
extern long lua_tointegerx(lua_State *L, int idx, int *isnum);
extern void lua_pushinteger(lua_State *L, long n);
extern void lua_createtable(lua_State *L, int narr, int nrec);
extern void lua_setfield(lua_State *L, int idx, const char *k);
extern void lua_pushcclosure(lua_State *L, lua_CFunction fn, int n);

static int l_compress(lua_State *L) {
  unsigned long len = 0;
  const char *src = lua_tolstring(L, 1, &len);
  long level = lua_tointegerx(L, 2, 0);
  if (level < 0 || level > 9) level = 9;
  uLongf cap = compressBound((uLong)len);
  unsigned char *dst = (unsigned char *)__builtin_malloc(cap ? cap : 1);
  if (!dst) return 0;
  int rc = compress2(dst, &cap, (const unsigned char *)src, (uLong)len, (int)level);
  if (rc == 0) lua_pushlstring(L, (const char *)dst, cap); else lua_pushlstring(L, "", 0);
  __builtin_free(dst);
  return 1;
}
static int l_crc32(lua_State *L) {
  unsigned long len = 0; const char *src = lua_tolstring(L, 1, &len);
  lua_pushinteger(L, (long)crc32(0, (const unsigned char *)src, (unsigned int)len));
  return 1;
}
ZLUA_API int luaopen_zlua(lua_State *L) {
  lua_createtable(L, 0, 2);
  lua_pushcclosure(L, l_compress, 0); lua_setfield(L, -2, "compress");
  lua_pushcclosure(L, l_crc32, 0); lua_setfield(L, -2, "crc32");
  return 1;
}
