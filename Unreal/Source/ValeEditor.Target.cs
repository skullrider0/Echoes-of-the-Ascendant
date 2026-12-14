using UnrealBuildTool;

public class ValeEditorTarget : TargetRules
{
    public ValeEditorTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Editor;
        DefaultBuildSettings = BuildSettingsVersion.V5;
        ExtraModuleNames.Add("Vale");
    }
}
