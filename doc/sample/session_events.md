# 会话事件与回收

[返回文档索引](../README.md) · [事件接口](../WinMgr.lua)

事件按注册它的 Lua 所属会话过滤，只收到该会话的事件。场景变化回调在末尾追加 `sessionId`，其他事件参数保持；Module 的同名代理保留相同参数：

| 事件 | 回调参数 |
|---|---|
| `OnSceneStateChanged` | `sceneType, sceneState, sessionId` |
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

每个会话仅有一套 Lua 虚拟机，供 UI 与自动战斗共用，不同玩家会话仍各自独立。关闭时先注销事件、释放回调引用，清理扩展 UI 及原生窗口的 Lua 绑定，再关闭唯一虚拟机并移除会话。其他仍存活会话持有的该玩家引用随后读取字段会返回 `nil`。
