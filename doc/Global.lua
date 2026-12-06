---@class LuaPlayerItem
---@field use boolean @是否使用中
---@field name string @物品名称
---@field memo string @物品备注
---@field desc string[] @物品说明，每项一行
---@field descLine integer @说明行数
---@field color integer @物品颜色
---@field imageNo integer @图号
---@field lv integer @等级
---@field itemId integer @物品 ID
---@field count integer @数量
---@field itemType integer @物品类型
---@field canUseInField integer @可否在地图使用
---@field battleUseFlag integer @战斗使用标记
---@field target integer @目标标记
---@field flag integer @物品标记
---@field hasDesc boolean @是否有说明

---@class LuaPlayerPetTech
---@field use boolean @是否使用中
---@field name string @技能名称
---@field desc string @技能说明
---@field fp integer @消耗 FP
---@field techId integer @技能 ID
---@field seqNo integer @序号
---@field field integer @未知字段
---@field target integer @目标标记
---@field canUse boolean @战斗中是否可用
---@field index integer @宠物技能索引

---@class LuaPlayerPet
---@field use boolean @是否使用中
---@field lv integer @等级
---@field name string @宠物名称
---@field imageNo integer @图号
---@field userPetName string @自定义宠物名
---@field injury integer @受伤
---@field exp integer @当前经验
---@field nextExp integer @下级经验
---@field petBattleState integer @战斗状态
---@field hp integer @当前 HP
---@field maxHp integer @最大 HP
---@field fp integer @当前 FP
---@field maxFp integer @最大 FP
---@field loyalty integer @忠诚
---@field seqNo integer @序号
---@field tribe integer @种族
---@field techList (LuaPlayerPetTech|nil)[] @宠物技能列表

---@class LuaPlayerSkillTech
---@field reqLv integer @需求等级
---@field field integer @未知字段
---@field name string @技能名称
---@field use boolean @是否使用中
---@field target integer @目标标记
---@field desc string @技能说明
---@field canUse boolean @战斗中是否可用
---@field fp integer @消耗 FP

---@class LuaPlayerSkill
---@field lv integer @等级
---@field name string @技能名称
---@field exp integer @当前经验
---@field nextExp integer @下级经验
---@field seqNo integer @序号
---@field maxLv integer @最大等级
---@field skillId integer @技能 ID
---@field fpReduce integer @FP 减免
---@field reqSlot integer @需求技能格
---@field index integer @技能索引
---@field canUse boolean @战斗中是否可用
---@field techList (LuaPlayerSkillTech|nil)[] @技能等级列表

---玩家实时数据字段只读；所属会话关闭后，已保存引用的字段返回 nil。
---@class PlayerDataVal
---@field isActive boolean|nil @只读；所属会话是否为当前激活会话，实时读取；会话关闭或数据不可读时为 nil
---@field ActiveSession fun(self: PlayerDataVal): boolean @请求激活所属会话，使用冒号调用；true 表示入队，下次帧边界处理；会话已关闭、未初始化或入队失败返回 false
---@field sessionId integer|nil @只读；所属会话的稳定 ID，与窗口及场景变化事件一致；会话关闭后为 nil
---@field account string @账号，GBK 字符串；未设置为空串
---@field charSide integer @角色槽：0 左侧，1 右侧
---@field serverIndex integer @原服务器索引，从 0 起算；未选择为 -1
---@field isLogin boolean @角色已进入地图或战斗，且收发启用、未标记断线；登录和选角阶段为 false
---@field sceneType integer @当前场景类型原值，9 地图、10 战斗
---@field sceneState integer @当前场景子状态原值
---@field mapX integer @动态角色地图 X
---@field mapY integer @动态角色地图 Y
---@field floor integer @动态当前楼层
---@field mapId integer @动态当前地图 ID
---@field tribeType integer @种族类型
---@field lv integer @等级
---@field rebirth integer @转生次数
---@field feverTime integer @打卡时间
---@field enableFever integer @是否启用打卡
---@field hp integer @当前 HP
---@field maxHp integer @最大 HP
---@field fp integer @当前 FP
---@field maxFp integer @最大 FP
---@field exp integer @当前经验
---@field nextExp integer @下级经验
---@field vit integer @体力
---@field str integer @力量
---@field tough integer @强度
---@field quick integer @速度
---@field magic integer @魔法
---@field stamina integer @耐力
---@field dex integer @灵巧
---@field intelligence integer @智力
---@field atk integer @攻击
---@field def integer @防御
---@field agi integer @敏捷
---@field magicPower integer @魔攻
---@field recovery integer @回复
---@field charm integer @魅力
---@field modAttack integer @修正攻击
---@field modDefence integer @修正防御
---@field fame integer @声望
---@field posion integer @中毒
---@field sleep integer @睡眠
---@field stone integer @石化
---@field drunk integer @酒醉
---@field confusion integer @混乱
---@field amnesia integer @遗忘
---@field critical integer @必杀
---@field counter integer @反击
---@field hitrate integer @命中
---@field avoid integer @闪避
---@field attrs integer[] @属性值
---@field injury integer @受伤
---@field penalty integer @惩罚
---@field gold integer @金币
---@field title integer @称号
---@field duelPoint integer @决斗点
---@field name string @角色名
---@field ownTitle string @拥有称号
---@field customTitle string @自定义称号
---@field familyTitle string @家族称号
---@field totalSkillSlot integer @技能格数量
---@field walkSpeed integer @行走速度
---@field rideStepCount integer @骑乘步数
---@field imageNo integer @图号
---@field faceImage integer @头像图号
---@field ojbIndex integer @对象索引
---@field dir integer @方向
---@field mapActionFlag integer @地图动作标记
---@field partyMode integer @队伍模式
---@field charActionState integer @角色动作状态
---@field actionEffectNo integer @动作效果编号
---@field switchFlags integer @开关标记
---@field battlePosition integer @战斗位置
---@field items LuaPlayerItem[] @物品列表
---@field Items LuaPlayerItem[] @items 别名
---@field itemList LuaPlayerItem[] @items 别名
---@field petList (LuaPlayerPet|nil)[] @宠物列表
---@field skillList (LuaPlayerSkill|nil)[] @技能列表
---@field familyTitle2 string @家族称号 2
---@field crystal integer @水晶
---@field goldLimit integer @金币上限
---@field poolGoldLimit integer @银行金币上限
---@field poolGoldLimit2 integer @银行金币上限 2
---@field isInjury boolean @是否受伤

