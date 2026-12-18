// Offline only. A minimal test double of the SDK calls the aircraft imports.
// Build separately. This DLL must never be copied into X-Plane or an aircraft.
#include <XPLMDataAccess.h>
#include <XPLMProcessing.h>
#include <algorithm>
#include <cstring>

namespace {
struct Ref {
    char name[128]{};
    int count{};
    float values[632]{};
};
Ref refs[32]{};
XPLMFlightLoop_f callback{};
void* context{};
int ticks{}, registrations{};
int foreignAccesses{}, nativeWrites{};
bool native(const char* name) {
    constexpr char prefix[]="Strato/777/native/";
    return std::strncmp(name,prefix,sizeof(prefix)-1)==0;
}
}
extern "C" __declspec(dllexport) int foreign_accesses() {return foreignAccesses;}
extern "C" __declspec(dllexport) int native_writes() {return nativeWrites;}
extern "C" __declspec(dllexport) float* define_array(const char* name, int size) {
    if (size < 1 || size > 632 || std::strlen(name) >= sizeof(Ref::name)) return nullptr;
    for (auto& r : refs) {
        if (!r.count) {
            std::strcpy(r.name, name);
            r.count = size;
            return r.values;
        }
    }
    return nullptr;
}
extern "C" __declspec(dllexport) int advance() {
    if (!callback || registrations != 1) return 0;
    return callback(1.f/60, 1.f/60, ++ticks, context) == -1.f ? ticks : -1;
}
XPLMDataRef XPLMFindDataRef(const char* name) {
    if(!native(name))++foreignAccesses;
    for (auto& r : refs) if (std::strcmp(r.name, name) == 0) return reinterpret_cast<XPLMDataRef>(&r);
    return nullptr;
}
int XPLMCanWriteDataRef(XPLMDataRef ref) {
    return ref && std::strstr(reinterpret_cast<Ref*>(ref)->name, "_out");
}
int XPLMGetDatavf(XPLMDataRef ref, float* out, int offset, int count) {
    auto& r = *reinterpret_cast<Ref*>(ref);
    if (!out) return r.count;
    count = std::max(0, std::min(count, r.count-offset));
    if (count) std::copy_n(r.values+offset, count, out);
    return count;
}
void XPLMSetDatavf(XPLMDataRef ref, float* in, int offset, int count) {
    auto& r = *reinterpret_cast<Ref*>(ref);
    if(!native(r.name) || !XPLMCanWriteDataRef(ref))++foreignAccesses;
    else ++nativeWrites;
    if (XPLMCanWriteDataRef(ref) && offset >= 0 && count >= 0 && offset+count <= r.count)
        std::copy_n(in, count, r.values+offset);
}
void XPLMRegisterFlightLoopCallback(XPLMFlightLoop_f fn, float interval, void* ctx) {
    ++registrations;
    if (interval == -1.f) { callback = fn; context = ctx; }
}
void XPLMUnregisterFlightLoopCallback(XPLMFlightLoop_f fn, void* ctx) {
    if (callback == fn && ctx == context) { callback = nullptr; --registrations; }
}

// Small navigation database for end-of-development route scenarios.
#include <XPLMNavigation.h>
#include <XPLMUtilities.h>
#include <cstdlib>
void XPLMGetSystemPath(char* out) {
    auto p=std::getenv("NG_TEST_SIM_ROOT");
    std::strncpy(out,p?p:".",511);
    out[511]=0;
}
namespace {
struct Fix { const char* id; int type; float lat,lon; int frequency; };
constexpr Fix fixes[]={
    {"KSFO",1,37.619f,-122.375f,0}, {"KLAX",1,33.942f,-118.408f,0},
    {"KPDX",1,45.5898f,-122.5951f,0}, {"KSEA",1,47.449f,-122.309f,0},
    {"BTG",4,45.748f,-122.592f,11660}, {"BTG",1024,45.748f,-122.592f,11660},
    {"BTG",512,-10.f,34.f,0}, {"OLM",4,46.9716f,-122.902f,11340}, {"OLM",512,20.f,42.f,0}, {"TEST1",512,46.12f,-122.50f,0}
};
}
XPLMNavRef XPLMGetFirstNavAid() { return 0; }
XPLMNavRef XPLMGetNextNavAid(XPLMNavRef ref) {
    return ref+1<int(sizeof(fixes)/sizeof(fixes[0])) ? ref+1 : XPLM_NAV_NOT_FOUND;
}
void XPLMGetNavAidInfo(XPLMNavRef ref,XPLMNavType* t,float* lat,float* lon,float*,int* freq,
                       float*,char* id,char*,char*) {
    const auto& f=fixes[ref];
    *t=f.type; *lat=f.lat; *lon=f.lon; *freq=f.frequency; std::strcpy(id,f.id);
}
