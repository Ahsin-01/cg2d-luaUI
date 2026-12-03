# LuaUI 架构文档

接口核对日期：2026-10-20。按当前客户端源码及本目录模块框架说明；此目录用于文档和接口补全，不应通过 dofile 加载。

## 入口

init.lua 是唯一入口，运行期 Lua 基础目录为 luaUI\\，加载顺序固定：

1. `luaUI\\CONST.lua`
2. `luaUI\\ModuleBase.lua`
3. `luaUI\\GlobalEvent.lua`
4. `luaUI\\ModuleSystem.lua`
5. `luaUI\\ModuleConfig.lua`

`ModuleConfig.lua` 决定实际加载清单。需要启用模块时，在该文件中调用；已加载的模块不要重复添加：

```lua
ModuleSystem:loadModule('demo')
```

## 目录

```text
luaUI/
  init.lua
  CONST.lua
  GlobalEvent.lua
  ModuleBase.lua
  ModuleSystem.lua
  ModuleConfig.lua
  modules/
    demo.lua
  doc/
    README.md
    CONST.lua
    WinMgr.lua
    Global.lua
    Bridge.lua
    Module.lua
```

## 模块规范

模块放在 `luaUI\\modules\\<name>.lua`，返回模块类表。

```lua
---@class DemoModule : ModuleBase
local DemoModule = ModuleBase:extend('demo')

function DemoModule:onLoad()
end

function DemoModule:onUnload()
end

return DemoModule
```

`onLoad` 用于注册事件、创建初始状态。`onUnload` 用于模块自定义清理；事件句柄和通过 `newWindow` 持有的窗口会由基类自动释放。

## ModuleSystem

常用接口：

```lua
ModuleSystem:loadModule(name, opt)
ModuleSystem:reloadModule(name, opt)
ModuleSystem:unloadModule(name)
ModuleSystem:getModule(name)
ModuleSystem:listModules()
ModuleSystem:close()
```

模块查找顺序：

1. `luaUI\\modules\\<name>.lua`
2. `luaUI\\modules\\<name>\\init.lua`
3. `luaUI\\<name>.lua`

## ModuleBase

模块内可用接口：

```lua
self:loadModule(name, opt)
self:reloadModule(name, opt)
self:unloadModule(name)
self:getModule(name)
self:listModules()
```

资源管理：

```lua
self:addCleanup(name, fn)
self:defer(fn, name)
self:own(resource, disposer, name)
self:ownEvent(handle)
self:unregisterHandle(handle)
self:ownWindow(window)
self:releaseWindow(window)
```

## WinMgr 代理

`ModuleBase` 封装了 `luaUI\doc\WinMgr.lua` 中列出的全部 `WinMgr` 接口：

```lua
self:newWindow(param)
self:findWindow(id)
self:focus(id)
self:closeWindow(id)
self:autoCopilot(x, y)
self:stopCopilot()
self:getAutoCopliotState()
self:getAutoCopliotRoute()
self:onSceneStateChanged(callback)
self:onWindowFocusChanged(callback)
self:onWindowOpen(callback)
self:onWindowClose(callback)
self:onChatMessage(callback)
self:onPacketRecv(header, callback)
self:onPacketSend(header, callback)
self:onKeyPress(...)
self:onMouseWheel(callback)
self:onBridge(msgHead, callback)
self:sendBridge(msgHead, ...)
self:sendPacket(...)
self:playSe(...)
self:loadAndPlayBGM(bgmNo)
self:playFixedBGM(type, repeats)
self:playBGMFile(path, options)
self:cliSendMsg(...)
self:nrEncode62(value)
self:nrDecode62(value)
self:nrEncode16(value)
self:nrDecode16(value)
self:nrEncodeString(value)
self:nrDecodeString(value)
```

同时保留对应的大写方法名，便于按 `WinMgr` 原名调用。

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

`ownEvent` 自动清理的是带 `Unregister` 方法的客户端/Bridge 句柄。`GlobalEvent:add` 返回普通句柄，需要通过 `self:defer(function() event:remove(handle) end)` 注册清理。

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

## 画布与字体

`window:AddCanvas(param)` 返回普通元素引用，支持 `elementId`、`seqNo`、父容器及回调。默认不响应命中，可设置 hitable=true。

```lua
local canvas = window:AddCanvas({
    elementId = 1002, x = 8, y = 32, width = 120, height = 40,
    shapes = {
        { type = 'rect', x = 0, y = 0, width = 120, height = 40, color = 0xb3000000 },
        { type = 'line', x1 = 4, y1 = 20, x2 = 116, y2 = 20, color = 0xffffffff }
    }
})
-- canvas:Set({shapes = {}}) -- 清空画布，保留元素
```

shapes 支持 line、rect、rectBorder、circle、circleBorder、path、pathBorder，坐标相对画布，颜色为 ARGB；通过 Set 整体替换形状列表，不提供 shapes 读取接口。参数详情见 `WinMgr.lua`。

文本与输入框使用 `font`，兼容别名 `fontType`，对应 font.yml 的字体 ID；找不到时回退 0 号字体。字体与颜色在创建、Set 和直接赋值时均可传递。Lua 文本仍为 GBK 字符串，客户端内部宽字符串转换由接口处理。

