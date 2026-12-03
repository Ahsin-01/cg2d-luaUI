-- 本进程玩家会话之间通信；不同会话保持独立 Lua VM。
-- 本接口不提供旧 Bridge.On/Bridge.Send。

---@alias LuaSessionMessageAtom string|number|boolean|nil
---@alias LuaSessionMessageData LuaSessionMessageAtom|LuaSessionMessageAtom[]
---@alias LuaSessionRecvCallback fun(sessionId: integer, data: LuaSessionMessageData) @sessionId 为发送方稳定 ID；返回值忽略

---@class BridgeModule
Bridge = Bridge or {}

---订阅本会话收到的消息，允许多次注册，按注册顺序分别调用。
---每条消息快照订阅；注销立即生效，新订阅从下一条消息开始接收。
---每个回调取得独立数组副本；单个回调异常记录后继续其他订阅。
---@param callback LuaSessionRecvCallback
---@return LuaEventHandle handle @支持 Unregister/valid/active；模块内优先 self:sessionOnRecv
function Bridge.SessionOnRecv(callback) end

---发送给其他会话，在目标会话下次更新时派发，后台会话同样接收。
---只复制原始字节和基础值；数组仅允许正整数键及基础值，允许中间空洞。
---不推测末尾 nil 的长度，不复制元表，不支持嵌套 table/function/userdata/thread。
---@param sessionId integer @目标稳定会话 ID，与 PlayerDataVal.sessionId 一致；不能是自身
---@param data LuaSessionMessageData @发送时复制；nil 须显式传入
---@return boolean queued @true 只代表入队，不代表接收方已处理
---@return string|nil error @目标无效/未就绪/关闭中、自发自收或不支持的数据返回 false 和原因
function Bridge.SessionSend(sessionId, data) end
