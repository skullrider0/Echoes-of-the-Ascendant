using UnrealBuildTool;

public class ValeTarget : TargetRules
{
    public ValeTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Game;
        DefaultBuildSettings = BuildSettingsVersion.V5;
        ExtraModuleNames.Add("Vale");
    }
}
