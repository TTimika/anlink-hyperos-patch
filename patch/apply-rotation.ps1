# 13) 旋转控制：Android 14+ 的 IWindowManager.freezeRotation(thawRotation)
#     从 (rotation)/() 变成 (displayId, rotation)/(displayId)。
#     AnLink 按老签名反射必然 NoSuchMethodException -> 静默失败。
#     改为两级自适应：先试老签名，失败再试新签名（scrcpy 同款做法）。
$wmTarget = Join-Path $SmaliDir "ink\anl\wrappers\WindowManager.smali"
if (-not (Test-Path $wmTarget)) { throw ("找不到 " + $wmTarget) }
$nl = [Environment]::NewLine
$wmText = [IO.File]::ReadAllText($wmTarget, [Text.Encoding]::UTF8)

if ($wmText.IndexOf("freezeRotation2arg") -lt 0) {
    # 13a) 新增两个字段
    $fieldAnchor = ".field private freezeRotationMethod:Ljava/lang/reflect/Method;"
    if ($wmText.IndexOf($fieldAnchor) -lt 0) { throw "WindowManager 缺少 freezeRotationMethod 字段锚点" }
    $newFields = $fieldAnchor + $nl + $nl +
        ".field private freezeRotation2arg:Ljava/lang/reflect/Method;" + $nl + $nl +
        ".field private thawRotation1arg:Ljava/lang/reflect/Method;"
    $wmText = $wmText.Replace($fieldAnchor, $newFields)

    # 13b) 替换四个方法：getter 两个 + public 两个
    foreach ($pair in @(
        @(".method private getFreezeRotationMethod()Ljava/lang/reflect/Method;", "13-getFreezeRotationMethod"),
        @(".method private getThawRotationMethod()Ljava/lang/reflect/Method;", "13-getThawRotationMethod"),
        @(".method public freezeRotation(I)V", "13-freezeRotation"),
        @(".method public thawRotation()V", "13-thawRotation")
    )) {
        $r = Get-MethodRange $wmText $pair[0]
        $fragFile = Join-Path $PatchDir ($pair[1] + ".smali")
        if (-not (Test-Path $fragFile)) { throw ("缺少补丁片段 " + $pair[1]) }
        $wmText = $wmText.Substring(0, $r.Start) + (Read-Fragment ($pair[1] + ".smali")) + $wmText.Substring($r.End)
    }
    [IO.File]::WriteAllText($wmTarget, $wmText, $utf8NoBom)
}
