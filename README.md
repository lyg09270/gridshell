# gridshell

参数化 3D 打印收纳箱与平底 Cup。使用 OpenSCAD 修改尺寸并生成 STL。

 [OpenSCAD 官网](https://openscad.org/) · [下载 OpenSCAD](https://openscad.org/downloads.html)

## UVH 单位关系

![Cup 与 Box 的 UVH 单位关系](docs/images/uvh-units.png)
## 生成示例

在项目根目录运行以下命令，确保 `openscad` 已加入 PATH。箱体命令使用 Windows PowerShell 的 `--%` 保留字符串参数引号，请整行运行。

### 1. 生成 1U1V1H Cup

```shell
openscad -o Cup_1U1V1H.stl -D cup_u=1 -D cup_v=1 -D cup_h=1 standard_cup.scad
```

结果：一个单格杯，实际外廓 **41.5 × 41.5 × 25 mm**。

<img src="docs/images/cup-1u1v1h.png" alt="1U1V1H Cup 生成结果示意" width="420">

### 2. 生成 2U1V0.5H Cup

```shell
openscad -o Cup_2U1V0.5H.stl -D cup_u=2 -D cup_v=1 -D cup_h=0.5 standard_cup.scad
```

结果：一个双格半高杯，实际外廓 **83.5 × 41.5 × 13.1 mm**。两个 0.5H Cup 嵌入 1.2 mm 后总高 **25 mm**，与一个 1H Cup 齐平。高度从底脚最低点量到杯沿，单杯高度为 `23.8 × H + 1.2 mm`。例如，一个 2H Cup 和叠好的两个 1H Cup 均为 48.8 mm。

<img src="docs/images/cups.png" alt="2U1V0.5H Cup 生成结果示意" width="520">

### 3. 生成 2U2V1H 箱体套件

```powershell
openscad --% -o Case_2U2V1H_box.stl -D case_u=2 -D case_v=2 -D case_h=1 -D part=\"box\" standard_rugged_box.scad

openscad --% -o Case_2U2V1H_lid.stl -D case_u=2 -D case_v=2 -D case_h=1 -D part=\"lid\" standard_rugged_box.scad

openscad --% -o Case_2U2V1H_latch.stl -D case_u=2 -D case_v=2 -D case_h=1 -D part=\"latch\" standard_rugged_box.scad
```

依次执行，分别生成箱底、箱盖和锁扣三个 STL 文件。打印 **1 个箱底、1 个箱盖、2 个锁扣**。

<img src="docs/images/gridshell.png" alt="2U2V1H 箱底、箱盖与两个锁扣生成结果示意" width="680">

### 4. 生成 1U1V1H 单锁扣箱体

在 `standard_rugged_box.scad` 的 Customizer 中选用 `1U1V1H` 预设。分别选择 `part=box`、`part=lid` 和 `part=latch` 导出箱底、箱盖和锁扣，或选择 `part=print_layout` 一次排入这三个零件。单格箱的内腔平面尺寸为 42.5 × 42.5 mm，可容纳一个 1U1V Cup。选用 `1U1V1H_cup_stack_0.5H` 可预览两个半高杯叠放时的合盖效果。

也可直接在 OpenSCAD 中打开 `.scad`，通过 Customizer 改参数，按 **F6** 渲染后选择 **文件 → 导出 → 导出为 STL**。箱底、箱盖以外侧平面朝下；Cup 凸台朝下；锁扣沿导出方向侧放。

多格 Cup 按 42 mm 网格分脚，每个底脚四角有圆角，底部留 0.2 mm × 45° 导入倒角。杯脚高 2.2 mm，叠放时嵌入 1.2 mm。箱底定位筋宽 1.5 mm、高 1.25 mm，与杯脚之间的槽口配合，杯脚直接承托于箱底。杯口与内壁齐平，平杯沿宽 1.0 mm。

## **装配材料**：

使用 **M3×30 mm 内六角圆柱头螺丝**。`U=1` 的箱体有一个居中锁扣和一个后铰链，共用 **3 颗**。`U≥2` 的箱体有两个锁扣和两个后铰链，共用 **6 颗**。盖子后铰链的中间连接段加宽 5 mm，箱底两片铰链耳各向外平移 2.5 mm，铰链总跨度为 30 mm。前锁扣的中间开口加宽 5 mm 至 23 mm，锁扣本体宽 22.6 mm。箱盖和箱底的锁扣安装耳都宽 3.5 mm，外沿对齐，总跨度均为 30 mm。锁扣的两颗螺丝中心距为 16 mm，拨片沿锁扣向下延伸至下方螺丝中心以下 8 mm。

下盒与箱体对应 H 的 Cup 相配。1H 下盒从箱内底面到合盖接缝的深度为 16 mm，合盖后盖内顶面到杯沿的名义间隙为 1.1 mm。盖内前缘设有铰链转动避让。每列各 Cup 的 H 相加等于箱体 H 时，叠好后的杯沿齐平。

## 来源与许可

项目许可见 [LICENSE](LICENSE)。外壳库来自 Stephen Kent 的 [Rugged Storage Box](https://github.com/smkent/monoscad/tree/main/rugged-box)，采用 CC BY-SA 4.0，说明见 [UPSTREAM.txt](modules/rugged_box/UPSTREAM.txt)。
