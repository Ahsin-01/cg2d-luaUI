# 文件音乐

[返回文档索引](../README.md) · [音乐接口](../WinMgr.lua) · [模块接口](../Module.lua)

`WinMgr.PlayBGMFile(path, options)` 支持 WAV、MP3、Ogg Vorbis。path 是 `luaUI/audio` 内的 GBK 相对路径，不接受绝对路径或越出资源目录的路径；`mode` 和布尔值 `loop` 均必填，没有默认值。

| mode | 行为 |
|---|---|
| replace | 替换旧前台文件音乐并抑制场景音乐输出；后续实际场景切曲或停止会将它置为 replaced |
| takeover | 同样接管前台，但场景切曲或停止不结束它；停止或自然结束后恢复当前场景音乐输出 |
| independent | 与场景音乐及其他文件音乐并行，不占用前台 |

replace 与 takeover 共用一个前台位置，新前台替换旧前台；independent 各自独立。三种模式均跟随游戏音乐开关和音量，静音不暂停进度。loop=true 无限循环，false 播放一次。

成功返回 `handle, nil`；资源、路径或设备失败返回 `nil, err`，参数类型或选项错误抛出 Lua 错误。`handle:GetState()` 返回 playing、stopped、finished 或 replaced。`handle:Stop()` 幂等并返回 true；已结束状态保持，不影响后来替换它的新句柄。

直接调用 WinMgr 时须自行持有句柄，GC 会停止播放并释放状态。Module 的 `self:playBGMFile` / `self:PlayBGMFile` 会通过 own 持有成功句柄，并在卸载时自动 Stop；失败不登记资源。

```lua
local bgm, err = self:playBGMFile('主题曲.ogg', {
    mode = 'takeover',
    loop = true,
})
if not bgm then
    print(err)
end
-- bgm:Stop() 可提前停止；模块卸载也会自动停止。
```
