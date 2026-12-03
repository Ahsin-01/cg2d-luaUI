# 窗口与元素

[返回文档索引](../README.md) · [窗口接口](../WinMgr.lua) · [常量](../CONST.lua)

## 窗口事件与资源归属

新打开的窗口可通过模块代理订阅，句柄在模块卸载时自动注销：

```lua
function DemoModule:onLoad()
    self:onWindowOpen(function(winId)
        local window = self:findWindow(winId)
        if window then
            print('窗口打开', window.id, window.count)
        end
    end)
end
```

`WinMgr.OnWindowOpen(callback)` 覆盖原生和扩展窗口，在创建后的下一次 UI 更新派发，只传窗口 ID。复用已有窗口、置前、隐藏后重新显示不会触发；派发前已经关闭或被替换的窗口会被跳过。直接注册的句柄用 `handle:Unregister()` 注销。

`self:findWindow(id)` 只查询，不接管窗口；`self:newWindow(param)` 无论新建还是复用，都会接管返回窗口，在卸载时关闭。`ownWindow` 显式接管窗口，`releaseWindow` 解除接管并关闭。按 ID 重开后的窗口也可能被原引用关闭。

`ownEvent` 自动清理的是带 `Unregister` 方法的客户端事件句柄。`GlobalEvent:add` 返回普通句柄，需要通过 `self:defer(function() event:remove(handle) end)` 注册清理。

## 窗口与元素统一引用

窗口的 `category` 可在创建参数、`Set` 或直接赋值中设置并读回，按有符号 8 位保存。原生窗口仅创建时从类别表初始化，扩展窗口默认 0；复用窗口时未填保持原值，后续直接读取实例属性。修改类别本身不立即关闭窗口。

`WinMgr.NewWindow`、`WinMgr.FindWindow` 和所有窗口回调均使用 `LuaWindow`；原生、Lua创建及无 Lua 绑定的扩展窗口不再分成不同返回类型。

- 窗口引用保存窗口 ID，元素引用保存窗口 ID 和 `elementId`，每次访问解析当前对象；GC 不销毁 UI。
- `window.valid`、`element.valid` 用于判断当前是否存在。窗口关闭或元素删除后失效；同 ID 重开或重建后，旧引用会指向新对象。
- 窗口失效后 `id/winId` 仍可读；当前实现中，失效元素的 `id/controlId/elementId` 返回 nil，需预先保存 ID。
- 窗口普通操作失败返回 false，AddXXX 在窗口失效时返回 nil；查找缺失返回 nil。`element:Set(...)` 在元素失效时返回 false，直接属性赋值则报错。
- 所有窗口均可修改、新增、删除和清空元素；原生业务遇到缺失元素会跳过对应操作。

## 元素 ID、数量与排序

创建参数使用 `elementId`，不要把图片的 `image/id` 参数当元素身份：

| 创建时传入 | 处理 |
|---|---|
| 不填、nil、0、空字符串 | 从 10000 开始使用跨窗口共享的全局自增 ID |
| 1..4294967295 的整数 | 原样作为该窗口中的 ID，已占用时报错 |
| 负数、小数、非空字符串、布尔、table 等 | 参数错误 |

自动分配遇到目标窗口中已占用的 ID 会继续递增；显式 ID 不推进自动计数。同一个 ID 可出现在不同窗口，删除后也可重用。元素创建后 `elementId/id/controlId` 为同一身份的只读别名。

```lua
local status, window = self:newWindow({
    id = 10501, x = 100, y = 100, width = 240, height = 120
})
local title = window:FindElementById(1001)
if not title then
    title = window:AddText({
        elementId = 1001, seqNo = 10,
        x = 8, y = 8, text = '示例', font = 0
    })
end
if title then
    title.text = '新的标题'
end
local sameTitle = window.elements[1001]
-- window:RemoveElement(1001) -- 删除该元素；若为容器，同时删除子孙
-- window:ClearChildren()     -- 清空全部元素，保留窗口属性和窗口回调
```

