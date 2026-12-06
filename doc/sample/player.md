# 玩家数据与所属会话

[返回文档索引](../README.md) · [玩家接口](../Global.lua) · [窗口接口](../WinMgr.lua)

本节按 2026-12-03 客户端源码更新；接口补全见 [Global.lua](../Global.lua)。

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
| `isActive` | boolean | 所属会话是否为当前激活会话，实时读取；与系统窗口是否获得焦点无关 |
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

## 激活玩家会话

读取 `player.isActive` 判断该玩家是否属于当前激活会话；会话关闭或数据不可读时返回 `nil`。`ActiveSession()` 请求入队后，只有实际切换完成才会更新此字段。

```lua
local player = Player.GetByAccount('account01')
if player and player.isActive then
    print(player.name)
end
```

使用 `player:ActiveSession()` 将该玩家所属会话切到前台；查询接口使用点号，本方法使用冒号。

```lua
local player = Player.GetByAccount('account01')
if player then
    local accepted = player:ActiveSession()
    print(accepted)
end
```

返回 `true` 表示请求已入队，在下一次帧边界按请求顺序切换；不表示调用返回时已切换。目标已关闭、未初始化、正在关闭或入队失败时返回 `false`。保存的玩家对象在会话关闭后仍可调用此方法，并返回 `false`。

等待期间目标被关闭会跳过该请求；实际切换失败时保留原会话。切换只改变客户端前台会话，不改变调用 Lua 所属会话，`WinMgr.FindWindow` 等操作仍作用于原会话。自动战斗回调中的玩家参数也支持本方法。

## 窗口所属玩家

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
