// Linux and Apple systems only, force-included in front of Lua's unmodified sources (see CMakeLists.txt).
// GameMaker writes included files with lower-case names there ("Enemy.lua" ships as "enemy.lua"). Its own file
// functions hide that; Lua's fopen (dofile, loadfile, io.open, io.lines and require with package.path) does not.
// When a file opened for reading does not exist under the given name, try the same path with the file name in lower
// case, then with its folders too, one by one from the end. A file that exists under its exact name always wins.
#pragma once
#include <cerrno>
#include <cstdio>
#include <string>

static inline FILE* gmlua_fopen_read(const char* path, const char* mode, FILE* reuse)
{
    FILE* file = reuse ? std::freopen(path, mode, reuse) : std::fopen(path, mode);
    if (file || errno != ENOENT || mode[0] != 'r' || std::string(mode).find('+') != std::string::npos) return file;
    std::string name = path;
    bool changed = false;
    for (size_t i = name.size(); i-- > 0;)
    {
        char& c = name[i];
        if (c >= 'A' && c <= 'Z') { c = (char)(c - 'A' + 'a'); changed = true; }
        if ((c == '/' || i == 0) && changed)
        {
            if ((file = std::fopen(name.c_str(), mode))) return file;
            changed = false;
        }
    }
    errno = ENOENT;
    return nullptr;
}

#define fopen(path, mode) gmlua_fopen_read(path, mode, nullptr)
#define freopen(path, mode, file) gmlua_fopen_read(path, mode, file)