`AddText`使用文本框左上角`x/y`，`width/height`不再从坐标扣除；修改尺寸不移动左上角。`align`为水平对齐：0左、1中、2右，默认0，垂直方向顶对齐。创建、Set、直接赋值和读取含义一致，文本及字体变化后重新计算对齐。

正数宽高限制该轴显示范围，并与父容器裁剪相交；尺寸省略或为0时不增加该轴自身裁剪，width为0时按左对齐起点绘制。先按字形宽高及阴影1像素范围跳过完全不可见字符，边缘相交部分再按纹理像素裁剪；不自动换行或添加省略号。文本默认不命中；显式hitable=true时按声明的矩形命中，零尺寸不会自动扩成可点击区域。原生原型文本保留原锚点语义，取得Lua引用不会改变布局，对其设置align会报错。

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

## 鼠标滚轮事件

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

## 多会话玩家数据

本节按 2026-12-03 客户端源码更新；接口补全见 `Global.lua`。

`Player` 是查询 table，查询结果是 `PlayerDataVal` userdata。使用点号调用，不再支持 `Player.hp` 等直接属性或小写 `player` 别名。

| 接口 | 含义 |
|---|---|
| `Player.GetByAccount(account)` | 按 GBK 账号精确匹配；空账号不匹配，重名返回宿主顺序中第一个可读取会话 |
| `Player.GetByIndex(index)` | 按宿主会话顺序查询，从 1 起算；移除会话后后续索引前移 |
| `Player.GetBySessionId(sessionId)` | 按窗口或场景变化事件的稳定会话 ID 查询，不受会话切换或列表前移影响 |
| `Player.SessionCount` | 实时数字属性，包含登录中及未关闭的断线会话；无需括号 |

查询无匹配、数据未就绪或会话正在关闭时返回 `nil`；索引越界或非整数也返回 `nil`。

```lua
local p = Player.GetByAccount('account01')
if p and p.isLogin then
    print(p.name, p.hp, p.maxHp, p.sceneType, p.sceneState)
end

for i = 1, Player.SessionCount do
    local current = Player.GetByIndex(i)
    if current then
        print(current.account, current.charSide, current.serverIndex, current.isLogin)
    end
end
```

`PlayerDataVal` 保留 `name`、`hp`、`mapX`、`items`、`petList`、`skillList` 等玩家字段，并新增：

| 字段 | 类型 | 含义 |
|---|---|---|
| `sessionId` | integer | 所属会话的稳定 ID，与窗口及场景变化事件一致；自动战斗回调中的玩家对象同样提供 |
| `account` | string | 该会话账号，GBK 字符串；未设置为空串 |
| `charSide` | integer | 原角色槽：0 左侧、1 右侧，与查询接口的 1 起算索引不同 |
| `serverIndex` | integer | 原服务器索引，从 0 起算，未选择为 -1 |
| `isLogin` | boolean | 角色已进入地图或战斗，且收发启用、未标记断线；登录、选角、入场加载、登出和断线阶段为 false |
| `sceneType` | integer | 当前场景类型原值，9 为地图、10 为战斗 |
| `sceneState` | integer | 当前场景子状态原值 |

玩家及宠物、技能、子技能引用绑定原会话，读取时取得对应会话的实时数据；关闭会话后，已保存引用的字段返回 `nil`，不会因索引前移改指其他玩家。数据字段只读。

查询对象的 `items`、`Items`、`itemList` 返回全部 28 槽值快照，空槽 `use=false`；已取得的快照保持原值，需要刷新时重新读取列表。`petList`、`skillList` 及子技能列表保留原槽位，空槽为 `nil`。

查询不会切换当前会话，也不会改变其他 Lua 操作接口所属的会话。

### 窗口所属玩家

原生与 Lua 扩展窗口均可读取 `window.sessionId`。这是只读的稳定会话 ID，仅在本次客户端进程内使用，不是列表索引或永久角色编号。窗口失效或所属会话已移除时返回 `nil`；不能通过直接赋值、创建参数或 `Set` 改写。

```lua
-- window 为 FindWindow、NewWindow 或窗口回调取得的对象。
local id = window and window.sessionId
local player = id and Player.GetBySessionId(id)
if player then
    print(player.account, player.name, player.hp)
end
```

`GetBySessionId` 未匹配、传入非整数或对应玩家数据尚不可读时返回 `nil`。它使用点号调用，参数应为数字；窗口有效也不代表玩家数据已就绪。

### 事件所属会话与关闭回收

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

每个会话有独立的 UI 与战斗两套 Lua 虚拟机。关闭会话时，客户端先注销事件、释放回调引用，清理 Lua 扩展窗口及原生窗口的 Lua 绑定，再关闭两套虚拟机并移除会话，不影响其他会话的 Lua。其他仍存活会话持有的该玩家引用随后读取字段会返回 `nil`。

## 文件音乐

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

## 编码

项目所有文件使用 GBK 编码。读写文件必须显式指定 GBK，禁止使用默认编码。

## 示例模块

`luaUI\\modules\\demo.lua` 是旧 `init.lua` demo 迁移结果，是否加载以当前 `ModuleConfig.lua` 为准。配置形式：

```lua
ModuleSystem:loadModule('demo')
```