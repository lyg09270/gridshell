# gridshell

参数化 3D 打印收纳箱与平底 Cup。使用 OpenSCAD 修改尺寸并生成 STL。

 [OpenSCAD 官网](https://openscad.org/) · [下载 OpenSCAD](https://openscad.org/downloads.html)

## UVH 单位关系

![Cup 与 Box 的 UVH 单位关系](docs/images/uvh-units.png)
## 生成示例

在项目根目录运行以下命令，确保 `openscad` 已加入 PATH。

### 1. 生成 1U1V1H Cup

```shell
openscad --backend=CGAL -o Cup_1U1V1H.stl -D cup_u=1 -D cup_v=1 -D cup_h=1 standard_cup.scad
```

结果：一个单格杯，实际外廓 **41.5 × 41.5 × 26.5 mm**。

<img src="docs/images/cup-1u1v1h.png" alt="1U1V1H Cup 生成结果示意" width="420">

### 2. 生成 2U1V0.5H Cup

```shell
openscad --backend=CGAL -o Cup_2U1V0.5H.stl -D cup_u=2 -D cup_v=1 -D cup_h=0.5 standard_cup.scad
```

结果：一个双格半高杯，实际外廓 **83.5 × 41.5 × 14 mm**。

<img src="docs/images/cups.png" alt="2U1V0.5H Cup 生成结果示意" width="520">

### 3. 生成 2U2V1H 箱体套件

```shell
openscad --backend=CGAL -o Case_2U2V1H_box.stl -D case_u=2 -D case_v=2 -D case_h=1 -D 'part="box"' standard_rugged_box.scad

openscad --backend=CGAL -o Case_2U2V1H_lid.stl -D case_u=2 -D case_v=2 -D case_h=1 -D 'part="lid"' standard_rugged_box.scad

openscad --backend=CGAL -o Case_2U2V1H_latch.stl -D case_u=2 -D case_v=2 -D case_h=1 -D 'part="latch"' standard_rugged_box.scad
```

依次执行，分别生成箱底、箱盖和锁扣三个 STL 文件。打印 **1 个箱底、1 个箱盖、2 个锁扣**。

<img src="docs/images/gridshell.png" alt="2U2V1H 箱底、箱盖与两个锁扣生成结果示意" width="680">

也可直接在 OpenSCAD 中打开 `.scad`，通过 Customizer 改参数，按 **F6** 渲染后选择 **文件 → 导出 → 导出为 STL**。箱底、箱盖以外侧平面朝下；Cup 凸台朝下；锁扣沿导出方向侧放。

## **装配材料**：

每套箱体需要 **M3×30 mm 内六角圆柱头螺丝，共 6 个**（两只锁扣各 2 个，两处后铰链各 1 个）。

当前箱盖内凸台尚未贴合杯口，外箱之间未设计连接。同占地 Cup 可按 H 节距堆叠。

## 来源与许可

项目许可见 [LICENSE](LICENSE)。外壳库来自 Stephen Kent 的 [Rugged Storage Box](https://github.com/smkent/monoscad/tree/main/rugged-box)，采用 CC BY-SA 4.0，说明见 [UPSTREAM.txt](modules/rugged_box/UPSTREAM.txt)。
