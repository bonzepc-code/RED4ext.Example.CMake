#define NOMINMAX
#include <cmath>
#include <algorithm>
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

void ProjectAndScale(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, RED4ext::DynArray<float>* aOut, int64_t a4)
{
    RED4ext::DynArray<float> p;
    RED4ext::GetParameter(aFrame, &p);
    aFrame->code++;

    if (!aOut)
    {
        return;
    }

    aOut->Clear();

    if (p.size < 23)
    {
        aOut->PushBack(0.0f);
        return;
    }

    float relX = p[0] - p[3];
    float relY = p[1] - p[4];
    float relZ = p[2] - p[5];

    float z = relX * p[9] + relY * p[10] + relZ * p[11];
    if (z <= 0.1f)
    {
        aOut->PushBack(0.0f);
        return;
    }

    float x = relX * p[6] + relY * p[7] + relZ * p[8];
    float y = relX * p[12] + relY * p[13] + relZ * p[14];

    float halfVFovRad = DegToRad(p[15] * 0.5f);
    float tanHalfVFov = std::tan(halfVFovRad);

    constexpr float screenW = 1920.0f;
    constexpr float screenH = 1080.0f;
    float tanHalfHFov = tanHalfVFov * (screenW / screenH);

    float ndcX = x / (z * tanHalfHFov);
    float ndcY = y / (z * tanHalfHFov);

    float screenX = (ndcX + 1.0f) * 0.5f * screenW;
    float screenY = (1.0f - ndcY) * 0.5f * screenH;

    if (screenX <= -200.0f || screenX >= 2120.0f || screenY <= -200.0f || screenY >= 1280.0f)
    {
        aOut->PushBack(0.0f);
        return;
    }

    float zf = (p[17] < 1.0f) ? 1.0f : p[17];
    float effDist = (p[16] / zf > 3.0f) ? (p[16] / zf) : 3.0f;
    float minS = (p[18] < p[19]) ? p[18] : p[19];
    float maxS = (p[18] > p[19]) ? p[18] : p[19];
    float rawScale = 10.0f / effDist;
    float distScale = (rawScale < minS) ? minS : ((rawScale > maxS) ? maxS : rawScale);

    float scaledW = p[20] * distScale;
    float scaledH = p[21] * distScale;
    float marginLeft = screenX - (scaledW * 0.5f);
    float marginTop = screenY - scaledH - p[22];

    aOut->PushBack(1.0f);
    aOut->PushBack(marginLeft);
    aOut->PushBack(marginTop);
    aOut->PushBack(scaledW);
    aOut->PushBack(scaledH);
}

void RegisterFunctions()
{
    auto rtti = RED4ext::CRTTISystem::Get();

    RED4ext::CBaseFunction::Flags flags{};
    flags.isNative = true;

    auto fovFunc = RED4ext::CGlobalFunction::Create("TaggedEnemyHPBars.TEHP_ComputeEffectiveFov", "TaggedEnemyHPBars.TEHP_ComputeEffectiveFov", &ComputeEffectiveFov);
    fovFunc->flags = flags;
    fovFunc->AddParam("Float", "baseFovDeg");
    fovFunc->AddParam("Float", "zoomFactor");
    fovFunc->SetReturnType("Float");
    rtti->RegisterFunction(fovFunc);

    auto projFunc = RED4ext::CGlobalFunction::Create("TaggedEnemyHPBars.TEHP_ProjectAndScale", "TaggedEnemyHPBars.TEHP_ProjectAndScale", &ProjectAndScale);
    projFunc->flags = flags;
    projFunc->AddParam("array:Float", "params");
    projFunc->SetReturnType("array:Float");
    rtti->RegisterFunction(projFunc);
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
    aInfo->runtime = RED4EXT_V1_RUNTIME_VERSION_LATEST;
    aInfo->sdk = RED4EXT_V1_SDK_VERSION_CURRENT;
}

RED4EXT_C_EXPORT uint32_t RED4EXT_CALL Supports()
{
    return RED4EXT_API_VERSION_1;
}
