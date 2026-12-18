#include "systems.hpp"
#include "air.hpp"
#include "press.hpp"
#include "ice.hpp"
#include "approach.hpp"
#include "autoland.hpp"
#include "route.hpp"
#include "fmcdb.hpp"
#include "vnav.hpp"
#include "flight_guidance.hpp"
#include "start.hpp"
#include "controls.hpp"
#include <XPLMDataAccess.h>
#include <XPLMPlugin.h>
#include <XPLMProcessing.h>
#include <cstring>

namespace {
constexpr int maxCount = 13;
struct Channel {
    const char* nameIn;
    const char* nameOut;
    int count;
    ng::Solver solve;
    XPLMDataRef input = nullptr, output = nullptr;

    // Bind lazily. Aircraft scripts may initialize after XPluginEnable.
    void step() noexcept {
        if (!input) input = XPLMFindDataRef(nameIn);
        if (!output) output = XPLMFindDataRef(nameOut);
        if (!input || !output) return;
        float data[maxCount]{};
        if (XPLMGetDatavf(input, data, 0, count) != count ||
            XPLMGetDatavf(output, nullptr, 0, 0) != count || !XPLMCanWriteDataRef(output)) return;
        for (int i = 0; i < count; ++i) data[i] = float(ng::reply(solve, i, data[i]));
        XPLMSetDatavf(output, data, 0, count);
    }
    void reset() noexcept {
        if (output && XPLMCanWriteDataRef(output) && XPLMGetDatavf(output, nullptr, 0, 0) == count) {
            float empty[maxCount]{};
            XPLMSetDatavf(output, empty, 0, count);
        }
        input = output = nullptr;
    }
};
Channel channels[] = {
    {"Strato/777/native/v1/controls_in", "Strato/777/native/v1/controls_out", 3, ng::controls},
    {"Strato/777/native/v1/start_in", "Strato/777/native/v1/start_out", 2, ng::start},
    {"Strato/777/native/v1/autoland_in", "Strato/777/native/v1/autoland_out", 8, ng::autoland},
    {"Strato/777/native/v1/ice_in", "Strato/777/native/v1/ice_out", 13, ng::ice},
    {"Strato/777/native/v1/press_in", "Strato/777/native/v1/press_out", 8, ng::press},
    {"Strato/777/native/v2/air_in", "Strato/777/native/v2/air_out", 13, ng::air},
    {"Strato/777/native/v1/approach_in", "Strato/777/native/v1/approach_out", 7, ng::approach},
    {"Strato/777/native/v1/hyd_in",  "Strato/777/native/v1/hyd_out",  13, ng::hydraulic},
    {"Strato/777/native/v1/elec_in", "Strato/777/native/v1/elec_out", 7, ng::electrical},
    {"Strato/777/native/v1/fuel_in", "Strato/777/native/v1/fuel_out", 13, ng::fuel},
};
struct VerticalWorker {
    XPLMDataRef input{},output{};
    ng::vnav::DepartureSpeed speed{};
    void step() noexcept {
        if(!input) input=XPLMFindDataRef("Strato/777/native/v1/vnav_in");
        if(!output) output=XPLMFindDataRef("Strato/777/native/v1/vnav_out");
        if(!input || !output || !XPLMCanWriteDataRef(output) ||
            XPLMGetDatavf(output,nullptr,0,0)!=ng::vnav::results) return;
        ng::vnav::Inputs snapshot{};
        if(XPLMGetDatavf(input,snapshot.data(),0,ng::vnav::size)!=ng::vnav::size || snapshot[0]==0) return;
        speed.update(snapshot);
        auto reply=ng::vnav::solve(snapshot);
        XPLMSetDatavf(output,reply.data(),0,ng::vnav::results);
    }
    void reset() noexcept {
        ng::vnav::Outputs empty{};
        speed={};
        if(output && XPLMCanWriteDataRef(output) && XPLMGetDatavf(output,nullptr,0,0)==ng::vnav::results)
            XPLMSetDatavf(output,empty.data(),0,ng::vnav::results);
        input=output=nullptr;
    }
} verticalWorker;
struct FlightWorker {
    XPLMDataRef input{},output{};
    void step() noexcept {
        if(!input)input=XPLMFindDataRef("Strato/777/native/v1/guidance_in");
        if(!output)output=XPLMFindDataRef("Strato/777/native/v1/guidance_out");
        ng::flight::Input x{};
        if(!input || !output || !XPLMCanWriteDataRef(output) ||
           XPLMGetDatavf(output,nullptr,0,0)!=int(ng::flight::Output{}.size()) ||
           XPLMGetDatavf(input,x.data(),0,int(x.size()))!=int(x.size()) || x[0]==0)return;
        auto y=ng::flight::solve(x);
        XPLMSetDatavf(output,y.data(),0,int(y.size()));
    }
    void reset() noexcept {
        ng::flight::Output empty{};
        if(output && XPLMCanWriteDataRef(output) && XPLMGetDatavf(output,nullptr,0,0)==int(empty.size()))
            XPLMSetDatavf(output,empty.data(),0,int(empty.size()));
        input=output=nullptr;
    }
} flightWorker;
ng::route::Worker routeWorker;
ng::fmc::Service navData;
bool enabled = false;
float process(float, float, int, void*) {
    routeWorker.step();
    navData.step();
    verticalWorker.step();
    flightWorker.step();
    for (auto& channel : channels) channel.step();
    return -1.0f;
}
}

PLUGIN_API int XPluginStart(char* name, char* signature, char* description) {
    std::strcpy(name, "NextGen 777 Systems");
    std::strcpy(signature, "nextgen.b77w.systems.v1");
    std::strcpy(description, "777-300ER route, LNAV and systems worker for XLua");
    return 1;
}
PLUGIN_API int XPluginEnable() {
    if (!enabled) XPLMRegisterFlightLoopCallback(process, -1.0f, nullptr);
    enabled = true;
    return 1;
}
PLUGIN_API void XPluginDisable() {
    if (!enabled) return;
    XPLMUnregisterFlightLoopCallback(process, nullptr);
    routeWorker.reset();
    navData.reset();
    verticalWorker.reset();
    flightWorker.reset();
    for (auto& channel : channels) channel.reset();
    enabled = false;
}
PLUGIN_API void XPluginStop() { XPluginDisable(); }
PLUGIN_API void XPluginReceiveMessage(XPLMPluginID, int, void*) {}
