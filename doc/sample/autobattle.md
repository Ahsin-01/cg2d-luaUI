# 自动战斗模块与回调

[返回文档索引](../README.md) · [自动战斗接口](../autobattle_docs.lua) · [模块接口](../Module.lua)

`WinMgr.OnAutoBattleEvent(callback)` 注册本会话唯一的自动战斗处理器，回调接收 `(battleInfo, playerData)`，可从 `playerData.sessionId` 取得会话 ID。返回 `LuaEventHandle`，支持 `Unregister()`、`valid`、`active`。

新注册替换并注销旧注册；旧句柄随后注销不会影响新注册，也不会恢复已替换的处理器。回调内注销或替换从下次派发生效，本次仍按已调用回调的返回值处理。

回调按既有策略调用 `battleInfo.SendAction(...)`，完成后返回数值 1，未处理返回 0。原判定是返回值可转数字且转为整数后非零；布尔 true 不表示接纳。无回调、未接纳或回调异常沿原流程停用自动模式，不自动补发动作。

```lua
function BattleModule:onLoad()
    self:onAutoBattleEvent(function(battleInfo, playerData)
        -- 在此调用自己的策略；未处理时停用自动模式。
        return 0
    end)
end
```

`self:OnAutoBattleEvent` 是同名代理，模块卸载自动注销自己的注册。直接使用 `WinMgr.OnAutoBattleEvent` 时自行持有句柄并注销。数据结构见 [WinMgr.lua](../WinMgr.lua)，策略辅助函数与动作编号见[autobattle_docs.lua](../autobattle_docs.lua)。

客户端只加载 `luaUI/init.lua`，由 ModuleConfig 先加载 `modules/autobattle.lua`，随后加载其他已配置模块。自动战斗辅助函数与随机种子仍在原生初始化时准备，模块重载不重新播种；不再直接加载旧 `lua/autobattle_base.lua`。

`autobattle` 模块返回 ModuleBase 派生类，在 onLoad 中通过 `self:onAutoBattleEvent` 注册默认策略，卸载时由 ownEvent 注销。常量、辅助函数和策略上下文属于模块环境；ModuleSystem 明确提供 bit 及原生 CheckTarget/GetTime/LogToFile/TakeRandomTarget/CheckAndGetTarget，不依赖首次加载时临时注入。

```lua
ModuleSystem:reloadModule('autobattle')
ModuleSystem:unloadModule('autobattle')
ModuleSystem:loadModule('autobattle')
```

新注册仍替换旧处理器；卸载该模块不会恢复之前被替换的处理器。未安装其他处理器时，下一次自动动作按原流程停用自动模式。

自定义策略迁为 `modules/autobattle/strategy.lua`（相对 luaUI 目录），仍按每次自动动作加载并返回策略函数；当前未提供该文件，不创建固定成功或默认策略。loadfile 包装保留 mode 和独立执行环境参数，策略在模块构建的 ctx 中执行，简化策略与原返回合同保持。

旧 `lua/init.lua`、`lua/ui.lua` 按用户要求保留，不由当前入口加载。已迁移的脚本与文档使用 GBK，保留原换行；ModuleConfig 的用户现有配置顺序和 LF 换行保持。

UI 入口与自动战斗共享 VM 全局环境和 math 随机状态；UI 调用 random/randomseed 可能影响后续策略随机结果。ModuleSystem 原有独立模块环境及 globals 显式注入方式保持。已移除 Bridge.On/Bridge.Send 及 Module 代理，使用共享函数、表或现有模块接口交互。
