# 跨会话消息

[返回文档索引](../README.md) · [Bridge 接口](../Bridge.lua) · [模块接口](../Module.lua)

新的 `Bridge.SessionOnRecv` / `Bridge.SessionSend` 用于本进程其他玩家会话，不经过游戏网络。接收回调的 `sessionId` 是发送方 ID；发送参数的 `sessionId` 是目标 ID，均为稳定会话 ID。

```lua
function DemoModule:onLoad()
    self:sessionOnRecv(function(senderId, data)
        print('收到会话消息', senderId, data)
    end)
end

-- targetSessionId 从其他玩家对象的 sessionId 取得。
local ok, err = self:sessionSend(targetSessionId, { 'notice', 123, true })
if not ok then print(err) end
```

也可直接调用 `Bridge.SessionOnRecv(callback)` 和 `Bridge.SessionSend(targetSessionId, data)`。接收注册返回 LuaEventHandle，支持 Unregister/valid/active；Module 两个大小写代理等价，订阅通过 ownEvent 在卸载时自动注销。模块环境已提供只读 Bridge 接口表。

data 支持 string、number、boolean、显式 nil，以及由这些值组成的一维数组。字符串按原始字节复制，包含内嵌零；数组允许正整数下标和中间空洞，不支持其他键、嵌套 table、函数、userdata 或线程。只复制原始键值，不复制元表，也不推测 Lua 未保存的末尾 nil 长度。

发送时取得快照，后续修改原数组不影响消息。目标会话下一次更新时按入队顺序派发，后台同样接收；可能发生在同一宿主帧，不承诺固定延时。返回 `true, nil` 只表示入队；目标不存在/未就绪/关闭中、目标是自身或数据类型不支持时返回 `false, error`。

每个会话允许多个订阅。每条消息按派发开始时的订阅顺序通知，注销立即生效，新订阅从下一条消息开始接收；回调返回值忽略，错误记录后继续。每个回调得到独立数组副本，互不影响。

没有订阅时消息在派发阶段丢弃；目标关闭时丢弃尚未处理的消息并释放订阅。发送方关闭不撤回已入队消息，回调仍携其原稳定 ID。旧 Bridge.On/Bridge.Send 及对应旧代理不恢复。