- `window:FindElementById(id)` 与 `window.elements[id]` 均按 ID 查找；不是第几个元素。查询不会自动创建对象或 Lua 绑定。
- `FindElementById(0/nil/空字符串)` 返回 nil；`RemoveElement` 对这些值返回 false，非法 ID 报错。
- `window.count` 和 `#window.elements` 是全部有效元素数量，包含容器子孙。集合不是连续数组，不支持通过 pairs/ipairs 遍历；脚本需要自行保存所用 ID。
- 绘制和鼠标处理按 `seqNo` 从小到大，同值按 `elementId` 排序。Lua新增元素默认取窗口内最小seqNo减1，空窗口为0，后添加者优先命中并位于同层前方；需要固定顺序时显式指定int32范围的seqNo。原生原型序号不变。
- Lua 修改 `seqNo` 自动调用内部重排接口，无需也没有独立的 Lua `notifyUpdate()` 方法。元素遍历中修改会写 m_log 并报错，恢复原 seqNo；不能在元素的绘制、更新或鼠标回调内修改排序。
- 回调中删除立即失效，新增元素下一轮才参与遍历；新增时若还指定 seqNo，同样受遍历中禁止重排的限制。

## 属性与回调

属性可直接赋值，或用 `Set({字段=值})` 更新。位置、大小、可见性、seqNo、name、hitable、只读 mouseState 和 parentId 属于公共元素属性；文本、字体、图片、地图及滚动属性按具体元素类型提供。

窗口与元素均可保存扩展属性，值仅允许字符串或 int32 整数。例如 `window.pageNo = 2`、`element.tag = '标题'`。不支持存入 table、布尔、函数、userdata 或 nil；内置参数如 shapes、imageRect 和回调按各自接口处理。复杂状态放在模块的 `self.state`，不挂到窗口上。

| 对象 | 回调签名 |
|---|---|
| 窗口 onUpdate/update、onDraw/draw | function(window)，返回值忽略 |
| 窗口 onEvent | function(window, elementId, flags) |
| 元素 onUpdate、onDraw | function(element)，返回值忽略 |
| 元素 onEvent/onClick/onPress/onHover/onLeave/onDrag/onDrop | function(element, flags) |
| 输入框 onChange/onEnter | function(element, text) |

回调引用由 UI 对象持有，关闭/删除及脚本退出时释放。设置回调为函数进行替换，直接写 `element.onClick = nil` 清除；`Set({onClick=nil})` 中该字段实际不存在，不能用来清除。窗口的 update/onUpdate、draw/onDraw 是别名，不要在同一张参数表中同时设置。

`flags` 是 `CONST.MouseFlags` 位组合；鼠标/文本事件用 true 表示消费，false/nil 表示未消费。Lua 数字 0 仍是真值，不要用 0 代替 false。`onClick` 对应左键按下，`onDrag` 对应拖动移动，`onDrop` 对应结束；坐标从 `CONST.Mouse.x/y` 读取，Map 控件另提供地图坐标。纯 LEAVE 事件只调用 onLeave。

## 类型编号

当前 `element.type` 与 `CONST.UIControl.TYPE` 对应项统一使用原生 WindowElementType 编号，可直接比较。UIControl 仅为保留的常量表名：

| 类型 | element.type | CONST.UIControl.TYPE |
|---|---:|---|
| 事件区域 | 0 | NONE=0 |
| 图形 | 1 | IMAGE=1 |
| 动画 | 2 | ANIME=2 |
| 文本 | 3 | TEXT=3 |
| 鼠标区域 | 4 | 无对应项 |
| 输入框 | 5 | TEXT_INPUT=5 |
| 输入光标 | 6 | 无对应项 |
| 数字图片文本 | 7 | 无对应项 |
| PNG | 8 | PNG_IMAGE=8 |
| 画布 | 9 | CANVAS=9 |
| 地图 | 10 | MAP=10 |
| 滚动容器 | 11 | SCROLL_VIEW=11 |
