#define NOMINMAX
#include <cmath>
#include <RED4ext/RED4ext.hpp>

namespace
{
constexpr float kPi = 3.14159265358979323846f;

inline float DegToRad(float deg)
{
    return deg * (kPi / 180.0f);
}

inline float RadToDeg(float rad)
{
    return rad * (180.0f / kPi);
}

void ComputeEffectiveFov(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, float* aOut, int64_t a4)
{
    float baseFovDeg = 80.0f;
    float zoomFactor = 1.0f;

    RED4ext::GetParameter(aFrame, &baseFovDeg);
    RED4ext::GetParameter(aFrame, &zoomFactor);
    aFrame->code++;

    float fov = (baseFovDeg <= 1.0f) ? 80.0f : baseFovDeg;
    float zf = (zoomFactor < 1.0f) ? 1.0f : zoomFactor;

    float halfBaseRad = DegToRad(fov * 0.5f);
    float effectiveTanHalfV = std::tan(halfBaseRad) / zf;
    float result = RadToDeg(std::atan2(effectiveTanHalfV, 1.0f)) * 2.0f;

    if (aOut)
    {
        *aOut = result;
    }
}

void ComputeDistScale(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, float* aOut, int64_t a4)
{
    float distToPlayer = 10.0f;
    float zoomFactor = 1.0f;
    float minScale = 0.65f;
    float maxScale = 1.65f;

    RED4ext::GetParameter(aFrame, &distToPlayer);
    RED4ext::GetParameter(aFrame, &zoomFactor);
    RED4ext::GetParameter(aFrame, &minScale);
    RED4ext::GetParameter(aFrame, &maxScale);
    aFrame->code++;

    float zf = (zoomFactor < 1.0f) ? 1.0f : zoomFactor;
    float effDist = (distToPlayer / zf > 3.0f) ? (distToPlayer / zf) : 3.0f;
    float minS = (minScale < maxScale) ? minScale : maxScale;
    float maxS = (minScale > maxScale) ? minScale : maxScale;
    float rawScale = 10.0f / effDist;
    float result = (rawScale < minS) ? minS : ((rawScale > maxS) ? maxS : rawScale);

    if (aOut)
    {
        *aOut = result;
    }
}

void RegisterFunctions()
{
    auto rtti = RED4ext::CRTTISystem::Get();

    RED4ext::CBaseFunction::Flags flags{};
    flags.isNative = true;

    auto fovFunc = RED4ext::CGlobalFunction::Create("TEHP_ComputeEffectiveFov", "TEHP_ComputeEffectiveFov", &ComputeEffectiveFov);
    fovFunc->flags = flags;
    fovFunc->AddParam("Float", "baseFovDeg");
    fovFunc->AddParam("Float", "zoomFactor");
    fovFunc->SetReturnType("Float");
    rtti->RegisterFunction(fovFunc);

    auto scaleFunc = RED4ext::CGlobalFunction::Create("TEHP_ComputeDistScale", "TEHP_ComputeDistScale", &ComputeDistScale);
    scaleFunc->flags = flags;
    scaleFunc->AddParam("Float", "distToPlayer");
    scaleFunc->AddParam("Float", "zoomFactor");
    scaleFunc->AddParam("Float", "minScale");
    scaleFunc->AddParam("Float", "maxScale");
    scaleFunc->SetReturnType("Float");
    rtti->RegisterFunction(scaleFunc);
}
} // namespace

RED4EXT_C_EXPORT bool RED4EXT_CALL Main(RED4ext::v1::PluginHandle aHandle, RED4ext::v1::EMainReason aReason, const RED4ext::v1::Sdk* aSdk)
{
    switch (aReason)
    {
    case RED4ext::v1::EMainReason::Load:
    {
        RED4ext::CRTTISystem::Get()->AddRegisterCallback(&RegisterFunctions);
        break;
    }
    case RED4ext::v1::EMainReason::Unload:
    {
        break;
    }
    }

    return true;
}

RED4EXT_C_EXPORT void RED4EXT_CALL Query(RED4ext::v1::PluginInfo* aInfo)
{
    aInfo->name = L"TaggedEnemyHPBars";
    aInfo->author = L"TaggedEnemyHPBarsAuthor";
    aInfo->version = RED4EXT_V1_SEMVER(1, 0, 0);
    aInfo->runtime = RED4EXT_V1_RUNTIME_VERSION_INDEPENDENT;
    aInfo->sdk = RED4EXT_V1_SDK_VERSION_CURRENT;
}

RED4EXT_C_EXPORT uint32_t RED4EXT_CALL Supports()
{
    return RED4EXT_API_VERSION_1;
}
