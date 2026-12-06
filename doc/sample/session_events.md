# 会话事件与回收

[返回文档索引](../README.md) · [事件接口](../WinMgr.lua)

事件按注册它的 Lua 所属会话过滤，只收到该会话的事件。场景变化回调在末尾追加 `sessionId`，其他事件参数保持；Module 的同名代理保留相同参数：

| 事件 | 回调参数 |
|---|---|
| `OnSceneStateChanged` | `sceneType, sceneState, sessionId` |
| `OnSessionActiveStateChange` | `isActive`，所属会话激活为 true，切出为 false |
| `OnWindowOpen` / `OnWindowClose` | `winId` |
| `OnWindowFocusChanged` | `focusWinId, blurWinId` |
| `OnMouseWheel` | `x, y, delta` |
| `OnChatMessage` | `message` |

场景变化的 `sessionId` 来自事件所属会话，与 `window.sessionId` 含义一致，不受前台会话切换影响。前两个参数顺序不变，旧双参数回调继续可用；玩家数据尚未就绪时查询仍可能返回 `nil`。

```lua
self:onSceneStateChanged(function(sceneType, sceneState, sessionId)
    local player = Player.GetBySessionId(sessionId)
    if player then
        print(sessionId, player.account, sceneType, sceneState)
    end
end)
```

直接使用 `WinMgr.OnSceneStateChanged` 时回调参数相同，须自行持有并注销事件句柄。

新窗口事件中可通过 `WinMgr.FindWindow(winId)` 取得窗口，再读取 `window.sessionId`。关闭事件中的窗口可能已经失效，不能依赖此时查窗口取得会话 ID。

## 会话激活状态变化

```lua
local handle = WinMgr.OnSessionActiveStateChange(function(isActive)
    print(isActive)
end)

-- 不再接收时注销。
handle:Unregister()
```

模块中优先使用代理，由模块卸载自动注销：

```lua
self:onSessionActiveStateChange(function(isActive)
    print(isActive)
end)
```

大写别名 `self:OnSessionActiveStateChange(callback)` 行为相同。允许多个订阅，按注册顺序调用；注销立即生效，派发期间新增订阅从下次事件生效。回调返回值忽略，回调错误记录后继续其他订阅。

实际切换成功后，先向原会话通知 `false`，再向新会话通知 `true`，其他会话不接收。回调时有效玩家对象的 `isActive` 已更新。重复激活当前会话、切换失败均不触发；注册不会立即通知初始状态，需要时自行读取 `player.isActive`。

标题栏切换、`player:ActiveSession()`、新建会话成功切入及关闭当前会话前切到邻居都会通知。回调内调用 `ActiveSession()` 仍只是入队，新请求下一帧处理。事件与系统窗口焦点无关，Lua 归属不变。

首个会话初始化、关闭最后一个会话和退出客户端时不额外通知激活状态；已开始关停的会话不再调用脚本。

## 会话回收

每个会话仅有一套 Lua 虚拟机，供 UI 与自动战斗共用，不同玩家会话仍各自独立。关闭时先注销事件、释放回调引用，清理扩展 UI 及原生窗口的 Lua 绑定，再关闭唯一虚拟机并移除会话。其他仍存活会话持有的该玩家引用随后读取字段会返回 `nil`。
