# LuaUI 文档索引

本目录提供接口声明和使用文档，不作为脚本运行入口。文件使用 GBK 编码；具体示例和说明位于 `sample/`。

## 接口声明

| 文档 | 内容 |
|---|---|
| [Module.lua](Module.lua) | ModuleSystem、ModuleBase、生命周期、资源管理及代理方法 |
| [WinMgr.lua](WinMgr.lua) | 窗口、元素、事件、导航和音频接口 |
| [Global.lua](Global.lua) | 玩家查询、玩家数据及图形数据类型 |
| [CONST.lua](CONST.lua) | UI、鼠标、键盘及其他常量 |
| [Bridge.lua](Bridge.lua) | 跨会话消息注册与发送 |
| [autobattle_docs.lua](autobattle_docs.lua) | 自动战斗数据、动作编号与策略辅助函数 |

## 示例与用法

| 主题 | 内容 |
|---|---|
| [模块加载与资源管理](sample/module.md) | 启动入口、模块模板、加载/卸载/重载、资源托管和代理接口 |
| [窗口与元素](sample/window.md) | 窗口事件、引用有效性、元素 ID、排序、属性和回调 |
| [画布与字体](sample/canvas_text.md) | Canvas 绘制、文本样式、对齐和裁剪 |
| [鼠标滚轮事件](sample/mouse_wheel.md) | 坐标、滚轮增量、事件消费与注销 |
| [玩家数据与所属会话](sample/player.md) | 玩家查询、sessionId、激活会话、窗口所属玩家及数据生命周期 |
| [会话事件与回收](sample/session_events.md) | 激活状态事件、场景变化参数、会话隔离和关闭回收 |
| [自动战斗模块与回调](sample/autobattle.md) | 默认模块、处理器注册/替换、卸载/重载及自定义策略 |
| [跨会话消息](sample/session_bridge.md) | 数据类型、发送/接收、多订阅和异步派发 |
| [文件音乐](sample/bgm.md) | 播放模式、循环、句柄状态和资源释放 |

## 项目入口

- [项目说明](../README.md)
- [脚本入口](../init.lua)
- [启动配置](../ModuleConfig.lua)
- [窗口示例模块](../modules/demo.lua)
- [自动战斗模块](../modules/autobattle.lua)