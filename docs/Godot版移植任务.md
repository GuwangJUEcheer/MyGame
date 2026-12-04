# Godot 版移植任务

目标：把一键端（gameProject）的内容陆续整理进 Godot 重制版 `C:\Users\tani\naruto_godot_open`。

## 铁律

- **素材不上传**（侵权，开源项目会被追责）。图片、序列帧、SWF、音频、字体、`.dat` 只放 Godot 仓库**本机、已被 git 忽略**的 `素材/` 下，之后由用户单独发给群里的人。
- Godot 仓库只提交代码和 JSON 数据，**只做本机提交，不推送、不开 PR**，除非用户明确说。
- 提交信息用英文，末尾加 `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`。
- 提交前先看测试退出码，不要用 `| tail` 掩盖失败。
- Godot 仓库本地有 pre-commit 钩子，会拒绝素材、二进制、超过 5MB 的文件、绝对路径。

## 进度

| 批次 | 内容 | 状态 |
|---|---|---|
| 1 | 怪物 / BOSS 数据 → `数据/怪物.json` | 已完成：补了 417 个，共 1991 个。Godot 提交 `0bf3a7b`，一键端提交 `1c0ff3d`。脚本 `tools/export_monsters_to_godot.py` |
| 2 | 怪物 / BOSS 造型动画序列帧 → `素材/角色动画/怪物/` | 待做 |
| 3 | 新忍术 / 特效序列帧和图标 → `素材/技能/`、`素材/特效/` | 待做 |
| 4 | 新地图 / 副本美术 → `素材/地图/{名}/` | 待做 |
| 5 | 客户端界面改动用 Godot 客户端代码重做 | 待做 |

另外：Godot 的 `技能`、`物品`、`地图`、`副本` 等数据表大概率也缺我们新增的内容，要逐个比对补齐（做法同第 1 批：只补缺的，已有的不动）。

## 各批要点

### 第 2 批：怪物 / BOSS 动画

- 来源：一键端的怪物 SWF（`www/act_web_nya_208_isolated/swf/` 下）。
- 用 Godot 仓库 `开发工具/` 里的现成工具：`导入怪物动画.mjs`、`swf位图直解.py`。
- 先查 Godot 现有的 1574 个怪物里哪些已有动画，只导出新增的 417 个。
- 输出只放本机 `素材/角色动画/怪物/`，不进 git。

### 第 3 批：新忍术和特效

- 新忍术图只剩 SWF：`www/act_web_nya_208_isolated/swf/Skill/`，编号 9503-9528（含 `_hit_0`、`_effect`），护盾 9301-9305、9451-9458，约 260 MB。
- 原 PNG（`output/imagegen/elemental-jutsu/`）已不存在，需要从 SWF 重新提取。
- 工具：`导入技能资源.mjs`、`swf位图直解.py`。图标另算。

### 第 4 批：地图 / 副本

- 剧场版副本（七部）的地图和素材，见 `docs/` 与记忆里的 movie-dungeons 流水线。
- 输出到 `素材/地图/{名}/`，同样不进 git。

### 第 5 批：客户端界面

要在 Godot 客户端里重做的改动（原版是改 MainLib.swf 的 AS3）：

- 忍术窗口：新忍术分页（每页 8 个，上一页 / 下一页），带 学习 / 升级 按钮。参考 `tools/patch_new_jutsu_window_client.py`。
- 须佐形态选择器。参考 `tools/patch_susanoo_picker_client.py`。
- 新忍术特效显示：护盾（9301-9305）用增益特效，其余用近战特效。
- 商城「常用类」：能量灵符 50,000 元宝、八门神符 50 元宝。

## 新会话提示词

> 继续 Godot 版移植。先读 `C:\Users\tani\gameProject\一键端2.2.3\docs\Godot版移植任务.md` 和记忆 `godot-port-assets-never-upload`。
> 第 1 批（怪物数据）已完成，现在做第 N 批。
> 遵守铁律：素材只放 `C:\Users\tani\naruto_godot_open\素材\`（git 忽略），绝不提交、上传、推送；Godot 仓库只做本机提交。
> 先检查 Godot 现有资源和 `开发工具/` 里有哪些可复用工具，只补缺的、已有的不动；先出方案再批量提取。
> 做完更新本文件的进度表，并简短汇报。