---多会话玩家查询表；不再支持 Player.hp 等直接属性或小写别名。
---@class PlayerModule
---@field SessionCount integer @实时会话总数，含登录中和未关闭的断线会话

---@type PlayerModule
Player = Player or {}

---按账号精确匹配；重名返回宿主顺序中第一个可读取会话。
---@param account string @GBK 账号；空账号不匹配
---@return PlayerDataVal|nil player @不存在或数据未就绪、正在关闭时返回 nil
function Player.GetByAccount(account) end

---按宿主会话集合顺序查询；移除会话后后续索引前移，已取得对象仍绑定原会话。
---@param index integer @从 1 起算，范围为 1..Player.SessionCount
---@return PlayerDataVal|nil player @越界、非整数或数据未就绪、正在关闭时返回 nil
function Player.GetByIndex(index) end

---按稳定会话 ID 查询，不受前台切换或其他会话关闭后的列表前移影响。
---@param sessionId integer @来自 window.sessionId 或场景变化回调第三参；仅标识本次进程内的会话，不是列表索引或永久角色编号
---@return PlayerDataVal|nil player @未匹配、非整数或数据未就绪、正在关闭时返回 nil
function Player.GetBySessionId(sessionId) end

---@class GraphicInfo
---@field seqNo integer @图形全局索引
---@field offset integer @图形数据文件偏移
---@field length integer @图形数据长度
---@field x integer @绘制偏移 X
---@field y integer @绘制偏移 Y
---@field w integer @图形宽度
---@field h integer @图形高度
---@field graphicFileIndex integer @图形文件索引
---@field field16 integer @未知字段
---@field sx integer @占地 X
---@field sy integer @占地 Y
---@field blockFlag integer @阻挡标记
---@field mapNo integer @地图图号

---@class GraphicModule
Graphic = Graphic or {}

---@param mapNo integer @地图图号
---@return GraphicInfo|nil info @查不到时返回 nil
function Graphic.GetGrahpicInfo(mapNo) end

---@alias LuaFileYamlValue nil|boolean|number|string|table

---@class FileModule
File = File or {}

---读取 data/luaUI 下的文件。fileName 仅允许英文字母、数字、点、下划线、减号。
---@param fileName string
---@return boolean success
---@return string|nil text
function File.read(fileName) end

---覆盖写入 data/luaUI 下的文件，目录不存在时自动创建。
---@param fileName string @仅允许英文字母、数字、点、下划线、减号
---@param fileData string
---@return boolean success
function File.write(fileName, fileData) end

---读取 data/luaUI 下的 yml 文件，根节点必须是 map 或 sequence。
---@param fileName string @仅允许英文字母、数字、点、下划线、减号
---@return boolean success
---@return table|nil data
function File.readYml(fileName) end

---覆盖写入 data/luaUI 下的 yml 文件，支持 string/number/bool/nil/table 递归转换。
---@param fileName string @仅允许英文字母、数字、点、下划线、减号
---@param data table
---@return boolean success
function File.writeYml(fileName, data) end
