# 鼠标滚轮事件

[返回文档索引](../README.md) · [窗口接口](../WinMgr.lua) · [模块接口](../Module.lua)

`WinMgr.OnMouseWheel(callback)` 订阅所属会话的垂直滚轮，返回 `LuaEventHandle`，可通过 `handle:Unregister()` 注销。仅前台会话在窗口允许输入时接收；派发时已切至后台或窗口输入门禁关闭，则丢弃尚未处理的滚轮。

回调为 `function(x, y, delta)`：x、y 是该条滚轮消息发生时的游戏坐标，与游戏 UI 使用同一坐标系，已换算客户区偏移和窗口缩放；入队后保留该坐标，不会被随后鼠标移动覆盖。delta 是单条消息的整数增量，正数向上、负数向下，常见一格为 120；不预先除以 120，也不合并相反方向。事件在主循环中、默认滚动之前按注册顺序派发。

- 返回布尔 `true`：拦截该条滚轮，停止后续订阅，原生窗口和 Lua 控件均不处理该条。
- 返回 `false` 或 `nil`：继续后续订阅；均未拦截时执行默认滚动。其他返回类型也不拦截。
- 回调报错：记录错误并继续，不吞掉该条滚轮。
- 回调中注销立即生效；新订阅从下一条消息开始接收。

Module 代理使用 `ownEvent`，模块卸载时自动注销，大小写入口等效：

```lua
function DemoModule:onLoad()
    self:onMouseWheel(function(x, y, delta)
        print('鼠标坐标和滚轮增量', x, y, delta)
        return false -- 需要接管默认滚动时返回 true
    end)
end
-- 也可使用 self:OnMouseWheel(callback)
```
