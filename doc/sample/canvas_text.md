# 画布与字体

[返回文档索引](../README.md) · [窗口接口](../WinMgr.lua)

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

shapes 支持 line、rect、rectBorder、circle、circleBorder、path、pathBorder，坐标相对画布，颜色为 ARGB；通过 Set 整体替换形状列表，不提供 shapes 读取接口。参数详情见 [WinMgr.lua](../WinMgr.lua)。

文本与输入框使用 `font`，兼容别名 `fontType`，对应 font.yml 的字体 ID；找不到时回退 0 号字体。字体与颜色在创建、Set 和直接赋值时均可传递。Lua 文本仍为 GBK 字符串，客户端内部宽字符串转换由接口处理。

`AddText`使用文本框左上角`x/y`，`width/height`不再从坐标扣除；修改尺寸不移动左上角。`align`为水平对齐：0左、1中、2右，默认0，垂直方向顶对齐。创建、Set、直接赋值和读取含义一致，文本及字体变化后重新计算对齐。

正数宽高限制该轴显示范围，并与父容器裁剪相交；尺寸省略或为0时不增加该轴自身裁剪，width为0时按左对齐起点绘制。先按字形宽高及阴影1像素范围跳过完全不可见字符，边缘相交部分再按纹理像素裁剪；不自动换行或添加省略号。文本默认不命中；显式hitable=true时按声明的矩形命中，零尺寸不会自动扩成可点击区域。原生原型文本保留原锚点语义，取得Lua引用不会改变布局，对其设置align会报错。
